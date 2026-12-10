# Container Fundamentals

A container is an isolated process environment. It is not a lightweight virtual machine in the same sense as a VM: containers share the host kernel while receiving isolated views and resource limits.

## The building blocks

Linux container isolation commonly combines:

- **Namespaces:** isolate views of resources such as processes, networking, mounts, users, IPC, and hostnames.
- **Control groups (cgroups):** account for and limit resource usage such as CPU and memory.
- **Filesystem layers:** provide an image-based root filesystem, often using copy-on-write storage.
- **Capabilities and security controls:** reduce the privileges available to a process.

A container is still a process running on the host kernel.

## Image versus container

An image is an immutable, versioned template containing filesystem content and metadata. A container is a created/running instance based on an image, with a writable layer and runtime configuration.

```text
Image
  |
  +-- create container A -> running process A
  |
  +-- create container B -> running process B
```

Multiple containers can use the same image while remaining separate instances.

## OCI ecosystem

The Open Container Initiative defines standards around container image formats and runtimes. A simplified flow:

```text
Docker CLI / build tool
        |
        v
Container image
        |
        v
Container runtime interface
        |
        v
containerd
        |
        v
OCI runtime (for example, runc)
        |
        v
Linux kernel
```

The exact components depend on the tooling. Docker Engine and Kubernetes are not themselves the low-level Linux kernel isolation mechanisms.

## Docker and containerd

Docker Engine offers a developer-facing platform and API for building and running containers. `containerd` is a container runtime daemon that manages image transfer, storage, and container lifecycle. Kubernetes can use containerd through the Container Runtime Interface (CRI).

In this lab environment, Docker may be used to build images while kubelet talks to containerd for Kubernetes workloads. These are separate roles.

## Inspect containers

```bash
docker version
docker info
docker images
docker ps -a
docker inspect <container>
```

If using containerd directly:
```bash
sudo ctr version
sudo crictl info
sudo crictl ps -a
sudo crictl images
```

`ctr` is a low-level containerd client. `crictl` is designed for inspecting CRI-compatible runtimes and is usually more relevant when debugging Kubernetes nodes.

## Minimal Docker lab

```bash
docker run --rm hello-world
docker run --rm -it alpine:latest sh
```

Inside Alpine:
```sh
cat /etc/os-release
hostname
ps
exit
```

The container's hostname and process view are isolated, but the Linux kernel is shared with the host.

## Build a tiny image

Create `app.sh`:
```sh
#!/bin/sh
echo "Hello from a container"
```

Create `Dockerfile`:
```dockerfile
FROM alpine:latest
COPY app.sh /app.sh
RUN chmod +x /app.sh
CMD ["/app.sh"]
```

Build and run:
```bash
docker build -t container-lab:1.0 .
docker run --rm container-lab:1.0
```

## Important distinction

- **Image:** packaged filesystem and metadata.
- **Container:** runtime instance.
- **Runtime:** component that creates and manages container processes.
- **Orchestrator:** schedules and manages workloads across a cluster.
- **Registry:** stores and distributes images.

## Key takeaways

Containers use kernel features for isolation. Images package application files and metadata. Runtime tools create processes from images. Kubernetes orchestrates those workloads but does not replace the Linux kernel.
