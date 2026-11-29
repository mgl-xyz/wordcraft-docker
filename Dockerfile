# syntax=docker/dockerfile:1

FROM alpine:3.23 AS web-download

RUN apk add --no-cache ca-certificates curl jq unzip

ARG WORDCRAFT_VERSION=latest

RUN set -eux; \
    if [ "${WORDCRAFT_VERSION}" = "latest" ]; then \
      release_api="https://api.github.com/repos/storytold/wordcraft/releases/latest"; \
    else \
      version="${WORDCRAFT_VERSION#v}"; \
      release_api="https://api.github.com/repos/storytold/wordcraft/releases/tags/v${version}"; \
    fi; \
    curl --fail --silent --show-error --location \
      -H "Accept: application/vnd.github+json" \
      -H "X-GitHub-Api-Version: 2022-11-28" \
      "${release_api}" -o /tmp/release.json; \
    asset="$(jq -cer '[.assets[] | select(.name | test("^wordcraft-web-[0-9].*\\.zip$"))] | if length == 1 then .[0] else error("expected exactly one official WordCraft web ZIP asset") end' /tmp/release.json)"; \
    download_url="$(printf '%s' "${asset}" | jq -er '.browser_download_url')"; \
    digest="$(printf '%s' "${asset}" | jq -er '.digest | select(startswith("sha256:")) | sub("^sha256:"; "")')"; \
    curl --fail --silent --show-error --location "${download_url}" -o /tmp/wordcraft-web.zip; \
    echo "${digest}  /tmp/wordcraft-web.zip" | sha256sum -c -; \
    mkdir -p /tmp/web /site; \
    unzip -q /tmp/wordcraft-web.zip -d /tmp/web; \
    site_dir="$(find /tmp/web -mindepth 1 -maxdepth 1 -type d -name 'wordcraft-web-*' -print -quit)"; \
    test -n "${site_dir}"; \
    test -s "${site_dir}/index.html"; \
    cp -a "${site_dir}/." /site/

FROM nginx:mainline-alpine AS runtime

COPY nginx/default.conf /etc/nginx/conf.d/default.conf
COPY --from=web-download /site/ /usr/share/nginx/html/

EXPOSE 80

HEALTHCHECK --interval=30s --timeout=3s --start-period=10s --retries=3 \
    CMD wget -q -O /dev/null http://127.0.0.1/health || exit 1

CMD ["nginx", "-g", "daemon off;"]
