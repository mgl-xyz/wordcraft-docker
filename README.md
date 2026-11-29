# WordCraft Docker

Docker packaging for the official [WordCraft](https://github.com/storytold/wordcraft) browser application.

This image downloads the prebuilt WebAssembly static-site ZIP published by the upstream WordCraft release and serves it with Nginx. **It does not compile WordCraft from source.** The image contains no Rust toolchain, Cargo, Trunk, or application build step.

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

By default, the build queries the GitHub API for the latest **stable** WordCraft release, downloads its official `wordcraft-web-<version>.zip`, and verifies the asset's published SHA-256 digest before extracting it.

To build a specific upstream release:

```sh
docker build \
  --build-arg WORDCRAFT_VERSION=0.19.1 \
  -t wordcraft:0.19.1 .
```

The GitHub Actions workflow publishes multi-platform images for `linux/amd64` and `linux/arm64` to GHCR. It rebuilds daily to pick up new official WordCraft releases and refreshed Nginx base images. Manual runs can select `latest` or a specific stable release version.

## Data and deployment notes

- This is the official upstream browser/WASM application behind Nginx, not a server edition of WordCraft.
- Documents and settings follow the storage behavior implemented by the browser application; this container does not provide a server-side document database or shared workspace.
- The container is stateless. Persisting documents on the server, multi-user access control, and real-time collaboration are not added by this project.
- The upstream project is licensed under MIT OR Apache-2.0. See the upstream repository for its license and notices.

## Upstream

- Source and releases: <https://github.com/storytold/wordcraft>
- Official release notes and downloads: <https://github.com/storytold/wordcraft/releases>
- Web hosting documentation: <https://github.com/storytold/wordcraft/blob/main/packaging/web/README.md>
