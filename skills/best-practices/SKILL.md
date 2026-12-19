---
name: best-practices
description: >-
  Use this skill to check or validate files against best-practice references:
  code, documentation, configuration, and skill files.
argument-hint: "File path(s) to validate"
---

# Best Practices Validation

Validate each target against best-practice references, one check per reference, with parallel
sub-agents.

## DependsOn

- [markdown.instructions.md](/com.github.copilot/rules/markdown.instructions.md) (docs.md)
- [prose.instructions.md](/com.github.copilot/rules/prose.instructions.md) (docs.md)

## Procedure

### 1. Inspect the target

Read each target: a file that the user passes as an argument. Identify its type, purpose, and content domain, so that you know which references apply. Do **not** read the reference files.

### 2. Select checks

Select each check of [Checks](#checks) whose `When` item holds for the target.

One target can match several checks.

### 3. Run each check

The `Runner` item names who runs each check. If step 2 selects only one check, run it yourself
whatever its `Runner`: start no sub-agent and run the check as described below. A single
sub-agent runs nothing in parallel and only adds its start-up time.

For each selected check, start the agent that its `Runner` names, by name, and pass it exactly
four things:

1. The target - full path and content
2. The reference file - full path of the file linked in its `Check` item
3. The output format - the exact template defined in the "Output Format" section below
4. The dependency files - full paths of the files in "DependsOn" whose parenthetical names this reference. Pass none if no entry names it

Run the sub-agents in parallel. Instruct each sub-agent to:

1. Read the target, the reference file, and the dependency files.
2. Validate the target against every criterion of the reference and of the dependency files as a whole.
3. Return the findings in the given output format.

### 4. Aggregate and report

Collect all sub-agent responses. The final report keeps the structure of the "Output Format" section (`Verdict`, `Findings`), with one block per target. Instead of a reference name, the block heading names the target.

- Findings: list them by severity, blocking first. Drop a duplicate and keep the higher severity.
- Verdict: one or two sentences that cover all checks of the target.

The run is done when every selected check has a returned response and every finding from those responses is either listed or dropped as a duplicate of a listed finding. If a sub-agent returned no response, start it once more. If it again returns none, list its check under `Not checked` at the end of the report.

## Checks

Each check is one subsection with three items:

- `When`: the conditions under which the check runs: the target kind, the file types, or an
  explicit request of the user
- `Runner`: who runs the check: the main agent, or the agent whose `tools:` give the access the
  check needs. `Researcher` reads only, and `Reviewer` can also run commands such as a build.
  At most one check has `Runner: Reviewer`, so that no two builds run in parallel in one
  working tree
- `Check`: the reference file of the check

### agent

- When: `*.agent.md` files
- Runner: Researcher
- Check: [agent.md](references/agent.md)

### chromium

- When: C++ files that include Chromium headers: `base/`, `content/`, `chrome/`, `components/`
- Runner: Researcher
- Check: [chromium.md](references/chromium.md)

### cicd

- When: `.github/workflows/`, `.gitlab-ci.yml`, pipeline configs, build scripts, lock files
- Runner: Researcher
- Check: [cicd.md](references/cicd.md)

### cmake

- When: `CMakeLists.txt`, `*.cmake` files; build configuration and dependency management
- Runner: Researcher
- Check: [cmake.md](references/cmake.md)

### cpp

- When: C++ files: `*.{cpp,hpp,cppm,ipp,h,cc,C,H,c++,h++}`; file and directory naming
- Runner: Researcher
- Check: [cpp.md](references/cpp.md)

### devops

- When: `*.tf`, `ansible*.yml`, provisioning and configuration management files
- Runner: Researcher
- Check: [devops.md](references/devops.md)

### docker

- When: `Dockerfile*`, `*.dockerfile`, `docker-compose*.yml`, `compose*.yml`
- Runner: Researcher
- Check: [docker.md](references/docker.md)

### docs

- When: Documentation `*.md` files (README, guides, wikis), except `notes/**/*.md`
- Runner: Researcher
- Check: [docs.md](references/docs.md)

### engineering-standards

- When: Published standards (RFC, OWASP, ISO, style guides) apply to the target, or the user asks
  for them
- Runner: Researcher
- Check: [engineering-standards.md](references/engineering-standards.md)

### instructions

- When: `*.instructions.md` files
- Runner: Researcher
- Check: [instructions.md](references/instructions.md)

### python

- When: Any `*.py` file
- Runner: Researcher
- Check: [python.md](references/python.md)

### skill

- When: `SKILL.md` files
- Runner: Researcher
- Check: [skill.md](references/skill.md)

### system-design

- When: Design specs and proposals for a new system or a change to a system
- Runner: Researcher
- Check: [system-design.md](references/system-design.md)

### vscode-tasks

- When: `.vscode/tasks.json`, `*.code-workspace` files with a `tasks` section
- Runner: Researcher
- Check: [vscode-tasks.md](references/vscode-tasks.md)

### report

- When: Report files matching `notes/**/*.overview.md`
- Runner: Researcher
- Check: [report](/skills/report/SKILL.md)

## Output Format

Rate each finding by who acts on it:

- `blocking`: no local fix exists. The approach needs a redesign, or the change is dropped. The user decides, and `run` does not apply it.
- `important`: a local fix in the same pull request. `run` applies it.
- `minor`: the fix can wait. `run` does not apply it.

Write each finding with the reason: the rule it breaks, as the reference file and its heading,
or as a dependency file and its heading. Give one concrete fix. Drop a finding with no reason.

All sub-agents must return their findings in this structure:

```text
## [Reference Name] Validation

Verdict: <one or two sentences: overall verdict for this target against this reference>

Findings:
1. [blocking | important | minor] <path>:<line> | n/a - <problem>
   Reason: <reference file> > <heading>
   Fix: <proposed change>
```
