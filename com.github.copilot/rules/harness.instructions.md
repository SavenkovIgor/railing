---
name: Harness Requirements
applyTo: '**/{AGENTS.md,SKILL.md,*.instructions.md,*.agent.md}'
---

# Harness requirements

Rules for the harness, the AI context files: `AGENTS.md`, skills, instruction files, and agents.

## Where a rule lives

Each rule lives in one place: the first row of the table that fits it.

| The rule                                                                         | Place                                                  |
|----------------------------------------------------------------------------------|--------------------------------------------------------|
| A compiler flag, a linter, a formatter, or a hook can enforce it                 | The tool, and one line in the instruction file at most |
| It changes what the writer writes, and a later fix is expensive                  | The instruction file whose `applyTo` covers the file   |
| It needs its own context or tool limits                                          | An agent                                               |
| It is a procedure that runs on demand                                            | A skill                                                |
| Only a check of a change needs it, and the diff alone shows its failure scenario | A quick-mode check of the `review` skill               |
| Only a check of a change needs it, and a violation has a failure scenario        | A full-mode check of the `review` skill                |
| Only a check of a ready file needs it: a rare domain or a published standard     | A reference of the `best-practices` skill              |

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
