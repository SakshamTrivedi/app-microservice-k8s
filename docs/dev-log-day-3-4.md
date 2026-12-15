# DevOps Engineering Log — Days 3–4: Multi-Node Kind Cluster & Core Kubernetes Manifests

**Date:** December 15, 2026  
**Repository:** `SakshamTrivedi/app-microservice-k8s`  
**Phase:** Week 1, Days 3–4 (Local Cluster & Core Workloads)  
**AWS Cost Incurred:** $0.00 (100% Local Execution)

## 1. Key Achievements
* **Multi-Node Local Kubernetes Cluster Provisioned:** Created a 3-node cluster (`devops-portfolio`) using Kind (`kind-config.yaml`) consisting of `1 control-plane` node and `2 worker` nodes (`devops-portfolio-worker` and `devops-portfolio-worker2`), pre-configured with `ingress-ready=true` node labels and host port mappings (`8080:80`, `8443:443`).
* **Offline Image Loading Pipeline Verified:** Loaded the local hardened `portfolio-api:v1.0.0` Distroless image directly into the Kind cluster nodes via `kind load docker-image`, eliminating external registry dependencies during local development.
* **Isolated Namespace & Core Workloads Deployed:** Authored declarative YAML manifests inside `k8s-raw/` (`00-namespace.yaml`, `01-deployment.yaml`, `02-service.yaml`) deploying 3 replicas into an isolated `portfolio-dev` namespace behind a `ClusterIP` Service (`portfolio-api-svc`).
* **Production Pod Hardening & Zero-Downtime Rollout Configured:** Enforced `runAsNonRoot: true` (`UID 1001`), `readOnlyRootFilesystem: true`, `allowPrivilegeEscalation: false`, `capabilities.drop: ["ALL"]`, explicit CPU/memory `requests` and `limits`, HTTP `livenessProbe`/`readinessProbe` checks on `/health`, and a `RollingUpdate` strategy (`maxSurge: 1`, `maxUnavailable: 0`).
* **Cross-Node Scheduling & Service Routing Verified:** Confirmed all 3 pods reached `1/1 Running` (`0` restarts) distributed across both worker nodes (`10.244.1.2`, `10.244.3.2`, `10.244.3.3`) and validated HTTP responses through `kubectl port-forward`.

## 2. Issues Faced & Root-Cause Resolutions
* **Immediate `ContainerCreating` State on Initial Inspection:** Running `kubectl get pods` immediately after `kubectl apply` showed `0/1 ContainerCreating`. Confirmed container image unpacking and readiness probe checks completed within seconds, transitioning all 3 pods to `1/1 Running`.
* **`kubectl port-forward` Single-Pod TCP Pinning Behavior:** Observed that consecutive `curl` requests over a single `kubectl port-forward svc/portfolio-api-svc` tunnel routed to the same backing pod (`portfolio-api-6f8f88b6d9-h55vp`). Identified this as expected `port-forward` behavior (which establishes a persistent tunnel to one selected endpoint pod rather than performing per-request L7 load balancing), validating the need for an Ingress Controller in Days 5–6.

## 3. Next Steps (Week 1, Days 5–6)
* Externalize application settings and sensitive tokens using Kubernetes `ConfigMap` and `Secret` resources mounted via `envFrom`.
* Install the NGINX Ingress Controller into Kind and route local HTTP traffic via `api.localtest.me` to observe true multi-pod load balancing.
* Execute live pod failure and `kubectl rollout undo` recovery drills.
