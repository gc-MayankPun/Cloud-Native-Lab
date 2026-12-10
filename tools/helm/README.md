# Helm

Helm is a package manager for Kubernetes. A Helm chart packages Kubernetes templates, default values, and metadata. A release is an installed instance of a chart.

## Main concepts

- Chart: installable package.
- Values: configurable inputs to templates.
- Release: named installation of a chart.
- Repository or OCI registry: location from which charts are distributed.

## Common commands

```bash
helm version
helm list -A
helm repo list
helm show chart <chart>
helm show values <chart>
helm install <release> <chart> -n <namespace> --create-namespace
helm upgrade --install <release> <chart> -n <namespace> -f values.yaml
helm status <release> -n <namespace>
helm history <release> -n <namespace>
helm uninstall <release> -n <namespace>
```

For OCI charts, use the chart's OCI reference, for example:
```bash
helm show chart oci://ghcr.io/nginx/charts/nginx-gateway-fabric --version <version>
```

## Values and templates

A chart template may reference `.Values.replicaCount`. A values file supplies the value:

```yaml
replicaCount: 2
```

Render before installing:
```bash
helm template demo ./chart -f values.yaml
```

This helps inspect the Kubernetes manifests Helm will generate.

## Release lifecycle

```text
Chart + values
      |
      v
Template rendering
      |
      v
Kubernetes manifests
      |
      v
Kubernetes API
      |
      v
Release state
```

Helm does not replace Kubernetes controllers. It creates or updates Kubernetes API resources; Kubernetes controllers reconcile them.

## Debugging

```bash
helm status <release> -n <namespace>
helm get values <release> -n <namespace>
helm get manifest <release> -n <namespace>
helm history <release> -n <namespace>
```

Then inspect the actual Kubernetes resources:
```bash
kubectl get pods,deployments,services -n <namespace>
kubectl get events -n <namespace> --sort-by=.metadata.creationTimestamp
```

## Versioning

Pin chart versions in repeatable setup instructions. Chart version and application version are not necessarily the same thing.
