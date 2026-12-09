# OpenCode Web Docker

Minimal container for running [OpenCode 2](https://opencode.ai/v2/docs) in web mode (`opencode serve`), based on Debian 13 (trixie-slim).

Includes dev tools: `gh`, `git`, `git-lfs`, `ripgrep`, `fd`, `jq`, `less`, `nano`, `patch`, `procps`, `unzip`, and passwordless `sudo` for the `opencode` user.

## Prebuilt Image

A multi-arch (`amd64`, `arm64`) image is published to GHCR on every push to `main` and rebuilt nightly:

```bash
docker pull ghcr.io/vkhurana/opencode-web-docker:latest
```

## Quick Start

```bash
mkdir -p "$HOME/.config/opencode" "${OPENCODE_DATA_DIR:-$HOME/.local/share/opencode}"
docker compose up -d --build
```

Open [http://localhost:4096](http://localhost:4096). If `OPENCODE_PASSWORD` is unset, get the generated password with `docker compose logs opencode` and choose **Use password** (username `opencode`).

## Configuration

| Variable | Description | Default |
| --- | --- | --- |
| `PROJECT_PATH` | Directory mounted as `/workspace` | `./` |
| `OPENCODE_PORT` | Host port | `4096` |
| `OPENCODE_BIND_HOST` | Host bind address | `127.0.0.1` |
| `HOST_UID` / `HOST_GID` | Run as this user for bind mounts | `id -u` / `id -g` |
| `OPENCODE_PASSWORD` | Fixed web password | Generated per start |
| `GH_TOKEN` | GitHub token (optional) | — |

To pin an OpenCode release at build time:

```bash
docker build --build-arg OPENCODE_VERSION=2.4.5 -t opencode-web .
```

## Volumes

- `/workspace` — your project directory (`PROJECT_PATH`)
- `~/.config/opencode` — settings
- `~/.local/share/opencode` — sessions and provider credentials
- SSH key mount is commented out in `compose.yml`; uncomment if you use Git over SSH

## Remote Access

The server always requires a password (`OPENCODE_PASSWORD`, or a generated one from
`docker compose logs opencode`). The port stays bound to `127.0.0.1`, so to use it from
another machine, tunnel through SSH instead of exposing the port:

```bash
ssh -L 4096:localhost:4096 <host>
# then open http://localhost:4096 locally
```

Set a fixed `OPENCODE_PASSWORD` so one login persists (the session cookie lasts ~400 days).

## Plain Docker

```bash
docker build -t opencode-web .
docker run -d --rm \
  -p 127.0.0.1:4096:4096 \
  -v "$PWD:/workspace" \
  -v "$HOME/.config/opencode:/home/opencode/.config/opencode" \
  -v "$HOME/.local/share/opencode:/home/opencode/.local/share/opencode" \
  -e OPENCODE_PASSWORD \
  opencode-web
```
