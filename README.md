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

## Docker Compose Example

Drop this into your own `compose.yml` (uses the published image; add `build: .` instead of `image:` to build locally):

```yaml
services:
  opencode:
    image: ghcr.io/vkhurana/opencode-web-docker:latest
    ports:
      - "127.0.0.1:4096:4096"
    volumes:
      - ./:/workspace
      - ${HOME}/.config/opencode:/home/opencode/.config/opencode
      - ${HOME}/.local/share/opencode:/home/opencode/.local/share/opencode
    environment:
      - HOME=/home/opencode
      - OPENCODE_PASSWORD
    user: "${HOST_UID:-1000}:${HOST_GID:-1000}"
    working_dir: /workspace
    command: ["serve", "--hostname", "0.0.0.0", "--port", "4096"]
    restart: unless-stopped
```

Run it with:

```bash
mkdir -p "$HOME/.config/opencode" "$HOME/.local/share/opencode"
OPENCODE_PASSWORD=secret docker compose up -d
```

## Themes

OpenCode 2 has two theme systems:

- **Terminal themes** (also apply in the web UI's built-in terminal): drop JSON theme
  files (`https://opencode.ai/theme.json` format) into `~/.config/opencode/themes/` on
  the host — already mounted into the container — and select one via `Ctrl+P → Theme`
  or `theme.name` in `~/.config/opencode/cli.json`. Project-scoped themes go in
  `.opencode/themes/` inside the workspace.
- **Web UI theme picker**: currently only lists built-in themes and a light/dark toggle.
  Custom desktop themes (`https://opencode.ai/desktop-theme.json` format, exportable
  from [opencode.ai/theme](https://opencode.ai/theme/)) are not loaded from disk yet —
  tracked upstream in [anomalyco/opencode#54235](https://github.com/anomalyco/opencode/issues/54235).
  Until then, custom GUI themes can only be registered through a GUI plugin
  (`ctx.add(Theme, ...)`).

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
