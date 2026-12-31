---
name: Notes Requirements
applyTo: 'notes/**/*.md'
---

# Notes requirements

Universal rules for agent-written notes in `notes/`: reports, plans, and other working records of a task.
A kind can add its own rules in a separate file.
Every rule is a pass/fail check. Reviews cite rules by ID.

## File naming

- N1 The path is `notes/<task_id>/<slug>.<kind>.md`. The main plan of a task takes the path
  `notes/<task_id>/plan.md`. A plan of a side topic takes `<slug>.plan.md` next to it.
  The research note of a task takes the path `notes/<task_id>/research.md`
- N2 `<task_id>` is the task identifier in the format of the project, such as the
  issue ID as written in the tracker. Take it from the request or the branch
  name. If neither gives one, ask
- N3 `<slug>` is lowercase kebab-case, 2-5 words naming the content of the file
- N4 `<kind>` is `plan` or `research`

## Language

- L1 Write in the language of the request (Russian or English).
  Keep code identifiers and established English technical terms as is
