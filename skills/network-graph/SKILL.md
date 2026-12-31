---
name: network-graph
description: >-
    You should use this skill when:
    asked for a network graph, an asset graph, or a map of domains, subdomains, ports, and API
    endpoints,
    asked which hosts, ports, or API endpoints a project exposes
argument-hint: Optional files, host list, or domain
---

# Network graph

Draw the network surface of a project as a graph from left to right: domain, subdomain, port, API
endpoint. An engineer uses the graph to see what is reachable and through which host.

## Inputs

- Data from the request, such as a list of hosts or the output of a scanner. If the user gives
  data, draw only that data
- Otherwise, the files of the repository
- Never send a request to a host, resolve a name, or scan a port. The graph shows what the sources
  state, not what is live

## Procedure

1. Find the sources: DNS zones, reverse proxy and ingress configs, compose files, infrastructure
   code, OpenAPI specs, route definitions in the code
2. Collect the hosts and group them by registered domain. Put a host without a domain, such as a
   compose service, under a root named `internal`
3. For each host, collect the ports that its clients connect to. Behind a reverse proxy, this is
   the port of the proxy, not the port of the upstream service
4. For each pair of host and port, collect the endpoints. Follow the proxy rules from the public
   path to the service, and apply each prefix that a rule adds or removes
5. Record the file and line that prove each edge. If no source proves an edge, mark it as
   unresolved. Do not guess it from a name or from a usual port number
6. Write the answer as [Output Format](#output-format) defines

Never copy a password, a token, or a key from a config into the answer.

## Output Format

Answer in chat. Write a file only when the user asks for one. The answer has these parts:

1. The graph in a `mermaid` fence
2. A table of host, port, endpoint, and source, with a link to the file and line
3. `Unresolved`: each edge without proof and what would prove it. Omit the part if there are none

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
        h1p443([":443"])
        h1p8080([":8080"])
        h2p8080([":8080"])
    end
    subgraph E["API ENDPOINTS"]
        e1["/v1/users"]
        e2["/v1/export"]
    end
    d1 --> h1 & h2
    h1 --> h1p443 & h1p8080
    h2 --> h2p8080
    h1p443 --> e1
    h1p8080 -.->|"?"| e2
    h2p8080 -.->|"?"| e2
    classDef accent stroke:#14b8a6,stroke-width:2px
    class d1,h1p443,h1p8080,h2p8080 accent
```

Rules of the graph:

- Draw one port node per host, even if two hosts use the same port number. One shared `:8080`
  node hides which host serves an endpoint
- Draw a proven edge as `-->`. Draw an unresolved edge as `-.->|"?"|` from each candidate port
- If the domain itself has ports, repeat it in the `SUBDOMAINS` column, so that each port follows
  a host
- Put every label in double quotes. Without them, a path such as `/users/{id}` breaks the graph
- Set no fill and no text color, because the editor theme can be light or dark
- Above 30 nodes, draw one graph per subdomain. If one is still too large, merge endpoints by
  prefix, such as `/v1/users/* (6)`, and keep the full list in the table
