# CI/CD Pipeline Best Practices Guide

## About This Guide

This guide explains the design principles of a CI/CD pipeline. It does not document tools or give ready-made configs.
It shows why a pipeline has its structure and how to adapt the depth of checks to the context.
It also shows how to tell real protection from checks that only look like protection.

Audience: developers, DevOps engineers, and tech leads who design or improve pipelines.

## Terms

- IaC - Infrastructure as Code.
- DAG - directed acyclic graph.
- Pipeline - the jobs that one trigger starts, with the dependencies between them. The jobs and dependencies form a DAG.
- Stage - a logical phase of the pipeline, such as Lint, Test, or Build. A stage holds one or more jobs.
- Job - a unit of work that runs on one runner. Independent jobs can run in parallel.

In GitLab, the `stages` keyword declares the stages. In GitHub Actions, a pipeline is a workflow run.
GitHub Actions has no stage keyword, so a stage there is a group of jobs that list the jobs of the previous stage in `needs`.

## General Best Practices

### Pipeline Speed

A pipeline can fail at any stage. Put the fast checks that fail most often at the start of the pipeline.

- Fail Fast - if the dependencies allow it, fast checks run first and slow checks run after them.
- Parallelism - independent jobs with similar run times run in parallel.
- Timeouts - each job has a hard timeout, so a hung job cannot block the pipeline for hours.

### Stability and Reproducibility

- Pipeline as Code - the pipeline is stored and versioned in the same repository as the code.
- Idempotency - a rerun of the pipeline gives the same result.
- Hermetic builds - the build is isolated from its environment. Pinned versions alone do not isolate it.
  Look for unpinned dependencies, timestamps in artifacts, environment variables that change the output, and network calls during the build.
- Caching - the cache key for dependencies is the hash of the lock file, so any change of a dependency invalidates the cache.
- No Snowflake runners - all runners are identical, IaC deploys them, and nobody changes them by hand.
- Immutable infrastructure - nobody changes staging or prod by hand. All changes go through code and the pipeline.
- Forbid manual changes - a manual change of the infrastructure raises an alert, and automation reverts it to the IaC state.
- Reproducible artifacts - two builds from the same commit give bit-identical artifacts.
  Staging and prod get this exact artifact, with no rebuild or changes. This is why a deployment can trust the artifact.
- Environment-isolated artifacts - a change in the build environment does not change the artifact.

### Testing

- Test isolation - tests do not depend on their order or on external services. Mocks and stubs replace the external services.
  A random test order shows hidden dependencies between tests.
- Test Pyramid - the project has many unit tests, fewer integration tests, and few end-to-end (E2E) tests.
- Coverage gate - the pipeline fails when code coverage drops below 80-85%. A higher threshold does not pay off in most projects.
- Environment Parity - staging is as close as possible to prod in configuration, data, and infrastructure.

### Dependency Management

- Pinned dependencies - lock files pin all project dependencies, transitive ones included.
- Pinned OS dependencies - the Dockerfile or a similar file pins all OS dependencies, such as libraries and runtimes.
- Automatic update PRs - a bot such as Renovate or Dependabot opens a PR for each dependency update.
  A `patch` update merges automatically. A `minor` or `major` update needs a manual approval.
- SCA on every PR - software composition analysis (SCA) runs on every PR, not only on a schedule. New CVEs appear at any time.

### Security

- Secret manager - the pipeline gets secrets only from a secret manager, such as Vault, AWS Secrets Manager, or GitHub Secrets.
  Code never contains secrets.
- Branch protection - a change merges to `main` or `release/*` only through a PR, and only after CI passes.
- No CI bypasses - hotfixes also go through the pipeline. Speed comes from a fast pipeline, not from a skipped one.
- SAST on every PR - the pipeline runs static application security testing (SAST) on every PR.
- Image scanning - a scanner such as Trivy or Grype checks each Docker image before the pipeline publishes it.
- Least privilege - the CI runner has the minimum permissions. Staging and prod use separate roles.
- Artifact signing - the pipeline signs each artifact with a Sigstore tool such as Cosign.

### Deployment Reliability

- Deployment strategies - a prod deployment uses Blue-Green, Canary, or Rolling Update, not `stop-start`.
- Feature flags - feature flags turn features on and off in a deployed release. They do not replace a deployment.
- Automatic rollback - the pipeline rolls back a release when a metric such as the error rate or the latency spikes.
- Protected branches - the pipeline deploys to prod only from protected branches, such as `main` and `release/*`.
- One artifact - CI builds the image once and deploys it to staging and prod without a rebuild.

