---
name: Overview Report Profile
applyTo: 'notes/**/*.overview.md'
---

# Overview report profile

Describes how a group of existing classes or modules works, so that a reader
learns the code before they change it. Every rule is a pass/fail check. Reviews cite rules by ID.

## Content

- R1 Every statement about specific code links to it:
  `[Symbol](path/from/repo/root#L42)`
- R2 State only what you read in the code. Prefix anything inferred with `Assumption:`
- R3 Explain intent, contracts, and non-obvious behavior. Do not retell code line by line
- R4 A block of source code has at most 15 lines and only the lines the text discusses.
  For anything longer, link to the code. A diagram, such as Mermaid, has no line limit
- R5 Define domain terms in the `Terminology` section
- R6 Describe the code as it is. Prefix an obvious design flaw that matters to the
  reader's change with `Flaw:`. Give no other critique or recommendations

## Input

- The classes, files, or modules named in the request
- Read each of them fully

## Structure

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

## Checks

- O1 Every input class or module appears in `Roles and goals`
- O2 Every `Data flow` step names the source, the target, and what is passed
- O3 Every class in `Roles and goals` has a subsection or paragraph in `Internal mechanisms`
- O4 Every long-lived object has a creator and an owner in `Lifecycle and ownership`
- O5 The report states threads, processes, or IPC when the code uses them
- O6 The report is at most 250 lines, excluding code blocks
