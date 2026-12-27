# Flagsmith on Kubernetes

## Application

## Prerequisites

## Build
API image:

```bash
docker build -f api/Dockerfile -t flagsmith-api:dev src
trivy image --output trivy-api.txt flagsmith-api:dev
```

Frontend image:

```bash
docker build -f frontend/Dockerfile -t flagsmith-frontend:dev src
trivy image --output trivy-frontend.txt flagsmith-frontend:dev
```

Scanned with Trivy 0.77.0 on 2026-12-27.
## Run locally

Copy `.env.example` to `.env` and replace both values with random ones (`openssl rand -hex 32`).

```bash
docker compose build
docker compose up -d
docker compose ps -a
```

Open http://localhost:8080. Stop it with `docker compose down` (add `-v` to delete the data).

## Deploy

## Verify

## Clean up

## Design decisions

- Upstream change: `src/.dockerignore` now also excludes keys, `.env` files, dependency and build folders from the images.

- The frontend server is packed into one file with esbuild, so the final image needs no `node_modules`.

## AI usage
