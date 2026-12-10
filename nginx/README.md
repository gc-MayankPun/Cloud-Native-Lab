# NGINX and Reverse Proxy Architecture

This module moves from HTTP fundamentals to the infrastructure that receives and routes HTTP traffic.

## 1. What is NGINX?

NGINX is software commonly used as a web server, reverse proxy, load balancer, and HTTP cache.

A web server can serve static files directly. A reverse proxy accepts a client's request and forwards it to another server.

```text
Static website:
Browser -> NGINX -> HTML/CSS/JS files

Reverse proxy:
Browser -> NGINX -> Application server
```

NGINX is often placed at the edge of an application because it provides one controlled entry point for routing, TLS termination, buffering, and traffic distribution.

## 2. Forward proxy versus reverse proxy

A forward proxy represents clients when they access external services.

```text
Client -> Forward proxy -> Internet service
```

A reverse proxy represents servers to clients.

```text
Client -> Reverse proxy -> Internal application
```

A forward proxy is commonly used for outbound access policy and privacy. A reverse proxy is commonly used for inbound routing, TLS termination, and load balancing.

## 3. NGINX architecture

NGINX commonly uses a master process and worker processes.

- The master process reads configuration, manages workers, and handles lifecycle operations.
- Worker processes handle client connections and requests.
- The event-driven, non-blocking architecture allows workers to manage many concurrent connections without requiring one thread per connection.

Inspect a running NGINX process:
```bash
ps -ef | grep '[n]ginx'
```

Validate configuration:
```bash
nginx -t
```

Show compiled options:
```bash
nginx -V
```

## 4. Configuration structure

A simplified configuration:
```nginx
worker_processes auto;

events {
    worker_connections 1024;
}

http {
    server {
        listen 8080;
        server_name example.local;

        location / {
            root /usr/share/nginx/html;
            index index.html;
        }
    }
}
```

The `http` context contains HTTP-level configuration. A `server` block defines a virtual server. A `location` block selects how a URI path is handled.

## 5. Server blocks and virtual hosting

Multiple server blocks can share an IP address and port. NGINX uses the request's Host header and listener details to select the matching server.

```nginx
server {
    listen 8080;
    server_name site-a.local;
    root /srv/site-a;
}

server {
    listen 8080;
    server_name site-b.local;
    root /srv/site-b;
}
```

Test host-based selection:
```bash
curl -H 'Host: site-a.local' http://127.0.0.1:8080/
curl -H 'Host: site-b.local' http://127.0.0.1:8080/
```

## 6. Location matching

NGINX location selection supports exact matches, prefix matches, and regular expressions. Common forms:

```nginx
location = /health { ... }   # exact match
location /api/ { ... }       # prefix
location ~ \.php$ { ... }    # case-sensitive regex
location ~* \.(jpg|png)$ { ... } # case-insensitive regex
```

Do not assume the first textual location always wins. NGINX applies defined matching precedence rules. For complex routing, verify with a minimal test configuration.

## 7. Upstream groups and load balancing

An upstream group names one or more backend servers:

```nginx
http {
    upstream app_backend {
        server 127.0.0.1:3001;
        server 127.0.0.1:3002;
    }

    server {
        listen 8080;
        location / {
            proxy_pass http://app_backend;
        }
    }
}
```

NGINX can distribute requests across upstream servers. The default balancing behavior is round-robin. Other methods include least-connections and IP-hash, subject to edition and configuration details.

## 8. Proxy headers

A reverse proxy should forward useful request metadata:

```nginx
location / {
    proxy_pass http://app_backend;
    proxy_set_header Host $host;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto $scheme;
}
```

Applications must only trust forwarded headers from known proxies. Otherwise, clients may spoof them.

## 9. TLS termination

TLS can terminate at the reverse proxy. The proxy handles the encrypted client connection and forwards traffic to an internal backend. The backend hop may also use TLS when the network trust boundary requires it.

```text
Browser -- HTTPS --> Proxy -- HTTP or HTTPS --> Backend
```

TLS termination does not automatically mean the entire path is encrypted.

## 10. NGINX in Kubernetes

In Kubernetes, a controller can translate declarative routing resources into data-plane configuration. The controller watches Kubernetes resources and configures the proxy that handles traffic.

This repository's environment uses NGINX Gateway Fabric with Gateway API resources. It is not the same thing as manually maintaining a standalone NGINX configuration file.

```text
Browser
  |
  v
Host port 80/443
  |
  v
NGINX Gateway Fabric data plane
  |
  v
Gateway API Gateway + HTTPRoute
  |
  v
Kubernetes Service
  |
  v
Application Pod
```

Useful commands:
```bash
kubectl get pods -n nginx-gateway -o wide
kubectl get gatewayclass
kubectl get gateway -A
kubectl get httproutes -A
kubectl describe gateway main-gateway -n nginx-gateway
```

## Lab: standalone reverse proxy

Run two small HTTP servers:
```bash
mkdir -p /tmp/nginx-lab/a /tmp/nginx-lab/b
echo 'response from backend A' > /tmp/nginx-lab/a/index.html
echo 'response from backend B' > /tmp/nginx-lab/b/index.html
(cd /tmp/nginx-lab/a && python -m http.server 3001)
```

In another terminal:
```bash
(cd /tmp/nginx-lab/b && python -m http.server 3002)
```

Configure NGINX with an upstream pointing to `127.0.0.1:3001` and `127.0.0.1:3002`, then send repeated requests. Confirm that the response comes from the upstream group.

## Key takeaways

- A reverse proxy is an entry point between clients and backend services.
- NGINX uses a master/worker model and event-driven I/O.
- `server` blocks select virtual hosts; `location` blocks select URI handling.
- Upstream groups enable backend distribution.
- In Kubernetes, controllers translate declarative API resources into data-plane behavior.
