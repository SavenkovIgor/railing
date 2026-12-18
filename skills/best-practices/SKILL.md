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

Each row of the table is one check: a reference and the targets it applies to. Select only the
checks that match the target:

| Reference                                                    | When it applies                                                                         |
|---                                                           |---                                                                                      |
| [agent](references/agent.md)                                 | `*.agent.md` files                                                                      |
| [chromium](references/chromium.md)                           | C++ files that include Chromium headers: `base/`, `content/`, `chrome/`, `components/`  |
| [cicd](references/cicd.md)                                   | `.github/workflows/`, `.gitlab-ci.yml`, pipeline configs, build scripts, lock files     |
| [cmake](references/cmake.md)                                 | `CMakeLists.txt`, `*.cmake` files; build configuration and dependency management        |
| [cpp](references/cpp.md)                                     | C++ files: `*.{cpp,hpp,cppm,ipp,h,cc,C,H,c++,h++}`; file and directory naming          |
| [devops](references/devops.md)                               | `*.tf`, `ansible*.yml`, provisioning and configuration management files                 |
| [docker](references/docker.md)                               | `Dockerfile*`, `*.dockerfile`, `docker-compose*.yml`, `compose*.yml`                    |
| [docs](references/docs.md)                                   | Documentation `*.md` files (README, guides, wikis), except `notes/**/*.md`              |
| [engineering-standards](references/engineering-standards.md) | Only when published standards (RFC, OWASP, ISO, style guides) are relevant or requested |
| [instructions](references/instructions.md)                   | `*.instructions.md` files                                                               |
| [python](references/python.md)                               | Any `*.py` file                                                                         |
| [skill](references/skill.md)                                 | `SKILL.md` files                                                                        |
| [system-design](references/system-design.md)                 | Design specs and proposals for a new system or a change to a system                     |
| [vscode-tasks](references/vscode-tasks.md)                   | `.vscode/tasks.json`, `*.code-workspace` files with a `tasks` section                   |
| [report](/skills/report/SKILL.md)                            | Report files matching `notes/**/*.overview.md`                                          |

One target can match several checks.

### 3. Run each check

The Runner of each check is a sub-agent. If step 2 selects only one check, the Runner is the main
agent: start no sub-agent and run the check yourself as described below. A single sub-agent runs
nothing in parallel and only adds its start-up time.

For each selected check, launch a sub-agent and pass it exactly four things:

1. The target - full path and content
2. The reference file - full path of the file linked in the table above
3. The output format - the exact template defined in the "Output Format" section below
4. The dependency files - full paths of the files in "DependsOn" whose parenthetical names this reference. Pass none if no entry names it

Run the sub-agents in parallel. Instruct each sub-agent to:

1. Read the target, the reference file, and the dependency files.
2. Validate the target against every criterion of the reference and of the dependency files as a whole.
3. Return the findings in the given output format.

### 4. Aggregate and report

Collect all sub-agent responses. The final report keeps the structure of the "Output Format" section (`Verdict`, `Findings`, `Priority Actions`), with one block per target. Instead of a reference name, the block heading names the target.

- Findings: list them by severity, blocking first. If several sub-agents report the same finding, merge them into one finding with the highest severity among them. Replace the single reference name with a `References:` line that names every reference that reported the finding.
- Verdict: one or two sentences that cover all checks of the target.
- Priority Actions: the 2-3 most important changes across all checks.

The run is done when every selected check has a returned response and every finding from those responses is either listed or merged into a listed finding. If a sub-agent returned no response, start it once more. If it again returns none, list its check under `Not checked` at the end of the report.

## Output Format

Rate each finding by who acts on it:

- `blocking`: no local fix exists. The approach needs a redesign, or the change is dropped. The user decides, and `run` does not apply it.
- `important`: a local fix in the same pull request. `run` applies it.
- `minor`: the fix can wait. `run` does not apply it.

All sub-agents must return their findings in this structure:

```text
## [Reference Name] Validation

### Verdict
One or two sentences: overall verdict for this target against this reference.

### Findings
For each finding:
- **[severity: blocking | important | minor]** [path:line, or "n/a"] - [Rule or principle violated]
  - Found: [the problematic fragment or pattern]
  - Fix: [the corrected version or recommended action]

### Priority Actions
Numbered list of the 2-3 most important changes, in order of impact.
```
