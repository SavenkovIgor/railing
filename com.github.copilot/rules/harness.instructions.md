---
name: Harness Requirements
applyTo: '**/{AGENTS.md,SKILL.md,*.instructions.md,*.agent.md}'
---

# Harness requirements

Rules for the harness, the AI context files: `AGENTS.md`, skills, instruction files, and agents.

## Where a new rule lives

Put a rule in the narrowest place that always loads it. A rule that applies to files by glob goes in an instruction file. A procedure that runs on demand goes in a skill. A rule that needs its own context or tool limits goes in an agent. When a program can check the rule, write the check (a task, a linter, a hook) instead of prose.

Why: a rule in a wider place than it needs costs context on every task. A rule in a skill loads only when someone invokes it.

## Where a duplicated rule stays

Each rule lives in one file. Another file that needs the rule refers to that file as a whole. Agents often copy, summarize, or cite single rules of the other file, by text or by ID. Remove such a copy and keep the reference.

When the same rule appears in an instruction file and in a skill, keep it in the instruction. By default, remove it from the skill.

Why: a copied or cited rule drifts from its source. A reader who follows a link to one rule skips the rest of that file. An instruction applies by default through `applyTo`, while a skill applies only when someone invokes it.

## Phrasing of requirements

State each requirement positively: say what to do. Add a prohibition ("not here, not there") only for a mistake seen in practice. A prohibition carries no ✘/✔ example unless the user asks for one.

A rule that states a widely known convention, such as a markdown task list, carries no ✘/✔ example and no `Why:` line.

✘ `Tick a done step: - [x] 1. Text`, then a ✘/✔ pair of ticked steps and a `Why:` line
✔ `Tick a done step: - [x] 1. Text`

When an edit replaces one option with another, write only the new option. Agents tend to keep the old option as a contrast. The reader of the new text never saw the old option. An old version of the text does not show a mistake in practice.

✘ `Find longer lines with the IDE text search tool, not with awk in the console`
✔ `Find longer lines with the IDE text search tool`

Why: a prohibition for an error that never happens costs tokens and clutters the context of both the model and the human reader. Break the rule when a mistake is costly and likely enough to justify the extra line.
