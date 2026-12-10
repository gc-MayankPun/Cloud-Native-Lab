# Docker

Docker is a developer-facing platform for building, distributing, and running container images. In this lab, Docker is primarily an image build and local registry tool. Kubernetes uses containerd as its runtime.

## Core objects

- Image: immutable template.
- Container: runtime instance.
- Volume: persistent or separately managed data.
- Network: connectivity between containers.
- Registry: image distribution service.

## Essential commands

```bash
docker version
docker info
docker images
docker ps
docker ps -a
docker pull nginx:stable
docker run --rm -p 8080:80 nginx:stable
docker logs <container>
docker inspect <container>
docker stop <container>
docker rm <container>
```

## Build an image

```dockerfile
FROM node:20-alpine
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY . .
EXPOSE 3000
CMD ["npm", "start"]
```

Build:
```bash
docker build -t my-api:1.0 .
```

`EXPOSE` documents the container port. It does not publish the port to the host. `-p 8080:3000` publishes host port 8080 to container port 3000.

## Tags and registries

```bash
docker tag my-api:1.0 localhost:5000/my-api:1.0
docker push localhost:5000/my-api:1.0
```

A tag is a human-readable reference and can be moved. A digest identifies image content. For reproducible deployment, pin versions and consider digests.

## Inspect the local registry

```bash
curl http://localhost:5000/v2/
```

A successful registry API response commonly returns `{}`. If the registry is unavailable, inspect the registry container/service and port binding.

## Docker versus Kubernetes runtime

Do not assume `docker ps` shows Kubernetes Pods. When kubelet uses containerd directly, inspect workloads with:
```bash
sudo crictl ps -a
sudo crictl images
```

Docker CLI and containerd are different interfaces and may manage different container workloads.
