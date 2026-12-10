# containerd

containerd is an industry-standard container runtime daemon. It manages image transfer and storage, container execution, and lifecycle operations. Kubernetes commonly communicates with it through the Container Runtime Interface (CRI).

## Runtime path

```text
kubelet
  |
  | CRI gRPC
  v
containerd
  |
  v
OCI runtime (often runc)
  |
  v
Linux kernel
```

The runtime creates and manages containers. Kubernetes control-plane components decide what should run; kubelet on each node asks the runtime to make assigned Pods happen.

## Check service health

```bash
systemctl status containerd --no-pager
systemctl is-active containerd
sudo journalctl -u containerd -n 100 --no-pager
```

## Inspect CRI workloads

```bash
sudo crictl info
sudo crictl pods
sudo crictl ps -a
sudo crictl images
```

`crictl` is usually the most useful tool for examining Kubernetes-managed containers on a CRI node.

## ctr versus crictl

- `ctr` is a low-level containerd client and exposes containerd concepts directly.
- `crictl` speaks the CRI interface and is oriented toward Kubernetes runtime troubleshooting.
- `docker` talks to Docker Engine, which may itself use containerd internally.

These commands do not necessarily show the same workload inventory.

## Kubernetes runtime verification

```bash
kubectl get nodes -o jsonpath='{range .items[*]}{.metadata.name}{"  "}{.status.nodeInfo.containerRuntimeVersion}{"\n"}{end}'
```

This reports the runtime version advertised by each node.

## Caution

Stopping containerd can disrupt kubelet and running Kubernetes workloads. Understand the effect before stopping services. On a learning machine, stop Kubernetes deliberately and verify state afterward rather than assuming Pods disappear immediately.
