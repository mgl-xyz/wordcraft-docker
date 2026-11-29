# WordCraft Docker

Docker packaging for the upstream [WordCraft](https://github.com/storytold/wordcraft) browser application.

This image builds the upstream `apps/wordcraft-web` WebAssembly app and serves its static output with Nginx. It does not add a backend, user accounts, server-side document storage, or collaboration services.

## Run with Docker Compose

```sh
docker compose up -d
```

Open <http://localhost:8080>.

To use another host port, set `WORDCRAFT_PORT`:

```sh
WORDCRAFT_PORT=9000 docker compose up -d
```

## Run with Docker

```sh
docker run -d \
  --name wordcraft \
  --restart unless-stopped \
  -p 8080:80 \
  ghcr.io/mgl-xyz/wordcraft-docker:latest
```

## Build locally

BuildKit is recommended:

```sh
docker build -t wordcraft:local .
docker run --rm -p 8080:80 wordcraft:local
```

By default, the image builds the upstream `main` branch. To build a specific upstream branch, tag, or commit SHA:

```sh
docker build \
  --build-arg WORDCRAFT_REF=<branch-tag-or-commit> \
  -t wordcraft:custom .
```

The GitHub Actions workflow publishes multi-platform images for `linux/amd64` and `linux/arm64` to GHCR when changes are pushed to this repository. It also supports a manual run with an explicit upstream ref.

## Data and deployment notes

- This is the upstream browser/WASM application behind Nginx, not a server edition of WordCraft.
- Documents and settings follow the storage behavior implemented by the browser application; this container does not provide a server-side document database or shared workspace.
- The container is stateless. Persisting documents on the server, multi-user access control, and real-time collaboration are not added by this project.
- The upstream project is licensed under MIT OR Apache-2.0. See the upstream repository for its license and notices.

## Upstream

- Source: <https://github.com/storytold/wordcraft>
- Web app: `apps/wordcraft-web`
