---
name: Harness Requirements
applyTo: '**/{AGENTS.md,SKILL.md,*.instructions.md,*.agent.md}'
---

# Harness requirements

Rules for the harness, the AI context files: `AGENTS.md`, skills, instruction files, and agents.

## Where a duplicated rule stays

When the same rule appears in an instruction file and in a skill, keep it in the instruction. By default, remove it from the skill.

Why: an instruction applies by default through `applyTo`, while a skill applies only when someone invokes it.
