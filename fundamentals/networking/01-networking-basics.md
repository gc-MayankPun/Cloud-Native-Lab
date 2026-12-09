## Lesson 1. What actually happens when two computers communicate?

Imagine you have:

- Your computer
- Another computer on your Wi-Fi network
- A web server running on that other computer

You open browser and visit its website.

How does your computer know where to send the request? How does the other computer know where to send the response?

that's the problem networking solves.

### 1. The four building blocks of networking

### A. IP addresses

An IP address identifies a network interface.

for eg:

```text
 192.168.1.10
```

This is an IPv4 address.

Your machine can have multiple IP addresses because it can have multiple network interfaces.

For eg, your machine has interfaces such as:

| Interface | Purpose                         |
| --------- | ------------------------------- |
| lo        | Local loopback communication    |
| wlan0     | Wi-Fi connection                |
| cni0      | kubernetes container networking |
| flannel.1 | Flannel overlay networking      |
| docker0   | Docker bridge networking        |

**Important:** An IP address identifies a network endpoint, not an application.

### B. Ports

Imagine your machine has an IP address:

```text
192.168.1.10
```

And three applications are running:

```text
Web server       :80
SSH server       :22
Development API  :3000
```

All three can use the same IP address.

How does the operating system know which application should receive incoming traffic?

Through ports.

An endpoint is commonly represented as:

```text
IP_ADDRESS:PORT
```

examples:

```text
192.168.1.10:80
192.168.1.10:22
192.168.1.10:3000
```

This is why your Kubernetes applications can all use port 3000 internally without needing separate machine IP addresses.

### C. Protocols

A protocol defines how communication happens.

Some important ones:

| Protocol | Purpose                              |
| -------- | ------------------------------------ |
| IP       | Addressing and routing packets       |
| TCP      | Reliable, ordered data delivery      |
| UDP      | Datagram-based communication         |
| HTTP     | Web request and response             |
| HTTPS    | HTTP secured with TLS                |
| DNS      | Resolves domain names into addresses |

For now, remember:

- IP gets packets toward their destination.
- TCP provides a reliable connection.
- HTTP defines how web applications communicate.

### D. Network interfaces

An interface is a connection point between your machine and a network.

It can be:

- Physical: Wi-Fi or Ethernet.
- Virtual: Loopback, bridges, tunnels and container interfaces.

Linux represents these interfaces as network devices.

### 2. Follow a real HTTP request

Suppose your browser visits:

```text
http://192.168.1.20:3000/
```

A simplified communication flow looks like this:

![communication flow image](assets/communication-flow.png)

Notice that there are two different jobs:

1. Getting data to the correct computer.
2. Getting data to the correct application on that computer.

That's the fundamental distinction between addressing and ports.

Some terminology you'll encounter:

- UP: The interface is administratively enabled.
- LOWER_UP: The underlying link is operational.
- inet: IPv4 address.
- inet6: IPv6 address.
- default: Default route used when no more specific route matches.
