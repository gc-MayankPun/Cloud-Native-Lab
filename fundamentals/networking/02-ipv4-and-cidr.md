## Lesson 02: IPv4, subnet masks and CIDR

```text
10.244.0.142
10.244.0.0/24
10.96.15.90
```

These aren't random numbers. They describe networks, individual addresses and the boundaries between them.

### 1. What exactly is an IPv4 address?

An IPv4 address is a 32-bit number.

It is normally represented as four decimal numbers separated by dots.

For example:

```text
192.168.1.10
```

Each section is called an octet because it contains 8 bits.

```text
8 + 8 + 8 + 8 = 32 bits
Each octet can represent a number from 0 to 255.
```

Why 0 to 255?

Because 8 bits can represent: **2^8 = 256**

Possible values range from 0 through 255.

For example, the decimal number 192 in binary is: **11000000**

And 168 is: **10101000**

So: **192.168.1.10**

In binary: **11000000.10101000.00000001.00001010**

You don't need to memorize binary conversions yet 😅. Just understand that IPv4 is fundamentally a 32-bit number.

### 2. Why do we need subnet masks?

Imagine two computers:

![Two devices on a network](assets/two-devices.png)

How does Computer A know whether Computer B is on the same local network?

It needs to know which part of an IP address represents the network and which part identifies the device within that network.

That's what a subnet mask helps define.

Consider:

```text
IP address:  192.168.1.10
Subnet mask: 255.255.255.0
```

The subnet mask tells us:

- First 24 bits: network portion.
- Last 8 bits: host portion.
  The network is:

```text
192.168.1.0/24
```

And the individual address is:
1

```text
192.168.1.10
```

### 3. Meet CIDR notation

You might have noticed /24 after an IP address.

This is called CIDR notation (Classless Inter-Domain Routing).

For example:

```text
192.168.1.10/24
```

The /24 means that the first 24 bits belong to the network portion.

The remaining bits belong to the host portion.

Here are some common CIDR prefixes:
| CIDR | Subnet mask | Host bits |
| --- | --- | --- |
| /8 | 255.0.0.0 | 24
| /16 | 255.255.0.0 | 16
| /24 | 255.255.255.0 | 8
| /25 | 255.255.255.128 | 7
| /26 | 255.255.255.192 | 6
| /32 | 255.255.255.255 | 0

The smaller the prefix number, the larger the network.

### 4. How many devices can fit in a subnet?

This is where binary becomes useful.

For a /24 network:

- Total bits: 32
- Network bits: 24
- Host bits: 8

There are 256 possible address combinations.

However, in a conventional IPv4 subnet, two addresses are reserved:

- Network address: 192.168.1.0
- Broadcast address: 192.168.1.255

### 5. What happens when two devices communicate?

Suppose:

```text
Computer A: 192.168.1.10/24
Computer B: 192.168.1.20/24
```

Both belong to:

```text
192.168.1.0/24
```

Computer A determines that Computer B belongs to its own subnet.

It can communicate directly over the local network, using ARP to discover Computer B's MAC address on IPv4 Ethernet networks.

Now consider:

```text
Computer A: 192.168.1.10/24
Computer C: 192.168.2.20/24
```

These addresses belong to different subnets.

Computer A sends traffic towards its configured default gateway, which can route the packet to Computer C's network.

This brings us to an important distinction:

- Subnet: Determines which addresses belong to a network.
- Router: Forwards packets between networks.
- Default gateway: The router your machine uses when it has no more specific route.
