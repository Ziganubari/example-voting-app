# Capstone 1: Ship It

Fork of the Docker example-voting-app. I containerized it safely, built a CI pipeline that
scans and publishes images, made an AKS cluster with Terraform, deployed with Helm and showed a rollback.

## Architecture

```mermaid
flowchart LR
A[Push] --> B[GitHub Actions: build]
B --> C[Trivy Scan]
C --> D[GHCR image tagged with commit SHA]
T[Terraform] --> K[AKS cluster]
H[Helm chart] --> K
D -.-> H
U[User] --> V[vote]
V --> R[(redis)] --> W[worker] --> P[(postgres)] 
P --> S[result]
```

## Base images

|Service | Former base image | Current base image |
|------- | ----------------- | ------------------ |
| vote   | python:3.11-slim | python:3.14.10-alpine3.24 |
| result | node:18-slim | node:26.13.1-alpine3.24 |
| worker | dotnet sdk 7.0 and runtime 7.0 | dotnet 10.0 sdk and runtime, alpine3.24 |
| db | postgres:15-alpine | postgress:17.2-alpine |
| redis | redis alpine | redis:7.4.1-alpine |

Also: mukti-satge builds, non-root users with explict UID/GID (vote 10001, worker 10002, result node), 
pip and npm removed from final images.

- Pipeline: `.github/workflows/ci.yml` build vote, result and worker, scans with Trivy, pushes to GHCR.
- Terraform: `terraform/main.tf` creates rg-voting and the AKS cluster aks-voting. No keys in code.
login is `az login` plus the ARM_SUBCRIPTION_ID variable
-Helm: `helm/voting-app` is the chart. Commands: `helm upgrade --install voting-app ./helm/voting-app -f ./helm/voting-app/values.yaml`, then `helm rollback voting-app 1`

## Status
Images are build, scanned and the published by the pipline. The Helm deploy is still run by hand. 