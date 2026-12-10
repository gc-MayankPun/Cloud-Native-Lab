# Troubleshooting Playbook

Troubleshooting should follow evidence from the outside inward. Avoid changing multiple components at once because that makes cause and effect difficult to identify.

## 1. Start with the symptom

Write down:
- Exact command or URL.
- Exact error/status code.
- Whether the problem is reproducible.
- What changed immediately before it started.
- Whether the failure affects one Pod, one Service, or the whole cluster.

## 2. Kubernetes node is NotReady

```bash
kubectl get nodes -o wide
kubectl describe node <node>
systemctl status kubelet containerd --no-pager
sudo journalctl -u kubelet -n 100 --no-pager
sudo journalctl -u containerd -n 100 --no-pager
```

Check runtime connectivity, kubelet health, CNI readiness, disk pressure, and node conditions. Do not reset the cluster as the first response.

## 3. Pod is Pending

```bash
kubectl describe pod <pod> -n <namespace>
kubectl get events -n <namespace> --sort-by=.metadata.creationTimestamp
```

Look for:
- Insufficient CPU or memory.
- Node selectors or affinity that match no nodes.
- Untolerated taints.
- Unbound PVCs.
- Scheduling constraints.

## 4. ImagePullBackOff

```bash
kubectl describe pod <pod> -n <namespace>
kubectl get pod <pod> -n <namespace> -o jsonpath='{.spec.containers[*].image}{"\n"}'
```

Check image spelling, tag/digest, registry availability, credentials, DNS, and whether the node runtime can reach the registry.

A successful `docker pull` on the host does not always prove containerd on the node can access the same image or registry configuration.

## 5. CrashLoopBackOff

```bash
kubectl logs <pod> -n <namespace>
kubectl logs <pod> -n <namespace> --previous
kubectl describe pod <pod> -n <namespace>
```

Check application startup errors, missing environment variables, incorrect command/arguments, mounted files, permissions, and probe configuration.

## 6. Service has no endpoints

```bash
kubectl describe svc <service> -n <namespace>
kubectl get pods -n <namespace> --show-labels
kubectl get endpointslices -n <namespace>
```

Check whether Service selectors match Pod labels and whether Pods are Ready. Also confirm the targetPort matches the application listening port.

## 7. DNS failure inside a Pod

```bash
kubectl get pods -n kube-system
kubectl get svc -n kube-system
kubectl run dns-test --rm -it --image=busybox:1.36 --restart=Never -- nslookup kubernetes.default
```

Check CoreDNS health, Pod DNS configuration, CNI connectivity, and NetworkPolicies.

## 8. Gateway API route is not working

```bash
kubectl get gatewayclass
kubectl describe gateway <gateway> -n <namespace>
kubectl describe httproute <route> -n <namespace>
kubectl get svc,endpointslices -A
kubectl get pods -n nginx-gateway -o wide
```

Check:
1. GatewayClass accepted.
2. Gateway accepted and programmed.
3. Listener allows the route.
4. HTTPRoute accepted.
5. References resolved.
6. Backend Service exists.
7. Service has ready endpoints.
8. Hostname and path match the request.

## 9. HTTP status clues

| Status | Common interpretation |
|---|---|
| 400 | Request malformed or invalid |
| 401 | Authentication missing/invalid |
| 403 | Request understood but forbidden |
| 404 | No matching route/resource, or app returned not found |
| 429 | Rate limit |
| 500 | Application/server error |
| 502 | Gateway/proxy received invalid upstream response |
| 503 | Service/backend unavailable |
| 504 | Upstream timeout |

The status alone does not identify the failing component. Inspect response headers, gateway logs, and application logs.

## 10. Service management caution

This lab uses kubeadm with containerd. Stopping kubelet and containerd affects Kubernetes operation. A container process may briefly remain visible even after services are stopped, so verify the API, node status, runtime, and service state separately.

```bash
systemctl is-active containerd kubelet
kubectl get nodes
kubectl get pods -A
sudo crictl ps -a
```

Do not infer cluster health from one command.

## 11. Evidence-first checklist

- [ ] Reproduce the exact failure.
- [ ] Identify the layer: client, DNS, network, gateway, Service, Pod, application, or runtime.
- [ ] Inspect status and events.
- [ ] Inspect logs at the failing layer.
- [ ] Change one thing at a time.
- [ ] Re-test the original request.
- [ ] Record root cause and fix.
