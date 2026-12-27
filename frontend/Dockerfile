# Stage 1: build the web app
FROM node:24-bookworm-slim AS build
WORKDIR /app
# Dependency files first, so Docker can reuse this layer
COPY frontend/package.json frontend/package-lock.json frontend/.npmrc ./
# npm runs a script after installing that needs these folders
COPY frontend/bin ./bin
COPY frontend/env ./env
RUN ENV=selfhosted npm ci --omit=dev --no-audit --no-fund
COPY frontend ./
# Build the pages, then pack the server into one file
RUN npm run bundle \
    && npx --yes esbuild@0.28.2 api/index.js --bundle --platform=node --target=node24 --outfile=server.js

# Stage 2: the final image
FROM node:24-bookworm-slim
ENV NODE_ENV=production
WORKDIR /app
# Only the server and the built pages, no node_modules
COPY --from=build /app/server.js ./
COPY --from=build /app/public ./public
COPY .release-please-manifest.json ./.versions.json
# UID 1000 is the unprivileged "node" user
USER 1000
EXPOSE 8080
CMD ["node", "server.js"]