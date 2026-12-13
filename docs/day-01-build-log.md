# DevOps Engineering Log — Day 1: Workstation Setup & Hardened Microservice Build

**Date:** December 13, 2026  
**Repository:** `SakshamTrivedi/app-microservice-k8s`  
**Phase:** Step 0 (Pre-Flight Setup) & Week 1, Days 1–2 (Production Docker Foundation)  
**AWS Cost Incurred:** $0.00 (100% Local Execution)

## 1. Key Achievements
* **Local Cloud-Native Toolchain Installed:** Configured macOS (Apple Silicon / `darwin_arm64`) with Docker Desktop, `kubectl` (v1.37.4), `kind` (v0.33.0), `helm` (v4.3.3), `trivy` (v0.77.0), `aws-cli` (v2.43.7), `terraform` (v1.17.3), and GitHub CLI (`gh`).
* **Portfolio Repository Scaffolded:** Created and structured `app-microservice-k8s` on GitHub with `src/`, `k8s-raw/`, `helm-chart/`, `.gitignore`, and `.dockerignore`.
* **Cloud-Native Python Microservice Built:** Developed a FastAPI application (`src/main.py`) exposing `/` (service metadata and pod hostname), `/health` (Kubernetes liveness/readiness probe target), and `/metrics` (Prometheus metrics endpoint).
* **Hardened Multi-Stage Container Engineered:** Built a two-stage `Dockerfile` compiling isolated Python virtual environment dependencies in `python:3.11-slim-bookworm` and copying runtime artifacts into `gcr.io/distroless/python3-debian12:nonroot` (running strictly as non-root `UID 1001`, with no shell or package manager).
* **Vulnerability Remediation Verified with Trivy:** Reduced OS package footprint from 87 packages down to 34 minimal runtime libraries and eliminated 100% of Python application CVEs (0 `HIGH`/`CRITICAL` vulnerabilities across all `python-pkg` dependencies).

## 2. Issues Faced & Root-Cause Resolutions
* **Homebrew `kubectl` Path Shadowing:** `/usr/local/bin` preceded `/opt/homebrew/bin` in `$PATH`. Resolved by prepending `/opt/homebrew/bin` in `~/.zshrc`.
* **`brew install terraform` Formula Error:** Terraform requires HashiCorp's official tap. Resolved via `brew tap hashicorp/tap` and `brew install hashicorp/tap/terraform`.
* **GitHub HTTPS Password Deprecation:** Resolved by installing `gh` CLI and authenticating via `gh auth login`.
* **Nested Git Directory (`app-microservice-k8s/app-microservice-k8s`):** Flattened by moving the inner repository to a temporary folder and removing the outer wrapper directory.
* **Dockerfile Syntax & Line-Break Errors:** Fixed missing newline breaks and `ENV` line continuations by writing clean single-line instructions.
* **Trivy CVEs in `starlette` & Base Debian OS:** Resolved by upgrading `fastapi>=0.135.0` and switching the runtime base image to `gcr.io/distroless/python3-debian12:nonroot`.
* **Container Startup `ImportError` (`Resposnse` typo):** Diagnosed via `docker logs api-test`, corrected to `Response` in `src/main.py`, rebuilt `portfolio-api:v1.0.0`, and verified `HTTP/1.1 200 OK`.

## 3. Next Steps (Week 1, Days 3–4)
* Spin up a 3-node local Kubernetes cluster (`1 control-plane + 2 workers`) using Kind.
* Load `portfolio-api:v1.0.0` into Kind and write raw Kubernetes YAML manifests (`Namespace`, `Deployment`, `Service`).
