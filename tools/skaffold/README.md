# Skaffold

Skaffold automates the development loop for Kubernetes applications. It can build images, tag them, deploy manifests or Helm releases, and stream logs while watching source changes.

## Development loop

```text
Source change
    |
    v
Build image
    |
    v
Tag image
    |
    v
Deploy to Kubernetes
    |
    v
Watch logs / sync files
    |
    v
Repeat
```

## Common commands

```bash
skaffold diagnose
skaffold dev
skaffold dev --tail
skaffold dev --verbosity=info
skaffold build
skaffold deploy
skaffold delete
```

`dev` is a development loop and usually cleans up deployed resources when it exits, depending on configuration. Read the project's configuration before running it against shared clusters.

## Configuration

A simplified `skaffold.yaml` shape:
```yaml
apiVersion: skaffold/v4beta14
kind: Config
metadata:
  name: sample-app
build:
  artifacts:
    - image: localhost:5000/sample-app
      context: .
      docker:
        dockerfile: Dockerfile
manifests:
  rawYaml:
    - k8s/*.yaml
```

Use the API version supported by the installed Skaffold version. Validate with:
```bash
skaffold diagnose
```

## Image naming

The image name in the build configuration must line up with the image reference used by the Kubernetes workload, or Skaffold must be able to rewrite it. A local registry is one way to make built images available to the cluster.

## Troubleshooting

- Build fails: inspect Dockerfile, build context, dependency installation, and logs.
- Image pull fails: verify tag, registry reachability, imagePullSecrets, and node runtime access.
- Deployment fails: inspect rendered manifests and Kubernetes events.
- Changes do not appear: verify file sync, rebuild behavior, Pod rollout, and browser caching.

## Local workflow notes

This lab uses Skaffold with a local registry and a kubeadm cluster backed by containerd. The kubeconfig context alias `docker-desktop` is a compatibility alias in this environment, not evidence that Docker Desktop is installed. Verify the active context before deploying.
