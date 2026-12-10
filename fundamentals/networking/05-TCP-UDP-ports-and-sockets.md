## Lesson 05: TCP, UDP, ports and sockets

So far, we've learned how computers identify destinations and find their way across networks.

Now let's answer a different question:

Once your computer knows where to send data, how does an application actually communicate with another application?

That's where transport protocols, ports, and sockets enter the picture.

### 1. What is a port?

An IP address identifies a network interface. But a computer can run multiple network applications simultaneously.

For example, your machine might run:

- A web server on port 80.
- An HTTPS server on port 443.
- An SSH server on port 22.
- A development server on port 5173.
- A Kubernetes API server on port 6443.

The port helps the operating system deliver incoming traffic to the appropriate application.

Ports range from 0 to 65535.

They are divided into three conventional ranges:

| Range       | Category              |
| ----------- | --------------------- |
| 0–1023      | Well-known ports      |
| 1024–49151  | Registered ports      |
| 49152–65535 | Dynamic/private ports |

These ranges are conventions, not absolute restrictions on what applications can use.

### 2. What is TCP?

TCP (Transmission Control Protocol) is a connection-oriented transport protocol.

It provides:

- Reliable data delivery.
- Ordered data delivery.
- Retransmission when data is lost.
- Flow control.
- Congestion control.

Imagine downloading a file.

You don't want random chunks arriving in the wrong order or disappearing silently. TCP handles the delivery mechanics so applications can communicate through a reliable byte stream.

Here's what happens:

1. SYN: Client asks the server to establish a connection.
2. SYN-ACK: Server acknowledges and agrees to establish the connection.
3. ACK: Client acknowledges the server's response.

The TCP connection is now established, and data can flow.

### 3. What is UDP?

UDP (User Datagram Protocol) is a connectionless transport protocol.

Unlike TCP, UDP does not establish a connection through a handshake.

It sends independent datagrams.

UDP does not guarantee:

- Delivery.
- Ordering.
- Retransmission.
- Duplicate prevention.

Why would anyone use it?

Because sometimes low latency and low overhead matter more than guaranteed delivery.

Examples:
| Application | Common transport |
| --- | --- |
| Web browsing (HTTP/1.1, HTTP/2) | TCP |
| HTTP/3 | QUIC over UDP |
| DNS | Usually UDP, sometimes TCP |
| Live video and voice | Often UDP |
| Online multiplayer games | Often UDP |
| SSH | TCP |

UDP is not inherently faster in every situation. Its advantage is that it avoids some of TCP's reliability mechanisms.

TCP vs UDP
| Feature | TCP | UDP |
| ------- | --- | --- |
| Connection | Connection-oriented | Connectionless |
| Reliability | Yes | Not guaranteed |
| Ordering | Yes | Not guaranteed |
| Handshake | Yes | No |
| Data model | Byte stream | Datagrams |
| Typical use | Web, SSH, file transfer | Real-time traffic, DNS |

### 4. What is a socket?

Now we're getting closer to how Linux actually handles network communication.

A socket is a communication endpoint exposed by the operating system.

An application uses sockets to send and receive data.

For a network connection, a socket is associated with information such as:

- IP address.
- Port number.
- Transport protocol.

Consider this example:

```text
Client:
192.168.1.25:53000

Server:
142.250.183.14:443

Protocol:
TCP
```

The client connects from a temporary source port to the server's HTTPS port.

A TCP connection is identified by the combination of:

```text
Source IP
Source Port
Destination IP
Destination Port
Protocol
```

This is commonly called the five-tuple.

It allows a machine to maintain many simultaneous connections, even to the same server.

### 5. What happens when you run a web server?

Let's use a Vite application as an example.

```text
npm run dev
```

Suppose Vite reports:

```text
Local: http://localhost:5173/
```

Behind the scenes:

1. Vite creates a socket.
2. It binds that socket to an IP address and port.
3. It listens for incoming connections.
4. A browser connects to that listening socket.
5. The operating system delivers incoming data to the application.

The important networking operations are:

| Operation       | Purpose                               |
| --------------- | ------------------------------------- |
| socket()        | Create a socket                       |
| bind()          | Associate it with an address and port |
| listen()        | Wait for incoming TCP connections     |
| accept()        | Accept an incoming connection         |
| connect()       | Initiate a connection                 |
| send() / recv() | Exchange data                         |

These are socket system calls used by applications.
