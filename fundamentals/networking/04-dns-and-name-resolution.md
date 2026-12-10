## Lesson 04: DNS and name resolution

Let's see a domain name becomes and IP address.

When you enter:

```text
https://github.com
```

Your computer cannot directly send an HTTP request to the name github.com. Network communication needs an IP address

DNS handles the translation.

**DNS (Domain Name System)** is a distributed naming system that allows computers to discover the IP addresses associated with domain names.

### 1. What happens when you open a website?

Here's the simplified journey:

```text
Browser -> DNS resolution -> IP address obtained -> TCP / TLS / HTTP
```

DNS resolution normally happens before the browser can connect to the destination, although caches can eliminate a new DNS lookup.

### 2. Who actually resolves DNS?

DNS resolution can involve serveral layers:

1. **Application cache:** The browser may already know the answer
2. **Operating system resolver:** Linux checks its configured name-resolution mechanisms
3. **DNS resolver:** A recursive resolver, often provided by your router, ISP or a public DNS provider
4. **DNS hierarchy:** If necessary, the resolver consults root, TLD and authoritative DNS servers

For example, a recursive resolver might follow this chain:

```text
             Root DNS
                 |
                 v
              .com DNS
                 |
                 v
        github.com DNS server
                 |
                 v
          IP address returned
```

You generally don't interact with all these servers yourself. Your configured recursive resolver does that work.

### 3. Linux name resolution: /etc/resolv.conf

Linux needs to know which DNS resolver to contact.

Inspect the configuration:

```text
cat /etc/resolv.conf
```

You might see:

```text
nameserver 192.168.1.1
```

This tells the system to send DNS queries to that resolver.

Other configurations may use addresses such as:

```text
nameserver 1.1.1.1
nameserver 8.8.8.8
```

These are public DNS resolver addresses.

One important detail: /etc/resolv.conf may be generated or managed by NetworkManager, systemd-resolved, or another networking service. Don't edit it blindly.

### 4. DNS inside Kubernetes

Now we reach the interesting part.

Your Arch machine and your Kubernetes Pods have different networking environments.

Kubernetes uses CodeDNS to provide DNS-based service discovery the cluster.

Suppose you have this Service:

```yaml
apiVersion: v1
kind: Service
metadata:
  name: core-service
  namespace: default
spec:
  selector:
    app: core
  ports:
    - port: 80
      targetPort: 3000
```

A Pod in the cluster can access it using:

```text
core-service
```

Or its fully qualified service name:

```text
core-service.default.svc.cluster.local
```

So... Let's break it down

| Component     | Meaning                    |
| ------------- | -------------------------- |
| core-service  | Service name               |
| default       | Namespace                  |
| svc           | Kubernetes Service domain  |
| cluster.local | Default cluster DNS domain |

The general format is:

```text
<service>.<namespace>.svc.cluster.local
```

This is how applications inside Kubernetes discover each other without hardcoding Pod IP addresses.