### Observability

- DORA metrics - the team tracks the DevOps Research and Assessment (DORA) metrics: Deployment Frequency, Lead Time, mean time to restore (MTTR), and Change Failure Rate.
- Deployment markers - monitoring shows the version of each deployment, for example as Grafana annotations or Datadog deployment markers.
- Notification routing - a failure on a feature branch notifies only the PR author. A failure on `main` or `release/*` notifies the whole team.

### Default Pipeline and Its Modifications

The default pipeline has the stages in the table below. A project can split a stage into more jobs or run its jobs in parallel, but the order of the stages usually stays the same.
The order obeys the Fail Fast principle: the cheapest checks run first.

| Stage         | Question                                       | Typical Tools                      | Cost    |
|---------------|------------------------------------------------|------------------------------------|---------|
| Lint          | Is the code valid in syntax, style, and types? | lint, format, type check           | seconds |
| Test          | Is the code correct and secure?                | unit tests, integration, SAST, SCA | minutes |
| Build         | Is the artifact built and packaged?            | compile, docker build, bundle      | minutes |
| Scan and Sign | Is the artifact free of CVEs and signed?       | Trivy, Grype, Cosign, SBOM         | minutes |
| Deliver       | Does the artifact work in production?          | deploy → smoke → monitor           | hours   |

```mermaid
flowchart LR
    TRIGGER([Trigger])
    LINT[Lint]
    TEST[Test]
    BUILD[Build]
    SCAN[Scan and Sign]
    DELIVER[Deliver]

    TRIGGER --> LINT
    LINT --> TEST
    TEST --> BUILD
    BUILD --> SCAN
    SCAN --> DELIVER
```

Two factors change the pipeline most: the type of the project and the purpose of the trigger.

Types of the project:

- Infrastructure / IaC - a declarative description of the infrastructure, such as Terraform, Docker, or Ansible.
- Backend - server services and APIs, such as REST, gRPC, GraphQL, or worker processes.
- Frontend - web applications, such as React or Angular.
- Library / Package / SDK - reusable code that the pipeline publishes to a package manager, such as npm, PyPI, or Maven Central.
- App - a native application that the pipeline publishes to an app store, such as the App Store, Google Play, Steam, or Microsoft Store.

Purposes of the trigger:

- `PR validation` - a push to a feature branch with an open PR starts the pipeline.
  It gives quick feedback on the code before the merge into the `dev` or `main` branch.
- `Release / Publish` - a merge into a protected branch, such as `release/*`, or a tag push starts the pipeline.
  It builds a versioned artifact, verifies it in staging, and delivers it to prod, a package manager, or a store.
- `Scheduled / Bot trigger` - a schedule starts the pipeline, without a git event.
  It runs regular checks that do not need to run on every commit but protect the quality and security of the project.
- `Manual` - an operator starts the pipeline on request.
  It runs emergency operations, such as a hotfix or a rollback.
  It also runs heavy checks on demand, such as all tests or a deployment of a specific tag.

The `Scheduled / Bot trigger` and `Manual` pipelines differ from the default pipeline the most.

### Types of Testing

- Unit Tests - check the logic of one function or class in isolation, without external dependencies.
- Integration Tests - check how several components work together, such as a database, a queue, or an external service in a container.
- E2E Tests - run a complete user scenario through the real UI or the API gateway.
- Smoke Tests - a minimal set of quick checks that the service is alive and responds. They do not test in depth.
- Contract Tests - check that the API of a producer stays compatible with its consumers, with tools such as Pact or Spring Cloud Contract.
- Performance / Load Tests - measure throughput, latency percentiles, and behavior under load.
- Visual Regression Tests - compare screenshots or the DOM of a page between versions.
- SAST - finds vulnerabilities in the source code without running it, such as SQL injection or hardcoded secrets.
- DAST (Dynamic Application Security Testing) - attacks a running application over HTTP to find vulnerabilities, with tools such as OWASP ZAP or Nuclei.

### Deployment Strategies

