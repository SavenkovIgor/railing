---
name: Harness Requirements
applyTo: '**/{AGENTS.md,SKILL.md,*.instructions.md,*.agent.md}'
---

# Harness requirements

Rules for the harness, the AI context files: `AGENTS.md`, skills, instruction files, and agents.

## Where a rule lives

Put each rule in one place: the first item of this list that fits it.

1. If a compiler flag, a linter, a formatter, or a hook can enforce the rule, put it in the tool. Add at most one line on it to the instruction file.
2. If the rule changes what the writer writes and a later fix is expensive, put it in the instruction file whose `applyTo` covers the file.
3. If the rule is a procedure that runs on demand, put it in a skill.
4. If the rule needs its own context or tool limits, put it in an agent.
5. If only a check of a change needs the rule and the diff alone shows its failure scenario, put it in a quick-mode check of the `review` skill.
6. If only a check of a change needs the rule and a violation has a failure scenario, put it in a full-mode check of the `review` skill.
7. If only a check of a ready file needs the rule, as in a rare domain or a published standard, put it in a reference of the `best-practices` skill.

A `best-practices` reference holds only what the instruction file for the same files lacks.

Another file that needs a rule refers to the file of the rule as a whole. Agents often copy, summarize, or cite single rules of the other file, by text or by ID. Remove such a copy and keep the reference.

Why: a rule in the context of the writer costs tokens on every edit. A rule in `review` or `best-practices` loads only for a check. A copied rule drifts from its source.

## Phrasing of requirements

State each requirement positively: say what to do. Add a prohibition ("not here, not there") only for a mistake seen in practice. A prohibition carries no ✘/✔ example unless the user asks for one.

When an edit replaces one option with another, write only the new option. Agents tend to keep the old option as a contrast. The reader of the new text never saw the old option. An old version of the text does not show a mistake in practice.

✘ `Find longer lines with the IDE text search tool, not with awk in the console`
✔ `Find longer lines with the IDE text search tool`

Why: a prohibition for an error that never happens costs tokens and clutters the context of both the model and the human reader. Break the rule when a mistake is costly and likely enough to justify the extra line.

Phrase a rule of an instruction file as an action of the writer.

✘ `Check that the successful path is obvious`
✔ `Make the successful path the obvious one`
