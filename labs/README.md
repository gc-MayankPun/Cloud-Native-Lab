# Hands-on Labs

This folder contains reproducible experiments. Each lab should state its prerequisites, setup, actions, expected observations, cleanup, and what the experiment proves.

## Lab 01: Inspect the local Kubernetes cluster

```bash
kubectl config current-context
kubectl get nodes -o wide
kubectl get pods -A
kubectl get nodes -o jsonpath='{.items[0].status.nodeInfo.containerRuntimeVersion}{"\n"}'
systemctl is-active containerd kubelet
```

Record:
- Current context.
- Node status and Kubernetes version.
- Container runtime.
- System services.
- Core system Pods.

## Lab 02: Deploy a web server

Create `web.yaml`:
```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: lab-web
spec:
  replicas: 2
  selector:
    matchLabels:
      app: lab-web
  template:
    metadata:
      labels:
        app: lab-web
    spec:
      containers:
        - name: nginx
          image: nginx:stable
          ports:
            - containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: lab-web
spec:
  selector:
    app: lab-web
  ports:
    - port: 80
      targetPort: 80
```

Apply and test:
```bash
kubectl apply -f web.yaml
kubectl get deploy,rs,pods,svc
kubectl port-forward svc/lab-web 8080:80
```

In another terminal:
```bash
curl -I http://127.0.0.1:8080/
```

Cleanup:
```bash
kubectl delete -f web.yaml
```

## Lab 03: Observe self-healing

Deploy two replicas, delete one Pod, and watch the ReplicaSet create a replacement:
```bash
kubectl get pods -l app=lab-web -w
kubectl delete pod <one-pod-name>
```

Observe that the Pod name changes. The controller creates a replacement rather than resurrecting the deleted Pod object.

## Lab 04: Test Service discovery

Deploy a test Pod and resolve the Service:
```bash
kubectl run dns-test --rm -it --image=busybox:1.36 --restart=Never -- nslookup lab-web.default.svc.cluster.local
```

Run this while the Service exists.

## Lab 05: Explore Gateway API traffic

Inspect the existing resources:
```bash
kubectl get gatewayclass
kubectl get gateway -A
kubectl get httproutes -A
kubectl get svc,endpointslices -A
```

Test:
```bash
curl -i http://api.localhost/
curl -i http://notification.localhost/
curl -i http://sandbox.localhost/api/sandbox/health
```

Trace a failed request through route status, backend Service, EndpointSlices, Pod readiness, and application logs.

## Lab 06: Build and publish an image

Build an image and push it to a local registry:
```bash
docker build -t localhost:5000/lab-app:1.0 .
docker push localhost:5000/lab-app:1.0
curl http://localhost:5000/v2/
```

Then reference that exact image from a Kubernetes Deployment. Verify the node can pull or access the image.

## Lab report template

For every lab, document:

1. Objective
2. Prerequisites
3. Architecture
4. Commands and configuration
5. Expected output
6. Actual observations
7. Troubleshooting
8. Cleanup
9. What I learned