- Recreate - stops the old version, then starts the new one. It is simple but causes downtime.
- Rolling Update - replaces the instances of the old version with new ones gradually, one at a time or in batches. It causes no downtime, and Kubernetes supports it natively. Both versions run in prod at the same time, so the new version must be backward compatible.
- Blue-Green - keeps two identical environments: Blue runs the current prod version, and Green runs the new version. A change of the router or load balancer switches the traffic. Rollback is instant, but the strategy needs double resources, and the databases of the two environments are hard to keep in sync.
- Canary - sends a small part of the traffic, 1 to 10%, to the new version. The part grows while the metrics stay healthy. A failure affects few users, but the rollout is harder to observe. It needs metrics that tell a healthy version from a failing one.
- Feature Flag - the code is deployed, but a flag hides the feature. The team enables the feature without a new deployment. This separates the deployment from the release, but old flags accumulate as technical debt.

### DORA Metrics

DORA metrics are four metrics that measure how well a team delivers changes. Measure them for a team or a product, not for one pipeline.

- Deployment Frequency - how often the team deploys to prod (`number_of_deployments / period`).
- Lead Time for Changes - the time from a commit to working code in prod (`deploy_timestamp - commit_timestamp`).
- MTTR - the average time to restore the service after an incident (`sum(restore_time) / incidents`).
- Change Failure Rate - the fraction of deployments that cause an incident or a rollback (`failures / total_deployments`).

> How to use: DORA metrics diagnose problems. Do not use them to compare teams. A low Deployment Frequency with a long Lead Time for Changes shows that the batches of changes are too large. Split them into smaller batches. A high Change Failure Rate with a high Deployment Frequency shows that the gate before prod is too weak. Make the gate stricter.

### Versioning Best Practices

#### Semantic Versioning (SemVer) - for libraries, SDKs, CLIs, Marketplace Apps

```text
MAJOR.MINOR.PATCH[-pre_release][+build_metadata]
  1  .  4  .  2  -  rc.1      + git.a3f9c12
```

| Component      | When to Increment                                                  |
|----------------|--------------------------------------------------------------------|
| `MAJOR`        | A change breaks the backward compatibility of the API.             |
| `MINOR`        | A change adds a feature and keeps the backward compatibility.      |
| `PATCH`        | A change fixes a bug and keeps the backward compatibility.         |
| `-pre_release` | The version is unstable. Examples: `alpha`, `beta`, `rc.1`.        |

In CI, a push of the git tag `v1.4.2` starts the pipeline. The pipeline reads the version from the tag.

```bash
# Example: version from git tag
VERSION=$(git describe --tags --abbrev=0)   # → v1.4.2
VERSION=${VERSION#v}                         # → 1.4.2
```

#### Calendar Versioning (CalVer) - for services, OS, data pipelines

```text
YYYY.MM.DD[-build_number]
2026.05.15-42
```

Use CalVer when the release date tells the user more than the version number, as in Ubuntu or pip.

#### Image Tagging - for Docker

Never deploy `:latest` to production.

```text
registry.io/myapp:1.4.2           # SemVer tag - for prod
registry.io/myapp:1.4.2-rc.1      # Release candidate - for staging
registry.io/myapp:main-a3f9c12    # Branch + short SHA - for dev/preview
registry.io/myapp:pr-247          # PR preview
```

An image in prod must be **immutable**: nobody rebuilds a tag with different content.
A tag names one fixed image. It does not move to a new image like a branch pointer.

#### API Versioning

```text
/api/v1/users    ← stable, don't break
/api/v2/users    ← new contract
/api/beta/users  ← experimental, no guarantees
```

A REST API puts the version in the URL. GraphQL and gRPC APIs use other mechanisms, such as field deprecation and backward-compatible schema evolution.

## Reproducible Builds

### Reproducible Build Definitions

- Source of truth - the files in the repo that fully define the build: scripts, lock files, the CI config, and the pinned toolchain.
- Generated artifact - a file that a tool generates, such as an IDE project file. It is useful, but the build does not need it.
- Local config - IDE settings, local config files, and other environment state of one machine. It can change a local build, but it must not change the main build on other machines. Never commit it.
- Snowflake - a build that works on one machine only, because it depends on environment state that nobody documented.

### Reproducible Build Practices

- Keep every file that affects the build output in the repo. Otherwise a clean clone cannot reproduce the build.
- Commit the generator, not the generated files. You can store a generated artifact for convenience, but it must not be the only way to a working build.
- Pin the versions of the toolchain and the dependencies. Otherwise different machines build different code and different binaries.
- Make every build step work without the IDE. The build must not need an editor.
- For a long-lived project or a project of several people, use a hermetic environment. Nix, Docker, and pinned containers give such an environment. Scripts only describe a reproducible build, and a hermetic environment enforces it.

