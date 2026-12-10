# kubectl

`kubectl` is the command-line client for the Kubernetes API. It sends authenticated API requests to the cluster selected by the current kubeconfig context.

## Contexts

```bash
kubectl config get-contexts
kubectl config current-context
kubectl config use-context <context-name>
```

A context combines a cluster, user/credentials, and optional namespace. A context name is only a local alias; it does not prove that the cluster is Docker Desktop or any other distribution.

## Read resources

```bash
kubectl get nodes
kubectl get pods -A
kubectl get deployments -A
kubectl get services -A
kubectl get events -A --sort-by=.metadata.creationTimestamp
```

## Inspect resources

```bash
kubectl describe pod <pod> -n <namespace>
kubectl get pod <pod> -n <namespace> -o yaml
kubectl explain deployment.spec
```

`get` gives a concise view. `describe` includes related events and status. `-o yaml` shows the API object representation.

## Apply declarative configuration

```bash
kubectl apply -f deployment.yaml
kubectl diff -f deployment.yaml
kubectl delete -f deployment.yaml
```

Keep manifests in version control. Review diffs before applying changes to important environments.

## Logs and execution

```bash
kubectl logs <pod> -n <namespace>
kubectl logs <pod> -c <container> -n <namespace>
kubectl logs <pod> --previous -n <namespace>
kubectl exec -it <pod> -n <namespace> -- sh
```

Use `--previous` when a container restarted and you need the preceding container's logs.

## Rollouts

```bash
kubectl rollout status deployment/<name> -n <namespace>
kubectl rollout history deployment/<name> -n <namespace>
kubectl rollout undo deployment/<name> -n <namespace>
```

## Useful output formats

```bash
kubectl get pods -o wide
kubectl get pods -o yaml
kubectl get pods -o json
kubectl get pods -o custom-columns=NAME:.metadata.name,STATUS:.status.phase,NODE:.spec.nodeName
```

## Safe operating habits

- Check the current context before applying or deleting.
- Specify namespaces when ambiguity is possible.
- Use `kubectl diff` before applying large changes.
- Avoid copying secrets into terminal history or public notes.
- Do not delete cluster-wide resources without understanding their scope.
