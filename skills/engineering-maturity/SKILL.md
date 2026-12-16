---
name: engineering-maturity
description: >-
    Use this skill when a team asks which engineering practices are missing and in
    what order to adopt them (maturity assessment, practice gap analysis, "what should we
    improve first?"). Do not use it for bug fixes, code review, or architecture decisions.
---

# Engineering maturity

Help a team spend limited improvement effort where it matters most: name the specific missing
practices that fit this team's size and project, ranked by the fastest return on that effort.
Do not give generic advice like "improve CI/CD".

## Procedure

### Step 1: Find the team size stratum

Do this first. Every recommendation depends on the stratum.

Ask: "How many engineers are on this team (including QA, DevOps, and embedded SRE)?"

Classify the team:

- Small: ≤10
- Medium: 11-50
- Large: 51-150
- More than 150: the research excluded these teams because the sample was too small. State in the answer that the recommendations are extrapolated.

### Step 2: Search the repository

Search the repository for each artifact. Record each as ✔ present / ✘ absent / ? unclear.
If you do not find a file, mark it ✘.

Read [recon-checklist.md](references/recon-checklist.md) for the artifacts to search for.

### Step 3: Ask targeted questions

Ask only about items that recon marked ✘ or ? and that have Δ ≥ 2.0 for the team's stratum.
Ask yes-no or single-choice questions.

Always ask these questions. The repository does not answer them:

1. If step 1 did not settle it: how many engineers are on the team?
2. Does each release have a single named owner (DRI) who is responsible end-to-end?
3. Are secrets stored in a centralized secrets manager (Vault, AWS Secrets Manager, GCP Secret Manager) - not in `.env` files or config repos?
4. When a test fails in CI, does it block the merge, or can developers override and merge anyway?
5. Are your CI/CD pipelines based on a shared template, or does each service maintain its own independently?

Ask each question below only if the search did not find the artifact before the colon:

6. Onboarding guide: does a written onboarding guide exist outside the repository, such as in a wiki?
7. ADR directory: does the team record significant technical decisions anywhere, such as in ADRs, RFCs, or informal decision logs?
8. SLO or SLI files: are SLIs and SLOs defined for key user-facing flows, such as availability and latency?
9. Rollback docs: have you ever rolled back a real release to rehearse the procedure?

## Practice data

Read [practice-database.md](references/practice-database.md) before building the gap table.
It holds the glossary, the research source and its limitations, the practice list, Δ and ROI
values, and baseline scores per stratum.

## Output format

After the search and the questions, answer in exactly this structure. Start with section 1, without a preamble.

### 1. Team profile

- Size stratum: Small / Medium / Large / >150-extrapolated
- Evidence sources: repository search / answers to questions / both
- Confidence: high / partial. For partial, list what you could not determine

### 2. Recon summary

List every checked artifact as ✔ / ✘ / ?, grouped by category. Include the ✘ items. The gap table uses them.

### 3. Practice gap table

Include only the practices that are absent (✘ in the search or "no" in an answer) and have Δ ≥ 1.5 for this stratum. Sort the rows by ROI, highest first.

| Priority | Practice | How you found the absence                | Δ   | Effort (h) | ROI | Dimensions affected |
|----------|----------|------------------------------------------|-----|------------|-----|---------------------|
| 1        | ...      | [artifact not found / answer was "no"]   | ... | ...        | ... | ...                 |

### 4. Implementation order

Weeks 1-2 (ROI > 0.3 - do these first):

- `<practice name>: <one-line implementation hint>`

Weeks 3-5 (ROI 0.1-0.3):

- ...

Weeks 6-8+ (ROI < 0.1 - infrastructure investment):

- ...

### 5. Caveats

- List the assumptions that the ? items forced
- Flag each dimension at ≥ 7.0, where returns diminish
- Note a team size over 150: the data is extrapolated
- If one role gave all the answers, note the role perception gap. In the research, developers rate quality 0.6-0.9 points lower than team leads and CTOs on alerting, review, and engagement. The actual gaps can differ.

## Quality criteria

An answer from this skill is acceptable only if:

- It finds the team size stratum before any recommendation
- Every recommendation names a specific practice, such as "add a PR template with a rollback field", not a direction such as "improve review quality"
- Every recommendation gives Δ and ROI from [practice-database.md](references/practice-database.md)
- It lists each recon artifact as ✔ or ✘ from the search, not from context
- It separates the observations of the search from the assumptions

An answer is not acceptable if:

- It recommends "improve CI/CD" without naming the missing practice and the reason
- It gives the same priority list for every team size stratum
- It recommends a practice without first checking whether the team already has it
- It omits the Δ and ROI numbers
