# Projects

Projects combine multiple concepts into working systems. Keep each project's architecture, manifests, source code, and operational notes together.

## Project 01: Local cloud-native application platform

### Goal

Run several small services in Kubernetes and expose them through one Gateway API entry point.

### Example architecture

```text
                         Browser / curl
                               |
                         Host :80 / :443
                               |
                        NGINX data plane
                               |
                    Gateway + HTTPRoutes
                      /        |        \
                     /         |         \
               core-svc   notification   sandbox-svc
                   |           |              |
                Pods         Pods            Pods
```

### Components

- Core API
- Notification API
- Sandbox API
- Kubernetes Deployments and Services
- Gateway API Gateway and HTTPRoutes
- NGINX Gateway Fabric
- Local container registry
- Skaffold development workflow

### Operational checklist

```bash
kubectl get nodes
kubectl get pods -A
kubectl get gatewayclass
kubectl get gateway -n nginx-gateway
kubectl get httproutes -A
kubectl get svc,endpointslices -A
```

Smoke tests:
```bash
curl -i http://api.localhost/
curl -i http://notification.localhost/
curl -i http://sandbox.localhost/api/sandbox/health
```

### What to document

- Service boundaries and API contracts.
- Image build and tag strategy.
- Deployment and Service manifests.
- Gateway and route attachment.
- Health checks and resource requests.
- Failure modes and recovery.
- How to reproduce the environment from a clean cluster.

## Project 02: Disposable development sandbox

### Goal

Create an isolated, temporary coding environment per user session.

### Conceptual architecture

```text
Browser
  |
  v
Express orchestrator
  |
  +---- Kubernetes API: create Pod / Service / HTTPRoute
  |
  +---- Preview container
  |
  +---- Terminal communication agent
  |
  +---- Workspace synchronization sidecar
```

A sandbox Pod can use a shared `emptyDir` volume mounted by tightly related containers. The orchestrator creates the workload and exposes it through a Service and route.

### Important design concerns

- Authentication and authorization before creating sandboxes.
- CPU, memory, storage, and Pod-count quotas.
- Per-sandbox isolation and network policy.
- Avoid privileged containers unless absolutely necessary.
- Restrict host access and mounted credentials.
- Lifecycle cleanup and idle timeouts.
- Validate all user-supplied image names, commands, paths, and identifiers.
- Treat terminal access as remote code execution and design the security boundary accordingly.

### Lifecycle

```text
Request sandbox
      |
Authenticate and authorize
      |
Create Pod + Service + Route
      |
Wait for readiness
      |
Return preview and terminal endpoints
      |
User works
      |
Delete resources on expiry / request
```

## Project documentation standard

Every project should include:
- Problem statement and goals.
- Architecture diagram.
- Technology choices and trade-offs.
- Repository structure.
- Local prerequisites.
- Setup and deployment steps.
- Configuration reference without secrets.
- API endpoints.
- Testing and troubleshooting.
- Security considerations.
- Cleanup and future improvements.
