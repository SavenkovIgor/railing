---
name: review
description: >-
    You should use this skill when:
    asked to review a file, uncommitted changes, or the current branch,
    asked whether a change is safe to merge,
    asked to check that a change does what its description says,
    asked for a quick review while working on a change,
    asked to check a file or a change against best practices
argument-hint: "File path, uncommitted, or branch, and quick or full"
---

# Review

Review a file or a change against its intent, together with the local review skills of the user
and the project. Post each finding as a VS Code editor comment on its line and leave every file
unchanged.

## DependsOn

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
3. Run each check of [Checks](#checks) whose `Mode`, `Pattern`, and `Condition` all hold, and each
   check that the user names
   - For each check whose `Runner` names an agent, start that agent by name, all in one round
     of parallel calls. Give each agent the target, the intent, its check, the
     [Findings](#findings) rules, and the [Output Format](#output-format), and tell it to report
     only
   - Run each check with `Runner: main agent` yourself
   - If only one check runs, run it yourself whatever its `Runner`: one sub-agent runs nothing in
     parallel and only adds its start-up time
   - If you cannot start sub-agents, run the checks one by one yourself
4. Merge the results into one report
   - Drop a duplicate and keep the higher severity
   - Prefix each finding from a local skill with its name
   - If a sub-agent fails or returns no response, start it once more. If it fails again, list
     its check under `Not checked`
5. Post the report
   - Post each finding that has a line as one editor comment with `addComment`, on the range of
     that line. Write the text in the [Comment Format](#comment-format)
   - In the chat, write the header of the [Output Format](#output-format), the findings with no
     line, `Cut`, and `Not checked`
   - Write the full report in the chat only when the user asks for it, when you run as a
     sub-agent, or when the comment tools are missing

## Checks

Each check is one subsection with these items:

- `Mode`: `quick`, `full`, or both: the modes of the run in which the check runs by itself.
  `manual`: the check runs only when the user names it or its topic. A check that the user names
  runs in any mode, whatever its `Pattern` and `Condition` say. A general request, such as a check
  against best practices, names every standards check that has a matching `Pattern`
- `Pattern`: the globs of the check. One of them must match a changed file, or the file under
  review. `applyTo` stands for the `applyTo` of the instruction file in `Check`. A check without
  `Pattern` fits every target
- `Condition`: any other condition that must hold. Most checks have none
- `Runner`: who runs the check: the main agent, or the agent whose `tools:` give the access the
  check needs. `Inspector` reads only, `Verifier` can also run the build and the tests, and
  `Gilfoyle` reviews in its own voice. At most one check has `Runner: Verifier`, so that no two
  builds run in parallel in one working tree
- `Check`: the reference file of the check, or the instruction file whose rules the check applies
  to each changed file that its `applyTo` matches. Such a check applies every rule of the file.
  The runner of a standards check reads its reference and the files that the reference names,
  and checks the target against every criterion of them as a whole

### Scope

- When: full
- Runner: main agent
- Check: [scope.md](references/scope.md)

### Correctness and tests

- When: quick, full
- Runner: Verifier
- Check: [correctness-and-tests.md](references/correctness-and-tests.md)

### Security and safety

- When: full
- Runner: Inspector
- Check: [security-and-safety.md](references/security-and-safety.md)

### Design

- When: quick, full
- Runner: Inspector
- Check: [design.md](references/design.md)

### Architecture

- When: quick, full; a changed file of code
- Runner: Inspector
- Check: [architecture.md](references/architecture.md)

### naming instructions

- When: full; the `applyTo` of its file matches a changed file
- Runner: Inspector
- Check: [naming.instructions.md](/com.github.copilot/rules/naming.instructions.md)

### markdown instructions

- When: quick, full; the `applyTo` of its file matches a changed file
- Runner: Inspector
- Check: [markdown.instructions.md](/com.github.copilot/rules/markdown.instructions.md)

### prose instructions

- When: quick, full; the `applyTo` of its file matches a changed file
- Runner: Inspector
- Check: [prose.instructions.md](/com.github.copilot/rules/prose.instructions.md)

### harness instructions

- When: quick, full; the `applyTo` of its file matches a changed file
- Runner: Inspector
- Check: [harness.instructions.md](/com.github.copilot/rules/harness.instructions.md)

### code instructions

- When: quick, full; the `applyTo` of its file matches a changed file
- Runner: Inspector
- Check: [code.instructions.md](/com.github.copilot/rules/code.instructions.md)

### code-cpp instructions

- When: quick, full; the `applyTo` of its file matches a changed file
- Runner: Inspector
- Check: [code-cpp.instructions.md](/com.github.copilot/rules/code-cpp.instructions.md)

### code-py instructions

- When: quick, full; the `applyTo` of its file matches a changed file
- Runner: Inspector
- Check: [code-py.instructions.md](/com.github.copilot/rules/code-py.instructions.md)

### Project and user instructions

- When: quick, full
- Runner: Inspector, one per instruction file
- Check: [project-instructions.md](references/project-instructions.md)

### API completeness

- When: full
- Runner: Inspector
- Check: [api-completeness.md](references/api-completeness.md)

### Tools

- When: quick, full
- Runner: main agent
- Check: [tools.md](references/tools.md)

### Local review skills

- When: full
- Runner: Inspector, one per skill
- Check: [local-review-skills.md](references/local-review-skills.md)

### Gilfoyle

- When: quick, full; the last character of `git rev-parse HEAD` is `0`-`4`
- Runner: Gilfoyle
- Check: [gilfoyle.md](references/gilfoyle.md)

The hash is a coin toss: the check runs in about a third of reviews on purpose. When it does
not run, skip it in silence and do not list it under `Not checked`.

### chromium standards

- When: full; the user asks for a standards check; C++ files that include Chromium headers:
  `base/`, `content/`, `chrome/`, `components/`
- Runner: Inspector
- Check: [chromium.md](references/chromium.md)

### python standards

- When: full; the user asks for a standards check; any `*.py` file
- Runner: Inspector
- Check: [python.md](references/python.md)

### cmake standards

- When: full; the user asks for a standards check; `CMakeLists.txt`, `*.cmake` files; build
  configuration and dependency management
- Runner: Inspector
- Check: [cmake.md](references/cmake.md)

### cicd standards

- When: full; the user asks for a standards check; `.github/workflows/`, `.gitlab-ci.yml`,
  pipeline configs, build scripts, lock files
- Runner: Inspector
- Check: [cicd.md](references/cicd.md)

### devops standards

- When: full; the user asks for a standards check; `*.tf`, `ansible*.yml`, provisioning and
  configuration management files
- Runner: Inspector
- Check: [devops.md](references/devops.md)

### docker standards

- When: full; the user asks for a standards check; `Dockerfile*`, `*.dockerfile`,
  `docker-compose*.yml`, `compose*.yml`
- Runner: Inspector
- Check: [docker.md](references/docker.md)

### vscode-tasks standards

- When: full; the user asks for a standards check; `.vscode/tasks.json`, `*.code-workspace`
  files with a `tasks` section
- Runner: Inspector
- Check: [vscode-tasks.md](references/vscode-tasks.md)

### agent standards

- When: full; the user asks for a standards check; `*.agent.md` files
- Runner: Inspector
- Check: [agent.md](references/agent.md)

### skill standards

- When: full; the user asks for a standards check; `SKILL.md` files
- Runner: Inspector
- Check: [skill.md](references/skill.md)

### instructions standards

- When: full; the user asks for a standards check; `*.instructions.md` files
- Runner: Inspector
- Check: [instructions.md](references/instructions.md)

### docs standards

- When: full; the user asks for a standards check; documentation `*.md` files (README, guides,
  wikis), except `notes/**/*.md`
- Runner: Inspector
- Check: [docs.md](references/docs.md)

### system-design standards

- When: full; the user asks for a standards check; design specs and proposals for a new system
  or a change to a system
- Runner: Inspector
- Check: [system-design.md](references/system-design.md)

### engineering standards

- When: full; the user asks for a standards check; published standards (RFC, OWASP, ISO, style
  guides) apply to the target
- Runner: Inspector
- Check: [engineering-standards.md](references/engineering-standards.md)

## Findings

- Write the scenario for each finding: the input or state, and the wrong result it produces
- For a finding of a rule check, write the reason instead: the rule it breaks, as the rule
  file and its heading, or as the Design or Architecture criterion. Give one concrete fix and
  rate the finding `important`. The rule checks are [Design](#design),
  [Architecture](#architecture), every standards check, and every check whose `Check` is an
  instruction file or finds instruction files
- Give a design flaw, such as a wrong domain type, the same weight as a security issue, even when
  the behavior is correct. Do not drop it as "only style". Why: the right design removes many
  security issues by construction and keeps later code from getting worse
- Drop a finding with no scenario or reason. Drop a finding of a rule check that a second review
  could reverse on equal grounds
- Leave what a formatter or linter owns to [Tools](#tools), and skip problems in unchanged lines the
  change does not make reachable
- Check every rule of an instruction file, also a rule that a linter owns. Two checks of one rule
  are better than none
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
   Scenario: <input or state> -> <wrong result> | Reason: <broken rule, for a rule check only>
   Fix: <proposed change>

Cut: <number of findings over the quick-mode limit>
Not checked: <what you did not read or run>
```

Apply findings only after the user picks them (for example, "fix 1, 3").

### Comment Format

```text
<number>. [blocking | important | minor] [<local skill, if any>] <problem>
Scenario: <input or state> -> <wrong result> | Reason: <broken rule, for a rule check only>
Fix: <proposed change>
```

The number matches the finding in the full report.
