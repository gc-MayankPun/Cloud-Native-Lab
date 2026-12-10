# Kubernetes Gateway API

Gateway API is a Kubernetes API for modeling service networking and traffic routing. It provides role-oriented resources and more expressive routing than the original Ingress API.

## 1. Why Gateway API?

Ingress provides a relatively compact HTTP routing API, but implementations often rely on controller-specific annotations for advanced features. Gateway API separates infrastructure ownership from application routing.

Typical roles:
- Infrastructure provider or cluster operator manages GatewayClass.
- Platform operator manages Gateway infrastructure and Gateway listeners.
- Application developer manages HTTPRoute resources.

## 2. Main resources

- **GatewayClass:** identifies a class of Gateway implementation and its controller.
- **Gateway:** requests a listener-bearing traffic entry point.
- **HTTPRoute:** describes HTTP host/path/header matching and backend forwarding.
- **ReferenceGrant:** permits certain cross-namespace references.
- **GRPCRoute, TLSRoute, TCPRoute, UDPRoute:** protocol-specific route types, depending on installed CRDs and implementation support.

```text
GatewayClass
    |
    v
  Gateway <----- HTTPRoute
    |                |
    v                v
Gateway controller  Backend Service
```

## 3. GatewayClass

A GatewayClass is cluster-scoped and points to a controller implementation.

Inspect:
```bash
kubectl get gatewayclass
kubectl describe gatewayclass nginx
```

The `Accepted` condition indicates whether the controller accepts the class.

## 4. Gateway

A Gateway defines listeners, such as HTTP on port 80 or HTTPS on port 443.

Example shape:
```yaml
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata:
  name: example-gateway
  namespace: default
spec:
  gatewayClassName: nginx
  listeners:
    - name: http
      protocol: HTTP
      port: 80
      allowedRoutes:
        namespaces:
          from: Same
```

The controller provisions or configures the data plane. A Gateway resource is not itself a proxy process.

## 5. HTTPRoute

An HTTPRoute attaches routing rules to a Gateway and forwards matching traffic to backend Services.

```yaml
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata:
  name: app-route
  namespace: default
spec:
  parentRefs:
    - name: example-gateway
  hostnames:
    - app.localhost
  rules:
    - matches:
        - path:
            type: PathPrefix
            value: /
      backendRefs:
        - name: app-service
          port: 80
```

The backend reference is a Kubernetes Service and port, not normally a Pod IP.

## 6. Host-based and path-based routing

Host-based routing chooses an application by hostname:
- `api.localhost` -> core API
- `notification.localhost` -> notification API

Path-based routing chooses by URI:
- `app.localhost/api` -> API Service
- `app.localhost/` -> frontend Service

The exact matching and precedence behavior is defined by Gateway API and the implementation's conformance.

## 7. Status conditions

Inspect resource status:
```bash
kubectl get gatewayclass
kubectl get gateway -A
kubectl describe gateway <gateway> -n <namespace>
kubectl get httproutes -A
kubectl describe httproute <route> -n <namespace>
```

Important conditions include:
- `Accepted`: the controller accepted the configuration.
- `Programmed`: the data plane has been configured.
- `ResolvedRefs`: referenced resources were resolved.
- `Programmed` and `Accepted` are not substitutes for testing the actual request path.

A route may exist in the API but fail to attach or have unresolved backend references.

## 8. NGINX Gateway Fabric architecture

In this lab, NGINX Gateway Fabric watches Gateway API resources and configures NGINX data-plane components.

```text
Client
  |
  v
Host listener :80/:443
  |
  v
NGINX data plane
  ^
  | configuration
NGINX Gateway Fabric controller
  ^
  | watches
GatewayClass / Gateway / HTTPRoute
  |
  v
Kubernetes Services -> Pods
```

The controller and data plane have distinct responsibilities. The controller interprets desired routing; the data plane handles live connections.

## 9. Practical lab: inspect existing routes

```bash
kubectl get gatewayclass
kubectl get gateway -n nginx-gateway -o yaml
kubectl get httproutes -A
kubectl describe httproute <route-name> -n <namespace>
kubectl get svc,endpointslices -A
```

Test from the host:
```bash
curl -i http://api.localhost/
curl -i http://notification.localhost/
curl -i http://sandbox.localhost/api/sandbox/health
```

If host-based resolution or listener access is unclear:
```bash
curl -i --resolve api.localhost:80:127.0.0.1 http://api.localhost/
```

## 10. Debugging checklist

1. Does the GatewayClass exist and show `Accepted=True`?
2. Does the Gateway show `Accepted=True` and `Programmed=True`?
3. Is the listener allowed to accept the route's namespace and kind?
4. Does the HTTPRoute show `Accepted=True` and `ResolvedRefs=True`?
5. Does the backend Service exist in the expected namespace?
6. Does the Service have ready endpoints?
7. Is the data-plane listener reachable?
8. Does the request hostname and path match the route?

## Key takeaways

Gateway API separates infrastructure entry points from application routing. GatewayClass selects an implementation, Gateway defines listeners, and HTTPRoute defines request matching and backend forwarding. Always inspect status conditions and test the real request path.
