---
name: review
description: >-
    You should use this skill when:
    asked to review a file, uncommitted changes, or the current branch,
    asked whether a change is safe to merge,
    asked to check that a change does what its description says,
    asked for a quick review while working on a change
argument-hint: "File path, uncommitted, or branch. Optional: quick, local: <skills> | none"
---

# Review

Review a file or a change against its intent, together with the local review skills of the user
and the project. Report the findings and leave every file unchanged.

## DependsOn

- [best-practices](/skills/best-practices/SKILL.md)

## Inputs

- The target: a file path, uncommitted changes, or the branch
- `quick`, optional: a check during development. Without it, the skill runs a full review
- `local: <skill>, <skill>` or `local: none`, optional: the local review skills that step 3 runs

## Procedure

1. Pick the target from what the user said
   - A file the user names: review that file as a whole, with no diff
   - Uncommitted changes: review `git diff HEAD` plus untracked files from `git status`
   - The branch: find the default branch with `git remote show origin | grep HEAD`
     (the line reads `HEAD branch: <name>`), then review `git diff origin/<name>...HEAD`
   - If the request fits none of these, ask which one. Do not pick a target yourself
2. Find the intent of a change: PR description, linked issue, commit messages, or the user's words
   - For a file, the intent is the user's request
   - If none exists, ask one question. Do not guess the intent
   - In quick mode, do not ask. Write `Intent: not given` and skip [Scope](#scope)
3. Start the sub-agents in one round of parallel calls: two for your own pass and one per local
   review skill. Give each sub-agent the target, the intent, the [Findings](#findings) rules,
   and the [Output Format](#output-format), and tell it to report only
   - Own pass: one sub-agent for [Correctness and tests](#correctness-and-tests) and one for
     [Security and safety](#security-and-safety). Each reads the changed code with its callers,
     tests, and types
   - Local review skills: one sub-agent per skill. Skip them in quick mode
     - With `local: <skill>, <skill>`, run exactly these skills. List a name you cannot find
       under `Not checked`. With `local: none`, run no local skill
     - Otherwise, find them in the skills list of the current context and in the skill
       directories of the project and the user: `.claude/skills`, `.github/skills`,
       `.agents/skills` and their `~/` counterparts
     - Take a skill when its name or description says it reviews code or changes and its scope
       covers the target
     - Skip `review` itself, and skip any skill that invokes `review`: it would loop
   - `best-practices`, only when the user asks for a standards check, and not in quick mode: run
     it on the changed files yourself, not in a sub-agent. It starts its own sub-agents, and a
     sub-agent cannot start one
   - Check [Scope](#scope) yourself: it needs only the diff and the intent
   - If you cannot start sub-agents, run the same checks one by one yourself
4. Merge the results into one report
   - Drop a duplicate and keep the higher severity
   - Prefix each finding from a local skill with its name
   - If a check fails or returns no response, list it under `Not checked`. Do not retry it
   - Append the `best-practices` report as a separate section

## Criteria

### Scope

For uncommitted changes and the branch, every changed line traces to the intent. Flag unrelated
edits, unrequested abstractions, and unrequested options.

### Correctness and tests

- Correctness: the change does what the intent says, including empty input, errors, and limits
- Tests: a behavior change comes with a test that fails before it and passes after it

### Security and safety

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

## Findings

- Write the scenario for each finding: the input or state, and the wrong result it produces
- Outside quick mode, a `minor` finding can give a reason instead, such as for a name or a design
  choice
- Drop a finding that has neither
- Skip what a formatter or linter owns, and skip problems in unchanged lines the change does not
  make reachable
- Do not list what is correct
- In quick mode, keep only `blocking` and `important` findings on changed lines. Report at most
  5, the most severe first, and give the number of findings you cut

## Output Format

```text
Mode: full | quick
Verdict: merge | fix first | block
Intent: <one line> | not given
Local reviews: <skill names that ran> | none found | skipped

Findings:
1. [blocking | important | minor] [<local skill, if any>] <path>:<line> - <problem>
   Scenario: <input or state> -> <wrong result> | Reason: <why it matters, minor only>
   Fix: <proposed change>

Cut: <number of findings over the quick-mode limit>
Not checked: <what you did not read or run>
```

Apply findings only after the user picks them (for example, "fix 1, 3").
