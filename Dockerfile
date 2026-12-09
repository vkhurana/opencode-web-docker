# syntax=docker/dockerfile:1
FROM debian:trixie-slim

# Install OpenCode v2 (set to "latest" to omit the version flag)
ARG OPENCODE_VERSION=latest

RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
  ca-certificates \
  curl \
  fd-find \
  git \
  git-lfs \
  gnupg \
  jq \
  less \
  nano \
  openssh-client \
  patch \
  procps \
  ripgrep \
  sudo \
  unzip \
  && rm -rf /var/lib/apt/lists/*

RUN useradd -m -s /bin/bash opencode \
  && mkdir -p /workspace \
  && chown opencode:opencode /workspace \
  && echo "opencode ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

RUN curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | gpg --dearmor -o /usr/share/keyrings/githubcli-archive-keyring.gpg \
  && echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | tee /etc/apt/sources.list.d/github-cli.list > /dev/null \
  && apt-get update \
  && apt-get install -y --no-install-recommends gh \
  && rm -rf /var/lib/apt/lists/*

USER opencode
ENV HOME=/home/opencode \
    PATH="/home/opencode/.opencode/bin:${PATH}"
WORKDIR /home/opencode

RUN mkdir -p /home/opencode/.ssh /home/opencode/.config/opencode /home/opencode/.local/share/opencode \
  && ssh-keyscan github.com >> /home/opencode/.ssh/known_hosts

RUN if [ "$OPENCODE_VERSION" = latest ]; then \
      curl -fsSL https://opencode.ai/v2/install | bash -s -- --no-modify-path; \
    else \
      curl -fsSL https://opencode.ai/v2/install | bash -s -- --no-modify-path --version "$OPENCODE_VERSION"; \
    fi \
  && opencode --version

WORKDIR /workspace
EXPOSE 4096
ENTRYPOINT ["opencode"]
CMD ["serve", "--hostname", "0.0.0.0", "--port", "4096"]
