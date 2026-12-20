---
name: best-practices
description: >-
  Use this skill to check a file, uncommitted changes, or the current branch against
  best-practice references: code, documentation, configuration, and skill files.
argument-hint: "File path, uncommitted, or branch, and quick or full"
---

# Best Practices Validation

Validate each target against best-practice references, one check per reference, with parallel
sub-agents. Post each finding as a VS Code editor comment on its line and leave every file
unchanged.

## DependsOn

- [tools.instructions.md](/com.github.copilot/rules/tools.instructions.md)

## Inputs

- The target: a file path, uncommitted changes, or the branch
- The mode: `quick` for a check during development, or `full` for a check before a handoff.
  If the user named no mode, ask for it with the dialog tool. Do not pick a mode yourself

## Procedure

1. Pick the target from what the user said
   - A file the user names: check that file as a whole, with no diff
   - Uncommitted changes: check `git diff HEAD` plus untracked files from `git status`
   - The branch: find the default branch with `git symbolic-ref --short refs/remotes/origin/HEAD`,
     which prints `origin/<name>`. If it fails, read the `HEAD branch:` line of
     `git remote show origin`. Then check `git diff origin/<name>...HEAD`
   - If the request fits none of these, ask which one. Do not pick a target yourself
2. Find the intent
   - For a file, the intent is "conforms to the references". Do not ask the user
   - For a change: PR description, linked issue, commit messages, or the user's words. If none
     exists, ask one question. Do not guess the intent
   - In quick mode, do not ask. Write `Intent: not given`
3. Run each check of [Checks](#checks) whose `When` item holds. Do **not** read the reference
   files
   - For each check whose `Runner` names an agent, start that agent by name, all in one round
     of parallel calls. Give each agent the target, the intent, its check, the
     [Findings](#findings) rules, and the [Output Format](#output-format), and tell it to report
     only
   - Run each check with `Runner: main agent` yourself
   - If only one check runs, run it yourself whatever its `Runner`: one sub-agent runs nothing in
     parallel and only adds its start-up time
   - If you cannot start sub-agents, run the checks one by one yourself
4. Merge the results into one report
   - List the findings by severity, blocking first
   - Drop a duplicate and keep the higher severity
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

Each check is one subsection with three items:

- `When`: the conditions under which the check runs. List the modes, then any other condition:
  the target kind, the changed file types, or an explicit request of the user. A condition the
  item does not name holds for every target. A mode that needs its own settings gets a nested
  item under `When`
- `Runner`: who runs the check: the main agent, or the agent whose `tools:` give the access the
  check needs. `Inspector` reads only, and `Verifier` can also run the build and the tests. At
  most one check has `Runner: Verifier`, so that no two builds run in parallel in one working
  tree
- `Check`: the reference file of the check. The runner reads it and the files that it names, and
  checks the target against every criterion of them as a whole

### agent

- When: quick, full; `*.agent.md` files
- Runner: Inspector
- Check: [agent.md](/skills/review/references/agent.md)

### chromium

- When: quick, full; C++ files that include Chromium headers: `base/`, `content/`, `chrome/`,
  `components/`
- Runner: Inspector
- Check: [chromium.md](/skills/review/references/chromium.md)

### cicd

- When: quick, full; `.github/workflows/`, `.gitlab-ci.yml`, pipeline configs, build scripts,
  lock files
- Runner: Inspector
- Check: [cicd.md](/skills/review/references/cicd.md)

### cmake

- When: quick, full; `CMakeLists.txt`, `*.cmake` files; build configuration and dependency
  management
- Runner: Inspector
- Check: [cmake.md](/skills/review/references/cmake.md)

### cpp

- When: quick, full; C++ files: `*.{cpp,hpp,cppm,ipp,h,cc,C,H,c++,h++}`; file and directory naming
- Runner: Inspector
- Check: [cpp.md](/skills/review/references/cpp.md)

### devops

- When: quick, full; `*.tf`, `ansible*.yml`, provisioning and configuration management files
- Runner: Inspector
- Check: [devops.md](/skills/review/references/devops.md)

### docker

- When: quick, full; `Dockerfile*`, `*.dockerfile`, `docker-compose*.yml`, `compose*.yml`
- Runner: Inspector
- Check: [docker.md](/skills/review/references/docker.md)

### docs

- When: quick, full; documentation `*.md` files (README, guides, wikis), except `notes/**/*.md`
- Runner: Inspector
- Check: [docs.md](/skills/review/references/docs.md)

### engineering-standards

- When: quick, full; published standards (RFC, OWASP, ISO, style guides) apply to the target, or
  the user asks for them
- Runner: Inspector
- Check: [engineering-standards.md](/skills/review/references/engineering-standards.md)

### instructions

- When: quick, full; `*.instructions.md` files
- Runner: Inspector
- Check: [instructions.md](/skills/review/references/instructions.md)

### python

- When: quick, full; any `*.py` file
- Runner: Inspector
- Check: [python.md](/skills/review/references/python.md)

### skill

- When: quick, full; `SKILL.md` files
- Runner: Inspector
- Check: [skill.md](/skills/review/references/skill.md)

### system-design

- When: quick, full; design specs and proposals for a new system or a change to a system
- Runner: Inspector
- Check: [system-design.md](/skills/review/references/system-design.md)

### vscode-tasks

- When: quick, full; `.vscode/tasks.json`, `*.code-workspace` files with a `tasks` section
- Runner: Inspector
- Check: [vscode-tasks.md](/skills/review/references/vscode-tasks.md)

## Findings

- Write the reason for each finding: the rule it breaks, as the reference file and its heading,
  or as a file that the reference names and its heading. Give one concrete fix
- Drop a finding with no reason. Drop a finding that a second check could reverse on equal
  grounds
- Skip problems in unchanged lines the change does not make reachable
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

Findings:
1. [blocking | important | minor] <path>:<line> - <problem>
   Reason: <reference file> > <heading>
   Fix: <proposed change>

Cut: <number of findings over the quick-mode limit>
Not checked: <what you did not read or run>
```

Apply findings only after the user picks them (for example, "fix 1, 3").

### Comment Format

```text
<number>. [blocking | important | minor] <problem>
Reason: <reference file> > <heading>
Fix: <proposed change>
```

The number matches the finding in the full report.
