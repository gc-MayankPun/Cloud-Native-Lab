# HTTP Fundamentals

HTTP is the application-layer protocol used by clients and servers to exchange resources. It defines message structure and semantics, not how the network physically transports bytes.

## Request and response

A client sends a request containing a method, target, headers, and optionally a body. A server returns a status line, headers, and optionally a body.

```text
Client                         Server
  |                               |
  |---- HTTP request ------------>|
  |                               |
  |<--- HTTP response ------------|
  |                               |
```

Example:
```http
GET /health HTTP/1.1
Host: api.localhost
Accept: application/json
```

Example response:
```http
HTTP/1.1 200 OK
Content-Type: application/json

{"status":"healthy"}
```

## Methods

- `GET`: retrieve a representation.
- `POST`: submit data or request creation/action.
- `PUT`: replace a resource representation.
- `PATCH`: partially update a resource.
- `DELETE`: remove a resource.
- `HEAD`: retrieve headers without the response body.
- `OPTIONS`: discover communication options.

A method's meaning matters more than the URL naming convention. `GET` should be safe: it should not intentionally change server state.

## Status-code families

| Range | Meaning | Examples |
|---|---|---|
| 1xx | Informational | 100 Continue |
| 2xx | Successful | 200 OK, 201 Created, 204 No Content |
| 3xx | Redirection/cache validation | 301, 302, 304 |
| 4xx | Client-side request problem | 400, 401, 403, 404, 429 |
| 5xx | Server-side failure | 500, 502, 503, 504 |

Do not treat every 4xx or 5xx as interchangeable. A `401` means authentication is missing or invalid; `403` means the server understood the request but refuses it. `502` usually means a gateway received an invalid response from an upstream.

## Headers

Headers carry metadata. Common examples:

- `Host`: requested authority, important for virtual hosting.
- `Content-Type`: media type of the message body.
- `Accept`: media types the client can handle.
- `Authorization`: credentials or token.
- `Cache-Control`: caching policy.
- `Cookie` and `Set-Cookie`: browser cookie exchange.
- `Forwarded` / `X-Forwarded-*`: proxy-related client and protocol metadata.

## HTTP versions

- HTTP/1.1 commonly uses persistent TCP connections and textual message framing.
- HTTP/2 uses binary framing and multiplexes streams over one connection.
- HTTP/3 uses QUIC over UDP and incorporates transport security.

The application semantics remain broadly familiar across versions, while connection and stream handling differ.

## Practical lab

Start a tiny server:
```bash
python -m http.server 8000
```

In another terminal:
```bash
curl -i http://127.0.0.1:8000/
curl -I http://127.0.0.1:8000/
curl -v http://127.0.0.1:8000/
```

Observe:
- `-i` prints response headers with the body.
- `-I` sends a HEAD request.
- `-v` shows connection and request/response details.

Stop the server with `Ctrl+C`.

## Reverse-proxy connection

When a browser requests `http://api.localhost`, the request may reach a gateway first. The gateway selects a route and forwards the request to an application service. The browser does not need to know the Pod IP.

```text
Browser -> Gateway -> Service -> Application Pod
```

The gateway is an intermediary, not the application itself.

## Key takeaways

- HTTP defines request/response semantics.
- DNS resolves names; routing moves packets; TCP/QUIC provide transport; HTTP defines application messages.
- Status codes and headers are operationally important when debugging APIs.
- `curl -i`, `curl -I`, and `curl -v` are useful first-line tools.
