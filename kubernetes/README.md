# Kubernetes

Kubernetes is a declarative container orchestration system. You describe the desired state of an application, and control-plane components continuously work to make the cluster match that state.

## 1. Cluster architecture

A cluster contains a control plane and worker nodes. A single-node learning cluster can run control-plane and workload components on the same machine.

```text
                 kubectl
                    |
                    v
              kube-apiserver
                    |
        +-----------+-----------+
        |           |           |
   scheduler   controller   etcd
               manager
                    |
              kubelet on node
                    |
                containerd
                    |
                containers
```

Core components:

- **kube-apiserver:** front door for Kubernetes API requests.
- **etcd:** consistent key-value store for cluster state.
- **kube-scheduler:** assigns unscheduled Pods to suitable nodes.
- **kube-controller-manager:** runs controllers that reconcile desired and actual state.
- **kubelet:** node agent that ensures assigned Pods are running.
- **container runtime:** pulls images and manages containers.
- **kube-proxy or an alternative data plane:** implements Service networking behavior, depending on cluster configuration.

## 2. Declarative reconciliation

A Deployment manifest says how many replicas should exist. The Deployment controller creates or updates ReplicaSets; the ReplicaSet controller ensures the desired number of Pods exists.

```text
Deployment
   |
   v
ReplicaSet
   |
   v
Pods
```

If a Pod disappears, the controller notices the mismatch and creates a replacement. Kubernetes does not generally "repair" the old Pod; it reconciles the desired state by creating resources as needed.

## 3. Pods

A Pod is the smallest deployable Kubernetes unit. It can contain one or more tightly coupled containers that share a network namespace and can share volumes.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: web
spec:
  containers:
    - name: web
      image: nginx:stable
      ports:
        - containerPort: 80
```

Apply and inspect:
```bash
kubectl apply -f pod.yaml
kubectl get pods -o wide
kubectl describe pod web
kubectl logs web
kubectl delete pod web
```

Pods are generally disposable. For long-running application workloads, use a Deployment rather than managing individual Pods.

## 4. Deployments and ReplicaSets

A Deployment manages stateless application replicas and rolling updates.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
spec:
  replicas: 2
  selector:
    matchLabels:
      app: web
  template:
    metadata:
      labels:
        app: web
    spec:
      containers:
        - name: web
          image: nginx:stable
          ports:
            - containerPort: 80
```

Commands:
```bash
kubectl apply -f deployment.yaml
kubectl get deployments,replicasets,pods
kubectl rollout status deployment/web
kubectl rollout history deployment/web
kubectl rollout undo deployment/web
```

The selector must match the Pod template labels.

## 5. Services and stable networking

Pod IPs are ephemeral. A Service provides a stable virtual endpoint for a group of Pods selected by labels.

Common Service types:

- `ClusterIP`: internal cluster access.
- `NodePort`: exposes a port on each node.
- `LoadBalancer`: requests an external load balancer from the environment.
- `ExternalName`: maps a Service name to a DNS name.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: web
spec:
  selector:
    app: web
  ports:
    - name: http
      port: 80
      targetPort: 80
```

Inspect:
```bash
kubectl get svc
kubectl get endpointslices
kubectl describe svc web
```

A Service selector finds matching Pods. If there are no endpoints, check the selector, Pod labels, readiness, and namespace.

## 6. Cluster DNS

Kubernetes normally provides DNS records for Services. A Service called `web` in namespace `default` can be reached as `web.default.svc.cluster.local` from within the cluster.

```text
Pod -> cluster DNS -> Service name resolution -> Service virtual IP -> selected Pod
```

Useful checks:
```bash
kubectl get pods -n kube-system
kubectl get svc -n kube-system
kubectl run dns-test --rm -it --image=busybox:1.36 --restart=Never -- nslookup kubernetes.default
```

## 7. ConfigMaps and Secrets

A ConfigMap stores non-confidential configuration. A Secret stores sensitive values, but base64 encoding is not encryption. Protect Secrets with RBAC, encryption at rest, and appropriate operational controls.

ConfigMap example:
```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: app-config
data:
  LOG_LEVEL: info
```

Use it in a Pod:
```yaml
envFrom:
  - configMapRef:
      name: app-config
```

Do not commit real passwords, API keys, or tokens to Git.

## 8. Health probes

- **Startup probe:** gives slow-starting applications time to initialize.
- **Readiness probe:** determines whether a Pod should receive Service traffic.
- **Liveness probe:** determines whether a container should be restarted.

A failed readiness probe removes a Pod from ready endpoints; it does not by itself restart the container. A failed liveness probe can trigger a restart.

## 9. Resource requests and limits

Requests influence scheduling and represent the resource amount Kubernetes should reserve for a container. Limits cap resource consumption.

```yaml
resources:
  requests:
    cpu: "100m"
    memory: "128Mi"
  limits:
    cpu: "500m"
    memory: "512Mi"
```

CPU limits throttle CPU. Memory limit breaches can result in an OOM kill.

## 10. Storage

- `emptyDir`: temporary storage shared by containers in a Pod; removed when the Pod is removed from its node.
- `PersistentVolume` (PV): cluster storage resource.
- `PersistentVolumeClaim` (PVC): request for storage.
- `StorageClass`: describes dynamic provisioning behavior.

A PVC decouples an application from the details of the underlying storage provider.

## 11. Namespaces

Namespaces divide cluster resources into logical scopes. They are useful for organization, access control, and policy boundaries, but are not a complete security boundary by themselves.

```bash
kubectl get namespaces
kubectl get pods -A
kubectl get deployments -n default
```

## 12. RBAC

Role-Based Access Control determines which identities can perform which API actions.

- `Role`: permissions within a namespace.
- `ClusterRole`: cluster-scoped or reusable permissions.
- `RoleBinding`: grants a Role or ClusterRole within a namespace.
- `ClusterRoleBinding`: grants a ClusterRole cluster-wide.

Follow least privilege. Avoid giving application service accounts broad cluster-admin access.

## 13. Rollouts and updates

Update an image:
```bash
kubectl set image deployment/web web=nginx:1.27
kubectl rollout status deployment/web
```

Rollback:
```bash
kubectl rollout undo deployment/web
```

Use immutable image tags or digests for reproducible deployments. Avoid relying on `latest` for controlled releases.

## 14. Troubleshooting workflow

Start broad, then narrow down:

```bash
kubectl get nodes
kubectl get pods -A -o wide
kubectl get events -A --sort-by=.metadata.creationTimestamp
kubectl describe pod <pod> -n <namespace>
kubectl logs <pod> -n <namespace>
kubectl logs <pod> -n <namespace> --previous
```

Typical states:
- `Pending`: scheduling or storage issue.
- `ImagePullBackOff`: image reference, registry, credentials, or network issue.
- `CrashLoopBackOff`: container repeatedly exits.
- `Running` but not `Ready`: readiness probe or application readiness issue.

## 15. Local cluster notes

This learning environment uses kubeadm, containerd, Flannel, and CoreDNS on Arch Linux. Docker may be used as an image-building tool, but Kubernetes uses containerd as its CRI runtime.

Verify rather than assume:
```bash
kubectl get nodes -o wide
kubectl get pods -A
kubectl get nodes -o jsonpath='{.items[0].status.nodeInfo.containerRuntimeVersion}{"\n"}'
sudo crictl info
systemctl is-active containerd kubelet
```

## Key takeaways

Kubernetes is a reconciliation system built around an API. Pods run workloads; Deployments manage replicas; Services provide stable discovery; controllers continuously reconcile desired state. Debug from node and Pod state through events, logs, probes, networking, and storage.
