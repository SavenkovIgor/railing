# Agent guide for this repository

## Scopes of instructions

Instruction files nest by `applyTo`. Any two scopes either do not overlap, or one contains the other, so the scopes form one tree. One scope can hold several files on different topics. Files in the same scope are siblings.

The list starts at the root. Each scope lists its files, then the scopes inside it:

- `**/*`
  - [global.instructions.md](/com.github.copilot/rules/global.instructions.md) - how the agent works and answers on any task
  - [issues.instructions.md](/com.github.copilot/rules/issues.instructions.md) - scope of one issue in any tracker
  - [system-layout.instructions.md](/com.github.copilot/rules/system-layout.instructions.md) - default places of skills, instructions, and plugins on the user's system
  - `**/*.md`
    - [markdown.instructions.md](/com.github.copilot/rules/markdown.instructions.md) - checks (`MD*`) on the form of any markdown file
    - [prose.instructions.md](/com.github.copilot/rules/prose.instructions.md) - how the text reads
    - `**/{AGENTS.md,SKILL.md,*.instructions.md,*.agent.md}`
      - [harness.instructions.md](/com.github.copilot/rules/harness.instructions.md) - where a rule of an AI context file lives
    - `notes/**/*.md`
      - [notes.instructions.md](/com.github.copilot/rules/notes.instructions.md) - path, task ID, and language of any note in `notes/`
      - `notes/**/*.overview.md`
        - [reports.instructions.md](/com.github.copilot/rules/reports.instructions.md) - content checks for notes about existing code
        - [reports-overview.instructions.md](/com.github.copilot/rules/reports-overview.instructions.md) - structure of an overview report
      - `notes/**/*.plan.md`
        - [plans.instructions.md](/com.github.copilot/rules/plans.instructions.md) - how a plan changes
  - `**/*.{h,hpp,cc,cpp,cppm,ipp,py,js,ts}`
    - [code.instructions.md](/com.github.copilot/rules/code.instructions.md) - coding principles for any language
    - `**/*.{cpp,hpp,cppm,ipp,h,cc}`
      - [code-cpp.instructions.md](/com.github.copilot/rules/code-cpp.instructions.md) - coding style in C++
    - `**/*.py`
      - [code-python.instructions.md](/com.github.copilot/rules/code-python.instructions.md) - coding style in Python

Nesting is a required property of this tree. A new instruction file joins the scope equal to its own. If no such scope exists, the file opens a new scope inside the narrowest scope that contains its own. A file whose scope partly overlaps another scope breaks the nesting.

A wider scope holds the shared base. A file holds only what differs from the files whose scope contains its own, or what adds to them. It does not restate their rules. An example in the language of the file can show how a rule of a wider scope looks there.

Why: `applyTo` already gives the reader of a file every file whose scope contains its own, so the file needs only the difference.

## How rule files refer to each other

There are three kinds of dependencies. Each has its own place:

- Inside a skill, between its own files: described by the skill standard, not by this guide.
- Between instruction files: given by the nesting of `applyTo`, with no links.
- Between different skills, or from a skill to an instruction file: listed in the `## DependsOn` section. Only this kind goes there.

Rules for links:

- An instruction file never links to another instruction file or to a skill. `applyTo` nesting already applies every file whose scope contains its own, and the editor does this on its own. Rely on that behavior.
- A skill links once to every instruction file and skill it depends on. The links go in a `## DependsOn` section directly after the goal paragraph. A skill applies each linked file as a whole.
- In a routing table, a skill picks one target by the input. A link in such a table is not a dependency and stays where it is.
- Files must not form circular links. If A links to B, B must not link back to A, directly or through a chain of other files.
- A file never copies, summarizes, or cites single rules of another file, by text or by ID. It also never links to that file later in the document.

Why: a copied or cited rule drifts from its source. A reader who follows a link to one rule skips the rest of that file. An instruction attaches by `applyTo` on its own, while a skill runs only when someone invokes it. So an instruction that depends on a skill depends on something that is not always loaded. A skill can run before the file it works on is in the context, and then `applyTo` has not attached anything yet. There, a link costs less than a missing rule.

## Where a new rule lives

Put a rule in the narrowest place that always loads it. A rule that applies to files by glob goes in an instruction file. A procedure that runs on demand goes in a skill. A rule that needs its own context or tool limits goes in an agent. When a program can check the rule, write the check (a task, a linter, a hook) instead of prose.

