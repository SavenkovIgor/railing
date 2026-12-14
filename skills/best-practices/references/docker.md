# Docker best practices

The rules aim at speed, security, and reliability.
Minimal images, caching, and BuildKit features make builds fast.
Least privilege, secret handling, and a small attack surface make images secure.
Deterministic builds, health checks, and correct signal handling make containers reliable.

## Rule 1: Use the smallest viable base image

Problem: A large base image has more CVEs and takes longer to pull.
Solution: Choose the base image by the runtime needs: `alpine` for static binaries, `slim` for glibc apps, and `distroless` or `scratch` for a production-only runtime.
Avoid: `FROM ubuntu:latest # 200+ MB`
Example: `FROM python:3.11.4-slim`

## Rule 2: Never use `latest` tags

Problem: `latest` moves each time upstream publishes a new image. The same Dockerfile then builds different images.
Solution: Pin exact tags for base images and toolchains.
Reasoning: A reproducible build makes rollback and debugging easier.
Avoid: `FROM python:latest`
Example: `FROM node:18.20.3-alpine3.20`

## Rule 3: Keep build context clean with `.dockerignore`

Problem: Unneeded files in the build context, such as `.git`, `node_modules`, and `.env`, slow the build and can leak secrets.
Solution: Exclude every file that the build does not need.
Example:

```dockerignore
.git
node_modules/
.env
```

## Rule 4: Optimize layer order for cache hits

Problem: When a layer changes, Docker rebuilds every layer after it.
Solution: Put rarely changed steps, such as the dependency install, first. Put frequently changed code last.
Reasoning: Most builds then reuse the cached dependency layers, which cuts CI time.
Example:

```dockerfile
COPY package*.json ./
RUN npm ci
COPY . .
```

## Rule 5: Merge related `RUN` steps and clean in same layer

Problem: Every `RUN` adds a layer. A cleanup in a later layer does not shrink an earlier one.
Solution: Install the packages and remove their cache in one `RUN`.
Reasoning: The image then has fewer layers and no stale package cache.
Example:

```dockerfile
# Everything in one RUN
RUN apt-get update && \
    apt-get install -y --no-install-recommends curl && \
    rm -rf /var/lib/apt/lists/*
```

## Rule 6: Prefer `COPY` over `ADD`

Problem: `ADD` has hidden behavior: it downloads URLs and unpacks archives.
Solution: Use `COPY` for files. For a download, write an explicit `RUN curl|tar`.
Reasoning: Explicit build logic is easier to cache, audit, and debug.
Avoid: `ADD https://prostodevops.ru/file.tar.gz /app/`
Example: `COPY local.txt /app/`

## Rule 7: Use multi-stage builds

Problem: Shipping build toolchain in runtime image bloats size and risk.
Solution: Build in heavy stage, copy only runtime artifact to final stage.
Reasoning: Lean runtime image, smaller attack surface, faster deploy.
Example:

```dockerfile
FROM golang:1.21 AS builder # Stage 1: build
RUN go build -o /app
FROM alpine # Stage 2: clean runtime
COPY --from=builder /app /app # Copy ONLY binary from builder
```

## Rule 8: Use BuildKit features

Problem: Legacy builder misses useful optimizations and secure secret mounts.
Solution: Ensure BuildKit is enabled (new Docker enables it by default).
Reasoning: Better performance and modern Dockerfile features.
Example: `DOCKER_BUILDKIT=1 docker build .`

## Rule 9: Do not run app as root

Problem: Root in container is high-impact if container escape happens.
Solution: Create unprivileged user and switch with `USER`.
Reasoning: Least-privilege is a baseline hardening control.
Example:

```dockerfile
RUN addgroup -S app && adduser -S app -G app
COPY --chown=app:app . .
USER app
```

## Rule 10: Use Build Secrets, not `ARG`/`ENV`, for creds

Problem: `ARG`/`ENV` values can leak via layers/history.
Solution: Mount secrets at build time with BuildKit and consume in a single `RUN`.
Reasoning: Secret is ephemeral and not baked into final image/history.
Example:

```dockerfile
RUN --mount=type=secret,id=token \
    TOKEN="$(cat /run/secrets/token)" && \
    npm install
```

## Rule 11: Handle PID 1 and signals correctly

Problem: Shell wrappers often swallow `SIGTERM`; app gets `SIGKILL` from k8s later.
**Solution A:** Use `exec` in entrypoint script so app becomes PID 1.
**Solution B:** Use `tini` as init/entrypoint to forward signals and reap zombies.
Reasoning: Graceful shutdown protects in-flight requests and data integrity.
Example:

```bash
#!/bin/sh
exec node app.js
```

```dockerfile
# Setup tini
RUN apk add --no-cache tini
ENTRYPOINT ["/sbin/tini", "--"]
CMD ["node", "app.js"]
```

## Rule 12: Add `HEALTHCHECK`

Problem: "Process alive" is not equal to "service healthy". Cuz app may be in deadlock, connect lost or smth.
Solution: Probe a real health endpoint with timeout.
Reasoning: Orchestrator can stop routing to broken containers sooner.
Example:

```dockerfile
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s \
  CMD curl -f http://localhost:8080/health || exit 1
```

## Rule 13: Lint Dockerfiles with Hadolint

Problem: Manual review misses common issues.
Solution: Run hadolint locally and in CI.
Reasoning: Fast static checks catch risky patterns early.
Example: `docker run --rm -i hadolint/hadolint < Dockerfile # In CI`
