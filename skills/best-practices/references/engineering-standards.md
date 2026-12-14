# Engineering Standards Reference

Find the published standards and widely adopted practices that apply to the code in context. Report them by priority.

## Output

- Technology inventory: the languages, frameworks, protocols, and patterns in the code.
- Standards map: the published standards that apply to each detected technology.
- Compliance gap list: what the code already satisfies and what it violates or omits.
- Prioritized checklist: one item per fix, with the standard reference, the reason, and the steps that verify the fix.

## Standard Catalog

### Coding Style and Language Standards

| Standard                        | Trigger                              |
|---                              |---                                   |
| PEP 8 - Style Guide for Python  | Python files present                 |
| PEP 257 - Docstring Conventions | Python functions or classes          |
| PEP 484 - Type Hints            | Python files, especially public APIs |
| Google C++ Style Guide          | C/C++ files present                  |
| MISRA C:2012                    | Embedded or safety-critical C code   |
| CERT C Coding Standard          | C/C++ code with manual memory or I/O |
| ISO/IEC 9899:2018 (C18)         | Any C code                           |
| ISO/IEC 14882:2020 (C++20)      | Any C++ code                         |
| ESLint Airbnb Style Guide       | JavaScript or TypeScript files       |
| Google TypeScript Style Guide   | TypeScript files                     |

### API and Protocol Standards

| Standard                                 | Trigger                                |
|---                                       |---                                     |
| RFC 9110 - HTTP Semantics                | HTTP servers, clients, or middleware   |
| RFC 9112 - HTTP/1.1                      | HTTP/1.1 wire format                   |
| RFC 9113 - HTTP/2                        | HTTP/2 usage                           |
| RFC 7807 - Problem Details for HTTP APIs | REST APIs returning errors             |
| RFC 8259 - JSON                          | Any JSON serialization                 |
| OpenAPI Specification 3.x                | REST API definitions                   |
| RFC 6749 - OAuth 2.0                     | Authorization flows                    |
| RFC 7519 - JWT                           | Token-based auth                       |
| RFC 7517 - JWK                           | Key management in auth                 |
| RFC 3986 - URI                           | URL construction or parsing            |
| RFC 4122 - UUID                          | ID generation                          |
| ISO 8601 - Date and Time                 | Date or time serialization             |
| gRPC / Protocol Buffers                  | gRPC services or `.proto` files        |
| GraphQL Specification                    | GraphQL schemas or resolvers           |
| WebSocket RFC 6455                       | WebSocket connections                  |
| AMQP 1.0 - ISO/IEC 19464                 | Message queue usage                    |
| OpenTelemetry Specification              | Tracing, metrics, logs instrumentation |
| Semantic Versioning 2.0.0                | Package or API versioning              |
| Keep a Changelog                         | Changelog files                        |

### Security Standards

| Standard                       | Trigger                                      |
|--------------------------------|--------------------------------------        |
| OWASP Top 10                   | Any web application code                     |
| OWASP API Security Top 10      | REST, GraphQL, or gRPC APIs                  |
| OWASP ASVS 4.0                 | Applications requiring formal security level |
| OWASP Cheat Sheet Series       | Specific attack surface patterns detected    |
| CERT Secure Coding (Java)      | Java code                                    |
| NIST SP 800-53 Rev 5           | Federal or regulated systems                 |
| NIST SP 800-190                | Container or Docker usage                    |
| CWE Top 25                     | General vulnerability patterns               |
| RFC 8446 - TLS 1.3             | TLS configuration                            |
| RFC 7525 - TLS Recommendations | TLS cipher or certificate configuration      |
| NIST SP 800-63B                | Authentication or password handling          |

### Systems and Architecture Standards

| Standard                               | Trigger                                                    |
|--------------------------------------- |--------------------------------------                      |
| 12-Factor App                          | Any server-side application                                |
| POSIX.1-2017 (IEEE Std 1003.1-2017)    | POSIX system calls or shell scripts                        |
| ISO/IEC 25010 - Software Quality Model | Architecture or quality attribute decisions                |
| IEEE 830 - SRS / Requirements          | Requirements or specification documents in the repository  |
| C4 Model (Simon Brown)                 | Architecture diagrams or docs                              |
| Richardson Maturity Model              | REST API design level assessment                           |
| CAP Theorem                            | Consistency or availability choice in a distributed system |
| The Reactive Manifesto                 | Async or reactive architecture                             |

### Data and Persistence Standards

| Standard                           | Trigger                             |
|---------------------------------   |-------------------------------------|
| SQL:2016 - ISO/IEC 9075            | SQL queries or schema definitions   |
| RFC 5321 - SMTP                    | Email sending logic                 |
| RFC 5322 - Internet Message Format | Email header or body construction   |
| RFC 4180 - CSV                     | CSV file parsing or generation      |
| RFC 8785 - JSON Canonicalization   | Deterministic JSON for signing      |
| OpenID Connect 1.0                 | SSO or identity over OAuth 2.0      |

## Procedure

1. Inventory the code.
   - Read the files in context.
   - Detect the languages, frameworks, libraries, configuration formats, protocols, communication patterns, auth mechanisms, and data formats.
   - List every detected technology as a candidate for step 2.

2. Map each technology to standards.
   - Look up each detected technology in the catalog above.
   - Select the standards whose trigger matches the technology.
   - For each selected standard, record these fields:
     - `standard_id`: the short name and the reference
     - `trigger_match`: the technology or pattern that matched the trigger
     - `scope`: the files or code sections in scope
     - `priority`: `blocking`, `important`, or `informational`

3. Assess compliance with each standard.
   - Check the code against the key requirements of the standard.
   - Classify each requirement as one of these:
     - `compliant`: the code satisfies the requirement
     - `violation`: the code clearly contradicts the requirement
     - `gap`: the code lacks the requirement, or the current context cannot show it
     - `not-applicable`: the requirement does not apply to the scope of the code
   - Record the evidence for the class: a file, a line, or a pattern.

4. Prioritize the findings.
   - `blocking`: a violation that adds a security risk or a risk of data loss, or breaks the protocol with external systems.
   - `important`: a deviation from the standard that reduces interoperability, maintainability, or correctness.
   - `informational`: a gap in style or convention. The risk is low, but track it.

5. Build the checklist.
   - For each `violation` or `gap` with priority `blocking` or `important`, write an item with these parts:
     - A title of one line
     - The name and URL of the standard
     - What the standard requires
     - What the code does instead, with the file and line if known
     - A command, a test, or a manual check that verifies compliance after the fix

6. Report what is already compliant.
   - List the standards that you checked and that the code satisfies. This list gives a baseline of confidence.

## Branching Logic

- If the code uses a technology not in the catalog:
  - Find the primary published specification of the technology.
  - Add it to the ad-hoc section of the report, with a link to the source.
  - Assess it by the same procedure.

- If the code is in a safety-critical domain (embedded, medical, aviation, automotive):
  - Add the standard of the domain: MISRA, DO-178C, IEC 62443, or ISO 26262.
  - Flag the code for human review. Do not claim compliance with these standards until an expert approves it.

- If the context is limited, such as a snippet with no visible imports:
  - Check only the standards that you can evaluate from the visible code.
  - Mark each standard whose trigger you cannot detect as `not-verifiable`, and give the reason.

- If the input names a focus area, such as `security` or `API`:
  - Check the matching sections of the catalog first.
  - If another section has a `blocking` issue, report it briefly.
