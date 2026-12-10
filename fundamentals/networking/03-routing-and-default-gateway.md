## Lesson 03: Routing, Default Gateways & ARP

### 1. What is routing?

Imagine your computer wants to communicate with another machine.

It needs to answer one question:

Where should I send this packet next?

That's routing.

Routing is the process fo deciding the path network packets should take to reach their destination.

Your Linux system maintains a routing table containing instructions for where packets should go.

### 3. What is a default gateway?

A default gateway is the router your machine uses when it needs to communicate outside its directly connected networks.

For eg,

![default gateway image](assets/default-gateway.png)

Your router forwards traffic toward other networks.

**Important:** Your default gateway isn't necessarily the final destination. It's simply the next hop.

### 4. How does Linux decide which route to use?

Linux uses **Longest Prefix Match**

In simple terms:

When multiple routing entries match a destination, Linux chooses the most specific matching route.

For eg,

```text
10.0.0.0/8       via gateway-A
10.10.0.0/16    via gateway-B
10.10.5.0/24    via gateway-C
```

For destination 10.10.5.20, the /24 route wins because it is the most specific match.

This is important in Kubernetes because your machine can have multiple overlapping networks:

- Physical network
- Pod network
- Service network
- Docker bridge network
- VPN network

Linux must determine where each packet gets.

### 5. What is ARP?

Now we have another problem.

Suppose your machine wants to send a packet to 192.168.1.50 which belongs to its local network.

It knows the destination IP.

But Ethernet communication requires a destination MAC address.

How does it discover that?

**ARP:** Address Resolution Protocol

ARP maps an IPv4 address to a MAC address on a local network.

The simplified process:

- Your computer checks its ARP/neighbour table
- If the MAC address isn't known, it broadcasts an ARP request
- The device owning that IP responds with its MAC address
- Your computer caches the mapping and sends the Ethernet frame

Linux exposes this information through its neighbour table.