Why: a rule in a wider place than it needs costs context on every task. A rule in a skill loads only when someone invokes it.

## Link paths

Two cases are specific to this plugin:

- A skill that links to another skill or to a plugin file with a leading `/` works only inside this plugin. It is not standalone.
- A path in a manifest or `mcp.json` starts with `./` from the plugin root, as the Agent Plugins specification requires.
  ✔ `./skills/`
  ✘ `skills/`

Why: a leading `/` resolves from the repository root on GitHub and from the workspace root in VS Code. No specification defines how each agent reads it, and nobody has verified it yet.

## Checking links

To check a link, look at the file system inside the repository. The target file must exist at the written path. An anchor must match a heading in that file. Do this by hand, with file listing and reading tools.

- Do not write a script, a tool, or a CI step for it.
- Do not check external URLs. Assume they work.

Why: a link check is a quick look, not a project. A script grows a list of exceptions and costs more to maintain than the broken links it finds.

## Editing skills and this guide

This rule covers every `SKILL.md`, every markdown file inside a skill directory, and this `AGENTS.md`. After you edit such a file, check it against [markdown.instructions.md](/com.github.copilot/rules/markdown.instructions.md) and [prose.instructions.md](/com.github.copilot/rules/prose.instructions.md), each as a whole. Do this before the commit, and fix every failure in the same pull request.

Why: the editor attaches these files by `applyTo`. An agent that edits through a shell or a sub-agent can lack them in its context. A failure found in review costs a round trip.

## Phrasing of requirements

State each requirement positively: say what to do. Add a prohibition ("not here, not there") only when LLMs make that mistake in practice. Name the mistake.

When an edit replaces one option with another, write only the new option. Agents tend to keep the old option as a contrast. The reader of the new text never saw the old option. An old version of the text does not show a mistake in practice.

✘ `Find longer lines with the IDE text search tool, not with awk in the console`
✔ `Find longer lines with the IDE text search tool`

Why: a prohibition for an error that never happens costs tokens and clutters the context of both the model and the human reader. Break the rule when a mistake is costly and likely enough to justify the extra line.

## Naming platforms

When you add or edit text in a skill or an instruction file, describe a platform by its role: the code host, the issue tracker, the CI system. Name a specific platform only in two cases:

- VS Code and the Copilot harness, the targets of this plugin.
- An agent does the task worse without the name. Name the mistake.

Why: the agent finds the platform of the project from the context. A named platform makes a rule read as specific to that platform, and the agent copies its formats into other platforms.

## Pull request workflow

In every pull request to this repository, the first commit contains only the version bump in [plugin.json](/plugin.json). Make all other changes in later commits.

Why: the bump then does not depend on the rest of the change, and a reviewer sees the new version at once.

When the session fixes one issue, push the branch and open its pull request without asking the user. When it fixes more than one, ask the user before you open a pull request.

Why: an issue in this repository is small enough for one pull request, so opening it is not a separate decision. The user reviews the change in the pull request.

## Size of an issue, a commit, and a pull request

Keep the body of an issue within 50 lines. Plan each commit to change at most 50 lines and each pull request at most 200 lines. Count added plus removed lines in the diff, without the version bump. When a draft issue, a planned pull request, or a pull request in progress goes over a limit, suggest a split to the user. Each part of a split pull request becomes its own issue with its own pull request.

A commit or a pull request that only moves or deletes text can go over its limit. If you split a move, the rule stays in two places, or in none, between the two merges.

Ask the user for at most two decisions in one issue, with the recommended option first. When an issue needs more decisions, split it.

Why: the user works in slots of one or two minutes. In one slot, the user makes one or two decisions and reviews one commit. A change in this repository edits rules in prose, not logic, and a reviewer reads each changed line as a rule. A commit of one topic fits one slot. A pull request of up to four such commits stays reviewable commit by commit.

## Closing issues from a pull request

Add a closing line to the pull request description only for a GitHub issue that the user gives in the conversation. An issue that you pick from the tracker at the user's request counts as given. Put the line on its own, outside any list or quote:

```text
Closes #123
```

For several issues, write one closing line per issue, each with its own keyword.

Why: GitHub closes an issue on its own only when two conditions hold. The pull request merges into the default branch, and a closing keyword in the description links the two.
