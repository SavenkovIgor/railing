---
name: report
description: >-
  You should use this skill when:
  asked to write a technical report about existing code into `notes/<task_id>/`,
  asked for an architecture overview of classes, modules, or a subsystem,
  asked to explain data flow, ownership, or lifecycle before working on a feature,
  asked to clean up, review, or check a report in `notes/`,
  asked to verify that a technical markdown document matches the code
---

# Report

Write a technical report about existing code into `notes/<task_id>/`, or review one: fix its form
and check its claims against the code.

## DependsOn

- [notes.instructions.md](/com.github.copilot/rules/notes.instructions.md)
- [reports-overview.instructions.md](/com.github.copilot/rules/reports-overview.instructions.md)

## Pick the mode

Given a report path, review it. Otherwise write a new report.

## Pick the profile

| Kind | Request | Profile |
|---|---|---|
| `overview` | Understand classes, a subsystem, or a flow | [overview](/com.github.copilot/rules/reports-overview.instructions.md) |

To write: if no profile matches the request, stop and ask the user. Do not invent a structure.

To review: if the suffix of the report is not `.overview.md`, apply only the content rules of the
profile and say so.

## Write

1. Collect the inputs the profile lists and read them fully
2. Find the task ID and name the report as the notes requirements say
3. Create the report in `notes/<task_id>/` with the profile's sections as headings
4. Fill each section as the profile says: link every statement about code and mark inferences
5. Fix the form as in review step 1
6. Reply with the report path and offer a review

Limit your own check of the claims to their links. The review checks the claims in a clean
context, free of the assumptions that produced them.

## Review

### 1. Fix the form: edit in place

- Fix every formatting, language, and filler violation of the profile directly in the file
- Do not change facts, link targets, or code. If a fix needs a fact change, report it as a
  finding instead

### 2. Verify against code: report only

Run this step in a subagent. Pass it only the report path and the instructions below. Without
this conversation, the subagent does not share the author's assumptions. If no subagent tool is
available, do it yourself and re-read the code for every claim.

Subagent instructions:

- Check every code link: the file exists and the line is inside the named symbol
- Pick the key claims: ownership, lifecycle, threading, call order, data flow, error handling.
  Verify each one by reading the code
- Return each claim as: report location, claim, verdict (`confirmed`, `wrong`, `unverifiable`),
  evidence link

### 3. Profile checks: report only

Run the profile's checks, the content rules included.

### Output Format

```text
Form fixes: <N> edits (<rule IDs>)

Findings:
1. [wrong | missing | unverifiable | <rule ID>] <section> - <problem>
   Evidence: <path#Lline>
   Fix: <proposed change>
```

List only `wrong` and `unverifiable` claims. Apply a finding only after the user picks it, for
example with "fix 1, 3".
