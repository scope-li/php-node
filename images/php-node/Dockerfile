# Base: PHP CLI (Debian Bookworm), PHP version is configurable
ARG PHP_VERSION=8.3
FROM php:${PHP_VERSION}-cli-bookworm

# Build args for Node and CLI versions
ARG NODE_MAJOR=22
ARG CODEX_VERSION=latest
ARG CLAUDE_VERSION=latest
ARG QWEN_VERSION=latest

# ---------------------------------------------------------
# 1) System tools / essentials
# ---------------------------------------------------------
RUN apt-get update && apt-get install -y --no-install-recommends \
      git \
      jq \
      unzip \
      zip \
      ca-certificates \
      curl \
      bash \
      python3 \
      python3-pip \
    && rm -rf /var/lib/apt/lists/*

# ---------------------------------------------------------
# 2) Node.js (e.g., 22.x)
# ---------------------------------------------------------
RUN curl -fsSL "https://deb.nodesource.com/setup_${NODE_MAJOR}.x" | bash - \
    && apt-get update && apt-get install -y --no-install-recommends nodejs \
    && rm -rf /var/lib/apt/lists/*

# ---------------------------------------------------------
# 3) PHP Composer
# ---------------------------------------------------------
RUN curl -sS https://getcomposer.org/installer \
    | php -- --install-dir=/usr/local/bin --filename=composer

# ---------------------------------------------------------
# 4) LLM-CLIs: codex-cli, Claude Code, Qwen Code
# ---------------------------------------------------------
RUN npm install -g \
      codex-cli@${CODEX_VERSION} \
      @anthropic-ai/claude-code@${CLAUDE_VERSION} \
      @qwen-code/qwen-code@${QWEN_VERSION}

# ---------------------------------------------------------
# 5) GitLab CLI (glab) via bookworm-backports
# ---------------------------------------------------------
RUN echo "deb http://deb.debian.org/debian bookworm-backports main" \
      > /etc/apt/sources.list.d/backports.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends -t bookworm-backports glab \
    && rm -rf /var/lib/apt/lists/*

# ---------------------------------------------------------
# 6) GitHub CLI (gh)
# ---------------------------------------------------------
RUN curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg \
      | dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg \
    && chmod go+r /usr/share/keyrings/githubcli-archive-keyring.gpg \
    && echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] \
      https://cli.github.com/packages stable main" \
      > /etc/apt/sources.list.d/github-cli.list \
    && apt-get update && apt-get install -y --no-install-recommends gh \
    && rm -rf /var/lib/apt/lists/*

# ---------------------------------------------------------
# 7) Environment / Defaults
# ---------------------------------------------------------
ENV NODE_ENV=production \
    COMPOSER_ALLOW_SUPERUSER=1

WORKDIR /workspace

CMD ["bash"]