## Feature Branch vs Release Branch Pipeline

### Design Principles

Each pipeline answers one question: what must the team know at this point, and how much does it cost to learn it later?

A feature branch is an experimental space, and its developer needs fast feedback on code quality. Here the pipeline is a tool for the developer, not an organizational control point. So it runs only fast checks (under 10 minutes) with high parallelism. It deploys to no long-lived environment.

A release branch, or `main` after a merge, is a **trust point**. Its code passed review, and users will get it. So its pipeline runs the checks that cost too much for every commit: full test suites, deployments to staging, security scans of the running service, and approvals.

### Feature Branch Pipeline (with PR)

Goal: fast feedback to the developer. The pipeline should finish in 5–15 minutes.

```mermaid
flowchart LR
    PUSH([Push to
feature/*]) --> PAR

    subgraph PAR ["In Parallel"]
        direction TB
        L[Lint and Format]
        U[Unit Tests
+ Coverage]
        S[SAST
+ SCA]
    end

    PAR --> BUILD[Build / Compile]
    BUILD --> PREV[Deploy Preview
 optional]

    style PAR fill:#dbeafe,stroke:#3b82f6
    style PREV fill:#fef9c3,stroke:#eab308
```

Include:

- Lint and format checks, to fail fast on style.
- Unit tests with a coverage gate.
- SAST and SCA (dependency scan), so that vulnerabilities show before the merge.
- Build or compile, to confirm that the code compiles.
- Deploy Preview (Vercel, Netlify, or an ephemeral namespace), only if a person must check the result visually.

Do not include:

- Integration and E2E tests. They are slow. If a change needs them, start them by a label or by a comment such as `/run-e2e`.
- DAST. It needs a stable deployed environment.
- Performance tests.
- Deployment to a long-lived staging environment.

Why: a developer can create and delete a feature branch dozens of times a day. Heavy checks there add noise, slow development, and waste resources.

### Release Branch Pipeline (merge to `main` or `release/*`)

Goal: controlled, verified delivery. Confidence matters more than speed.

```mermaid
flowchart LR
    MERGE([Merge to main /
release/*]) --> FULL_CI

    subgraph FULL_CI ["Full CI"]
        direction LR
        UU[Unit Tests] & IT[Integration Tests] & SS[SAST + SCA]
    end

    FULL_CI --> BUILD_ART[Build +
Publish Artifact]
    BUILD_ART --> STG[Deploy to Staging]
    STG --> HEAVY

    subgraph HEAVY ["Heavy Checks"]
        direction LR
        E2E[E2E Tests] & DAST2[DAST] & PERF[Performance]
    end

    HEAVY --> GATE{Release Gate}
    GATE -- ✔ --> PROD_FLOW([→ Production pipeline])
    GATE -- ✘ --> BLOCK([Block + notify])

    style FULL_CI fill:#dbeafe,stroke:#3b82f6
    style HEAVY fill:#dcfce7,stroke:#22c55e
    style GATE fill:#fce7f3,stroke:#ec4899
```

Include:

- Everything from the feature branch pipeline.
- Integration tests with real dependencies in containers.
- Publication of the artifact to a registry, with a version from the tag or the commit SHA.
- Deployment to staging.
- E2E tests, DAST, and performance tests against the staging deployment.
- Release Gate: automatic, by a quality or security score, or manual.

Key difference: this pipeline creates a **versioned artifact**. Production gets this exact artifact, the same binary or image that passed all staging checks. Production never gets a rebuild of the code.

### "Silent CI" Rule

A feature branch pipeline sends its failure notifications only to the author of the PR, not to shared channels. A release branch pipeline notifies the entire team, because its failure blocks everyone.

## Resources for Further Learning

- [DORA Metrics](https://dora.dev/) - four key DevOps metrics
- [SLSA Framework](https://slsa.dev/) - supply chain security levels
- [OpenSSF Scorecard](https://securityscorecards.dev/) - automated security assessment of a repository
- [Google SRE Book](https://sre.google/sre-book/table-of-contents/) - SLOs, SLAs, and SLIs in the context of deployment
- [Trunk-Based Development](https://trunkbaseddevelopment.com/) - branching strategy for fast CD
