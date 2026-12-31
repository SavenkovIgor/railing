---
name: network-graph
description: >-
    You should use this skill when:
    asked for a network graph, an asset graph, or a map of domains, subdomains, ports, and API
    endpoints,
    asked to turn URLs, hosts, or addresses into a graph
argument-hint: Optional data to draw
---

# Network graph

Draw a set of network addresses as a graph from left to right: domain, subdomain, port, API
endpoint. An engineer uses the graph to see what exists and through which host to reach it.

## Inputs

- Any data that names addresses: URLs, hosts, configs, logs, code, or notes. The rules are the same
  for every source
- Never send a request to a host, resolve a name, or scan a port to get more data

## Procedure

1. Split each address into domain, host, port, and endpoint. Take the port that a client
   connects to, not the port of a service behind a proxy
2. Convert host names to lowercase and merge equal nodes:
   - A domain is the registered domain: `example.co.uk`, not `co.uk`
   - A host is one node with its full name, at any depth: `a.b.example.com`
   - A port is the same node only on the same host
   - An endpoint is the same node only on the same port. Replace a variable segment with a name:
     `/users/42` and `/users/57` become `/users/{id}`
3. Handle IP addresses and URLs such as `chrome://` as [Unusual addresses](#unusual-addresses)
   defines
4. Record the source of each edge. If no source proves an edge, mark it as unresolved. Do not guess
   it from a name or from a usual port number
5. Write the answer as [Output Format](#output-format) defines

## Unusual addresses

- IP address, `localhost`, or a name without a domain: one host node under the root `no domain`.
  Do not split an IP address into levels. Keep the brackets of IPv6: `[2001:db8::1]`
- IP address of a named host: if the data states it, add it to the host label,
  `api.example.com (203.0.113.7)`
- Other scheme with a network host, such as `wss`, `ssh`, or `postgres`: draw it as usual
- URL without a network host, such as `chrome://settings`, `about:blank`, `file:///tmp/a`,
  `mailto:`, `data:`, or `blob:`: do not draw it. In `chrome://settings`, `settings` is a page of
  the browser, not a host. List the URL under `Not on the graph`, so that it does not disappear
  silently. For `data:`, write only the media type

## Other parts of a URL

The four columns stay. The other parts go into labels, because a column for each part makes the
graph unreadable:

- Scheme: in the port label, `:443 https`. If the URL has no port, use the default port of the
  scheme. If you do not know the default port, write `:?` and the scheme
- Login: on the edge from the host to the port, `admin@`. Show a password only as `***`:
  `admin:***@`. A login can itself be a token, then write `***@`
- Query: only the parameter names, after the path: `/search?q,page`. Values can hold secrets and
  split one endpoint into many. Merge the names of all URLs with the same path
- Fragment, the part after `#`: omit it, because a client does not send it to the server

Mask a secret in a path segment too, such as the token of a webhook: `/hooks/***`. The table
and the quotes from sources follow the same rules.

## Output Format

Answer in chat. Write a file only when the user asks for one. The answer has these parts:

1. The graph in a `mermaid` fence
2. A table of host, port, endpoint, and source. If the source is a file, link to the line
3. `Unresolved`: each edge without proof and what would prove it. Omit the part if there are none
4. `Not on the graph`: the URLs without a network host, grouped by scheme. Omit the part if there
   are none

Example of a graph:

```mermaid
flowchart LR
    subgraph D["DOMAIN"]
        d1(["example.com"])
    end
    subgraph S["SUBDOMAINS"]
        h1["api.example.com"]
        h2["admin.example.com"]
    end
    subgraph P["PORTS"]
        h1p443([":443 https"])
        h1p8080([":8080 http"])
        h2p8080([":8080 http"])
    end
    subgraph E["API ENDPOINTS"]
        e1["/v1/users?page,limit"]
        e2["/v1/export"]
    end
    d1 --> h1 & h2
    h1 --> h1p443 & h1p8080
    h2 -->|"admin:***@"| h2p8080
    h1p443 --> e1
    h1p8080 -.->|"?"| e2
    h2p8080 -.->|"?"| e2
    classDef accent stroke:#14b8a6,stroke-width:2px
    class d1,h1p443,h1p8080,h2p8080 accent
```

Rules of the graph:

- Draw one port node per host, even if two hosts use the same port number. One shared `:8080`
  node hides which host serves an endpoint
- Draw a proven edge as `-->`. If the port of an endpoint is unknown, draw one node for the
  endpoint and an edge `-.->|"?"|` to it from each candidate port
- If the domain itself has ports, repeat it in the `SUBDOMAINS` column, so that each port follows
  a host
- Put every label in double quotes. Without them, a path such as `/users/{id}` breaks the graph
- Set no fill and no text color, because the editor theme can be light or dark
- Above 30 nodes, draw one graph per subdomain. If one is still too large, merge endpoints by
  prefix, such as `/v1/users/* (6)`, and keep the full list in the table
