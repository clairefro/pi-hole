FROM node:22-bookworm-slim

# Basic dev tools Pi will use inside the container
RUN apt-get update && apt-get install -y --no-install-recommends \
    git curl jq ripgrep fd-find ca-certificates build-essential python3 gettext-base \
    && rm -rf /var/lib/apt/lists/* \
    && git config --system --add safe.directory /workspace

# Install Pi globally (non-interactive)
RUN npm install -g --ignore-scripts @earendil-works/pi-coding-agent

# Run as the non-root 'node' user (uid 1000)
USER node
WORKDIR /workspace