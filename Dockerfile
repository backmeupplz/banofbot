FROM node:22.24.0-bookworm-slim@sha256:bb1bfa8eeb0ecbb463fc52f1b689d147b73f53cc57ab6cf0d22eb27504e27070
# bookworm-security fixes land before the base image is rebuilt; this layer takes them whenever it rebuilds (base bump or no_cache deploy)
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get upgrade -y && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY package.json yarn.lock ./
# Only the runtime dependencies: a smaller image exports and starts faster.
# yarn 1 corrupts a cache two installs write at once
RUN --mount=type=cache,target=/usr/local/share/.cache/yarn,sharing=locked yarn install --frozen-lockfile --production
# The runtime only runs node; the npm bundled with node 22 carries CVEs Renovate can't bump, so drop it
RUN rm -rf /usr/local/lib/node_modules/npm /usr/local/bin/npm /usr/local/bin/npx
COPY . .
ENV NODE_ENV=production
CMD ["node", "app.js"]
