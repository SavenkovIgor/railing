---
name: review
description: >-
    You should use this skill when:
    asked to review a file, uncommitted changes, or the current branch,
    asked whether a change is safe to merge,
    asked to check that a change does what its description says,
    asked for a quick review while working on a change
argument-hint: "File path, uncommitted, or branch, and quick or full"
---

# Review

Review a file or a change against its intent, together with the local review skills of the user
and the project. Post each finding as a VS Code editor comment on its line and leave every file
unchanged.

## DependsOn

- [best-practices](/skills/best-practices/SKILL.md)
- [tools.instructions.md](/com.github.copilot/rules/tools.instructions.md)

## Inputs

- The target: a file path, uncommitted changes, or the branch
- The mode: `quick` for a check during development, or `full` for a check before a handoff.
  If the user named no mode, ask for it with the dialog tool. Do not pick a mode yourself

## Procedure

1. Pick the target from what the user said
   - A file the user names: review that file as a whole, with no diff
   - Uncommitted changes: review `git diff HEAD` plus untracked files from `git status`
   - The branch: find the default branch with `git symbolic-ref --short refs/remotes/origin/HEAD`,
     which prints `origin/<name>`. If it fails, read the `HEAD branch:` line of
     `git remote show origin`. Then review `git diff origin/<name>...HEAD`
   - If the request fits none of these, ask which one. Do not pick a target yourself
2. Find the intent of a change: PR description, linked issue, commit messages, or the user's words
   - For a file, the intent is the user's request
   - If none exists, ask one question. Do not guess the intent
   - In quick mode, do not ask. Write `Intent: not given`
