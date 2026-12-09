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

## Pick the mode

Given a report path, review it. Otherwise write a new report.

## Pick the profile

| Kind | Request | Profile |
|---|---|---|
| `overview` | Understand classes, a subsystem, or a flow | [overview](#overview-profile) |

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

## Overview profile

An overview report describes how a group of existing classes or modules works, so that a reader
learns the code before they change it. Every rule is a pass/fail check. The review cites rules by
ID.

### Content

- R1 Every statement about specific code links to it:
  `[Symbol](path/from/repo/root#L42)`
- R2 State only what you read in the code. Prefix anything inferred with `Assumption:`
- R3 Explain intent, contracts, and non-obvious behavior. Do not retell code line by line
- R4 A block of source code has at most 15 lines and only the lines the text discusses.
  For anything longer, link to the code. A diagram, such as Mermaid, has no line limit
- R5 Define domain terms in the `Terminology` section
- R6 Describe the code as it is. Prefix an obvious design flaw that matters to the
  reader's change with `Flaw:`. Give no other critique or recommendations

### Input

- The classes, files, or modules named in the request
- Read each of them fully

### Structure

Use these `##` sections in this order:

1. `Terminology`: domain terms used in the report
2. `Roles and goals`: the shared goal and the role of each class in it
3. `Internal mechanisms`: how each class does its job, with the non-obvious
   logic, state, and contracts. This is the most detailed section
4. `Data flow`: numbered steps of how data moves between classes,
   each step with a code link
5. `Relationships`: inheritance, composition, dependencies
6. `Lifecycle and ownership`: which objects are long-lived and which are
   short-lived, and who creates, owns, and destroys each
7. `Framework patterns`: for each class, check whether it:
   - follows a known pattern, such as a service, a repository, or a factory
   - works across threads or processes, or uses IPC
   - has observers, listeners, or event subscriptions
   - has non-obvious build or dependency constraints

   If none apply, omit the section

### Checks

- O1 Every input class or module appears in `Roles and goals`
- O2 Every `Data flow` step names the source, the target, and what is passed
- O3 Every class in `Roles and goals` has a subsection or paragraph in `Internal mechanisms`
- O4 Every long-lived object has a creator and an owner in `Lifecycle and ownership`
- O5 The report states threads, processes, or IPC when the code uses them
- O6 The report is at most 250 lines, excluding code blocks
