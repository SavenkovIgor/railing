# Security and safety

Read the changed code with its callers, tests, and types.

- Security, for the code the change touches
  - Untrusted input that reaches a sink without validation or escaping: SQL, shell, file paths,
    templates, format strings, deserialization, outbound URLs
  - A permission check on each new entry point
  - Secrets in code, configs, and logs
  - Randomness for tokens and keys from a cryptographic source, and crypto from a standard
    library
  - Memory safety in C and C++
    - An index, a length, or pointer arithmetic outside its buffer
    - An integer overflow or a signed and unsigned mix in a size
    - A pointer, a reference, a `string_view`, a `span`, or an iterator that outlives its owner
      or a change of its container
    - A read of uninitialized memory
    - A data race on shared state
- Safety: public behavior changes and data loss
