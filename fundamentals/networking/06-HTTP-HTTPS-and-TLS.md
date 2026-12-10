## Lesson 06: HTTP, HTTPS and TLS

We've learned how applications communicate using TCP and UDP. Now let's examine what they actually communicate.

Every time you open a website, use an API, or send a request through your NGINX Gateway, you're likely interacting with HTTP.

HTTP (Hypertext Transfer Protocol) is an application-layer protocol used for communication between clients and servers.

Think of it as the language spoken by web applications.

### 1. How does HTTP work?

HTTP follows a request-response model.

- A client sends a request.
- A server processes the request.
- The server sends a response.

For example, when you run:

```text
curl http://api.localhost/
```

Your browser or curl acts as the client, and your Core API acts as the server.

### 2. Anatomy of an HTTP request

Let's inspect a real HTTP request.

```js
GET /api/users HTTP/1.1
Host: api.example.com
User-Agent: curl/8.0
Accept: application/json
Authorization: Bearer example-token
```

Let's break it down.

| Part          | Meaning                    |
| ------------- | -------------------------- |
| GET           | HTTP Method                |
| /api/users    | Requested resource path    |
| HTTP/1.1      | HTTP version               |
| Host          | Requested hostname         |
| User-Agent    | Identifies the client      |
| Accept        | Preferred response format  |
| Authorization | Authentication credentials |

The request tells the server what the client wants and provides additional context.

HTTP methods

Methods describe the intended operation.

| Method | Purpose                 | Example              |
| ------ | ----------------------- | -------------------- |
| GET    | Retrieve information    | Fetch users          |
| POST   | Submit/create something | Create a user        |
| PUT    | Replace a resource      | Replace user profile |
| PATCH  | Partially update        | Change username      |
| DELETE | Remove a resource       | Delete user          |

Example using curl:

```text
curl -X GET http://api.localhost/

curl -X POST http://api.localhost/users \
  -H "Content-Type: application/json" \
  -d '{"name":"Mayank"}'
```

The second command sends JSON in the request body.

Note: HTTP methods have defined semantics. For example, GET is intended to be safe, while PUT and DELETE are idempotent.

### 3. Anatomy of an HTTP response

A server might respond:

```text
HTTP/1.1 200 OK
Content-Type: application/json
Content-Length: 42

{"service":"core","message":"API running"}
```

HTTP status codes
These are particularly important when debugging applications.

| Code range | Meaning           | Examples            |
| ---------- | ----------------- | ------------------- |
| 1xx        | Informational     | 100 Continue        |
| 2xx        | Success           | 200 OK, 201 Created |
| 3xx        | Redirection       | 301, 302, 304       |
| 4xx        | Client-side error | 400, 401, 403, 404  |
| 5xx        | Server-side error | 500, 502, 503, 504  |

Some distinctions worth remembering:

- 401: Authentication is required or failed.
- 403: Access is forbidden.
- 404: Requested resource was not found.
- 500: Server encountered an internal error.
- 502: Gateway received an invalid response from an upstream.
- 503: Service is currently unavailable.
- 504: Gateway timed out waiting for an upstream.

If your NGINX Gateway returns 502, you should investigate the backend connection, not immediately assume DNS is broken.

### 4. HTTP headers

Headers carry metadata about requests and responses.

Some important examples:

| Header        | Purpose                                  |
| ------------- | ---------------------------------------- |
| Host          | Requested hostname                       |
| Content-Type  | Format of request/response body          |
| Accept        | Formats the client accepts               |
| Authorization | Authentication information               |
| Cookie        | Sends cookies                            |
| Set-Cookie    | Server instructs client to store cookies |
| Cache-Control | Caching instructions                     |
| Location      | Redirect destination                     |
| Origin        | Origin of a cross-origin request         |

One header is especially important for your NGINX Gateway setup:

```text
Host: api.localhost
```

NGINX Gateway Fabric uses the requested hostname to match your HTTPRoute.

For example:

```yaml
hostnames:
  - api.localhost
```

That is how the Gateway can distinguish api.localhost from notification.localhost, even when both resolve to the same machine.

### 5. What is HTTPS?

HTTP itself does not encrypt communication.

If an attacker can observe unprotected HTTP traffic on the network, they may be able to read or manipulate its contents.

HTTPS is HTTP communication protected using TLS.

HTTPS = HTTP over TLS.

TLS provides three important properties:

1. Confidentiality: Encrypts data so outsiders cannot simply read it.
2. Integrity: Helps detect unauthorized modification of data.
3. Authentication: Helps the client verify the server's identity through certificates.

HTTPS commonly uses port 443, while HTTP commonly uses port 80.

These are conventions, not protocol requirements.

### 6. How does TLS work?

Before exchanging encrypted application data, a client and server perform a TLS handshake.

Let's understand the important steps:

Step 1: ClientHello

The client sends information about supported TLS versions, cryptographic algorithms and key-exchange parameters.

Step 2: ServerHello

The server selects the negotiated parameters and participates in establishing shared encryption keys.

Step 3: Server authentication

The server sends its certificate and proves possession of the corresponding private key.

Step 4: Certificate verification

The client checks whether the certificate is valid, trusted, and appropriate for the hostname.

Step 5: Secure communication

Both sides derive shared traffic keys and exchange encrypted application data.

An important distinction: TLS does not normally encrypt data using the server's certificate public key directly. Modern TLS uses ephemeral key exchange to establish shared secrets, followed by symmetric encryption.

### 7. What is an SSL/TLS certificate?

A TLS certificate is a digitally signed document that associates a public key with a domain or other identity.

For example, a certificate for:

```text
api.example.com
```

can establish that the server presenting it is authorized for that hostname, subject to certificate verification.

Certificates contain information such as:

- Subject / Subject Alternative Names (SANs).
- Public key.
- Issuer.
- Validity period.
- Digital signature.

The browser validates the certificate chain against trusted Certificate Authorities (CAs).

**What is a Certificate Authority?**
A CA is an entity trusted to issue and sign certificates.

Examples include:

- Let's Encrypt
- DigiCert
- GlobalSign

For local development, you can also create your own local certificate authority and trust it on your machine.

We can explore that when configuring HTTPS in NGINX Gateway Fabric.

### 8. What is a reverse proxy, and where does NGINX fit?

This connects everything we've learned.

A reverse proxy sits between clients and backend servers.

Instead of clients communicating directly with application servers, they communicate with the reverse proxy.

A reverse proxy can:

- Route requests to different backend applications.
- Terminate TLS.
- Load balance traffic.
- Apply request limits.
- Manage headers.
- Hide backend infrastructure from external clients.

Your NGINX Gateway Fabric installation is doing precisely this job using Kubernetes Gateway API resources.
