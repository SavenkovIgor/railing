# System Design Validation

Evaluate system architecture and design decisions against fundamental engineering principles.
Surface any violations and explain the trade-offs.

## Principles

### Idempotency

An operation that runs several times must produce the same result as one run.

Check for:

- Operations that mutate state without idempotency guards
- Side effects that compound on repeated execution
- Missing deduplication, or no handling of repeated messages under at-least-once delivery

### Contract in code

A practice is good when it removes the need to coordinate. It writes the contract into the code, so every user of the code sees the contract without asking the author or reading a separate document.

Check for:

- A rule that only a wiki page, a chat message, or a comment states, when a type, a name, a signature, or a default could enforce it (important)
- Parts of the system that must agree on an order, a format, or a value before either can change (important)
- A convention that differs from the one the language, the standard library, or the project already uses, so users must learn it (style)

```text
✘ deleteAll()                    callers must remember to ask for confirmation first
✔ deleteAll(confirmationToken)   the signature requires the confirmation
```

### Distributed Systems

Make a distributed system observable with three signals:

- Logs: leveled and timestamped, with the name of the component, in a common format such as JSON
- Metrics: numeric measurements over time, with dimensions for filtering and aggregation
- Traces: end-to-end request flows across services, including timing and metadata

Generate a trace ID at the request edge and propagate it through downstream services.

### Durability class

The design must state, or let the reader infer, whether the system is disposable or durable.
Rate four factors:

- Consequences: the harm if the system fails.
- Replacement cost: the time to rebuild the system from scratch.
- Dependencies: the people and other systems that rely on it.
- Maintenance cost: the effort to keep it running over time.

A system is disposable only when all four factors are low. Otherwise it is durable.
When the factors are unclear, treat the system as durable.

Check for:

- No stated or inferable durability class (important)
- A durable system whose design omits the checks under Operational Requirements (important)
- A disposable system whose design adds rollback, SLOs, or multi-environment release machinery (style)
- A claim that isolation makes the system disposable, such as no customer data or no inbound calls from production, with no mechanism that enforces the isolation (important)

### Operational Requirements

For durable systems, check:

- Release model: How changes reach users, how to roll them back, and whether versions remain compatible during deployment.
- Availability and recovery: Availability targets, critical failure points, and RTO and RPO where they apply.
- Failure behavior: How the system handles unavailable dependencies, timeouts, and overload.
- Observability: Whether the signals reveal issues and help find their cause.
