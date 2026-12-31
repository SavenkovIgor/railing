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
