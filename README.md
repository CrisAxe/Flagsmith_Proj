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

### Platform (dev)

```bash
cd ../platform
terraform init
terraform workspace new dev
terraform apply -var-file=dev.tfvars
```

### Platform (dev)

Create the secret file from the example. It is ignored by Git.

```bash
cd ../platform
cp secrets-dev.tfvars.example secrets-dev.tfvars
```

Edit `secrets-dev.tfvars` and replace both `change-me` values.
The database password may only contain letters and numbers.

```bash
terraform init
terraform workspace new dev
terraform apply -var-file=dev.tfvars -var-file=secrets-dev.tfvars
```
### Cluster (dev)

```bash
cd infra/cluster
terraform init
terraform workspace new dev
terraform apply -var-file=dev.tfvars
terraform apply -var-file=dev.tfvars
```

The second apply is needed on a new cluster: minikube enables `default-storageclass` and `storage-provisioner` by itself, and this apply turns them off.
## Verify

## Clean up

## Design decisions

- Upstream change: `src/.dockerignore` now also excludes keys, `.env` files, dependency and build folders from the images.

- The frontend server is packed into one file with esbuild, so the final image needs no `node_modules`.

- Calico is the CNI so that NetworkPolicies are enforced.
- `local-path` is the only StorageClass, so the database volume claim has one default to use.

- Each image tag is a hash of the files the image is built from, so a code change gives a new tag and Kubernetes rolls out the new image.
- `scripts/load-image.sh` loads the images into minikube and fails if the image is not there afterwards.

- On a new cluster, CoreDNS and other system Pods can start before Calico is ready.
  They get an address outside the Calico network and DNS stops working.
  `scripts/fix-pod-network.sh`, run by Terraform, restarts them once Calico is ready.
  
## AI usage
