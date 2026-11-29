# syntax=docker/dockerfile:1

ARG RUST_IMAGE=rust:1.100-bookworm

FROM ${RUST_IMAGE} AS builder

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
       binaryen \
       build-essential \
       ca-certificates \
       git \
       pkg-config \
    && rm -rf /var/lib/apt/lists/*

RUN rustup target add wasm32-unknown-unknown

RUN --mount=type=cache,target=/usr/local/cargo/registry \
    --mount=type=cache,target=/usr/local/cargo/git \
    cargo install --locked trunk

ARG WORDCRAFT_REF=main

WORKDIR /src

RUN git clone --depth 1 --filter=blob:none --no-checkout https://github.com/storytold/wordcraft.git wordcraft \
    && cd wordcraft \
    && git fetch --depth 1 origin "${WORDCRAFT_REF}" \
    && git checkout --detach FETCH_HEAD

RUN --mount=type=cache,target=/usr/local/cargo/registry \
    --mount=type=cache,target=/usr/local/cargo/git \
    --mount=type=cache,target=/src/wordcraft/target \
    cd /src/wordcraft/apps/wordcraft-web \
    && trunk build --release

FROM nginx:mainline-alpine AS runtime

COPY nginx/default.conf /etc/nginx/conf.d/default.conf
COPY --from=builder /src/wordcraft/dist/web/ /usr/share/nginx/html/

EXPOSE 80

HEALTHCHECK --interval=30s --timeout=3s --start-period=10s --retries=3 \
    CMD wget -q -O /dev/null http://127.0.0.1/health || exit 1

CMD ["nginx", "-g", "daemon off;"]