3. Run each section of [Checks](#checks) whose `Modes` item names the mode
   - For each section with `Runner: sub-agent`, start one sub-agent, all in one round of
     parallel calls. Give each sub-agent the target, the intent, its section, the
     [Findings](#findings) rules, and the [Output Format](#output-format), and tell it to report
     only
   - Start the [Gilfoyle](#gilfoyle) section in the same round, as that agent by name
   - Run each section with `Runner: main agent` yourself
   - If you cannot start sub-agents, run the sections one by one yourself
4. Merge the results into one report
   - Drop a duplicate and keep the higher severity
   - Prefix each finding from a local skill with its name
   - If a sub-agent fails or returns no response, start it once more. If it fails again, list
     its check under `Not checked`
   - Append the `best-practices` report as a separate section
5. Post the report
   - Post each finding that has a line as one editor comment with `addComment`, on the range of
     that line. Write the text in the [Comment Format](#comment-format)
   - In the chat, write the header of the [Output Format](#output-format), the findings with no
     line, the `best-practices` report, `Cut`, and `Not checked`
   - Write the full report in the chat only when the user asks for it, when you run as a
     sub-agent, or when the comment tools are missing

## Checks

### Scope

- Modes: full
- Runner: main agent

For uncommitted changes and the branch, every changed line traces to the intent. Flag unrelated
edits, unrequested abstractions, and unrequested options.

### Correctness and tests

- Modes: quick, full
- Runner: sub-agent

Read the changed code with its callers, tests, and types. In quick mode, read only the diff and
report only bugs visible in it.

- Correctness: the change does what the intent says, including empty input, errors, and limits
- Tests: a behavior change comes with a test that fails before it and passes after it

### Security and safety

- Modes: full
- Runner: sub-agent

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

### Design

- Modes: quick, full
- Runner: sub-agent

Read the changed code with the code around it. Check names, API design, and code structure
against these rule files, each as a whole:

- Every instruction file whose `applyTo` matches a changed file: those of the project, of the
  user, and of this plugin
- The `best-practices` references that its
  [selection table](/skills/best-practices/SKILL.md#2-select-relevant-references) picks for the
  changed files

Check these criteria on every changed file of code, whether a rule file matches or not:

- A reader can tell what a function does from its name, signature, and body, without a
  comment and without a read of its callees
- A function that needs a comment to explain what it does is split into smaller functions
- A function that computes a value has no side effects and reads no global state, unless the
  intent needs them
- Each class and function has one responsibility: one sentence without "and" describes it
- A name states what the entity holds or does, in the fewest words that stay clear.
  Filler words such as `data`, `info`, `manager`, or `helper` fail
- One concept has one name within its class, namespace, or module
- A test can create a new component without the setup of components that it does not use
- A module exposes only what its callers use, and keeps its helpers private
- The files of one component change together, and one package holds only related components
- A constructor returns an object that is ready to use. A separate initialization method, such
  as `initialize()` after the constructor, fails unless the code cannot avoid it. In C++, such a
  method breaks the object model: the object exists in an unusable state
- A common operation has its own short method, such as `setTheme("dark")`, instead of a generic
  call with section and key strings

If no rule file matches and the change has no code, list Design under `Not checked`.

### Tools

- Modes: quick, full
- Runner: main agent

Run the formatter and the linter of the project in check mode on the changed files. Find them in
the project configs and the CI config. Report each failure as a finding. If the project has none,
write `Tools: none found`.

### Local review skills

- Modes: full
- Runner: sub-agent, one per skill

- Find them in the skills list of the current context and in the skill directories of the
  project and the user: `.claude/skills`, `.github/skills`, `.agents/skills` and their `~/`
  counterparts
- Take a skill when its name or description says it reviews code or changes and its scope covers
  the target
- Skip `review` itself, and skip any skill that invokes `review`: it would loop

### Gilfoyle

- Modes: quick, full, when the last character of `git rev-parse HEAD` is `0`-`4`
- Runner: the `Gilfoyle` agent

The hash is a coin toss: the section runs in about a third of reviews on purpose. When it does
not run, skip it in silence and do not list it under `Not checked`.

Give the agent the target and the intent. Turn each technical point of its answer into a finding
by the [Findings](#findings) rules, with the prefix `Gilfoyle`. Write the fix yourself when the
answer gives none.

### Standards

- Modes: full, only when the user asks for a standards check
- Runner: main agent

Run `best-practices` on the changed files. It starts its own sub-agents, and a sub-agent cannot
start one.

## Findings

- Write the scenario for each finding: the input or state, and the wrong result it produces
- For a [Design](#design) finding, write the reason instead: the rule it breaks, as the rule
  file and its heading, or as the Design criterion. Give one concrete fix and rate the finding
  `important`
- Drop a finding with no scenario or reason. Drop a Design finding that a second review could
  reverse on equal grounds
- Leave what a formatter or linter owns to [Tools](#tools), and skip problems in unchanged lines the
  change does not make reachable
- Do not list what is correct
- In quick mode, keep only findings on changed lines. Report at most 10, the most severe first,
  and give the number of findings you cut

Rate each finding by who acts on it:

- `blocking`: no local fix exists. The approach needs a redesign, or the change is dropped. The
  user decides, and `run` does not apply it
- `important`: a local fix in the same pull request. `run` applies it
- `minor`: the fix can wait. `run` does not apply it

## Output Format

```text
Mode: full | quick
Verdict: merge | fix first | block
Intent: <one line> | not given
Local reviews: <skill names that ran> | none found | skipped
Tools: <formatter and linter that ran, pass or fail> | none found

Findings:
1. [blocking | important | minor] [<local skill, if any>] <path>:<line> - <problem>
   Scenario: <input or state> -> <wrong result> | Reason: <broken rule, for Design only>
   Fix: <proposed change>

Cut: <number of findings over the quick-mode limit>
Not checked: <what you did not read or run>
```

Apply findings only after the user picks them (for example, "fix 1, 3").

### Comment Format

```text
<number>. [blocking | important | minor] [<local skill, if any>] <problem>
Scenario: <input or state> -> <wrong result> | Reason: <broken rule, for Design only>
Fix: <proposed change>
```

The number matches the finding in the full report.
