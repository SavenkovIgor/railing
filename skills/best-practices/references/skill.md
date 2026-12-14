# SKILL.md Best Practices

First read the [skill best practices](https://agentskills.io/skill-creation/best-practices).

## General Principles

- Keep lines within 100 characters. Find longer lines with the IDE text search tool:
  run it on the checked file with the regex `^.{101,}`. Each match is a line over the limit.
- Avoid long paragraphs. Break up content with lists, tables, and formatting
- Include only content that needs the reasoning or understanding of the model
- Write paths to skill resources and links to files of the same skill from the skill root,
  without `./`, such as `scripts/foo.sh`
  - ✔ `[docs.md](references/docs.md)`
  - ✘ `[docs.md](./references/docs.md)`
- Move supporting material to `references/` or `assets/` if needed
- Move a template longer than 10 lines to `assets/` and link it from `SKILL.md`
- Aim for a `SKILL.md` under 50 lines. Compress, cut, or split a `SKILL.md` over 250 lines:
  move content to `references/` or `assets/`
- Move the rules of one use case to its own file in `references/` only when all of these hold:
  - `SKILL.md` exceeds 250 lines
  - the use case is separate, so most runs do not need its rules
  - the rules of that use case take more than 30% of `SKILL.md`
- Rules of a use case that take a few paragraphs stay in `SKILL.md`: a separate file adds
  indirection and saves nothing
- State next to each link to a file in `references/` when to read it
- End bullet items, the lines that start with `-`, without a period

## Frontmatter

- `name` must match the folder name exactly, in lowercase letters, digits, and hyphens
- `description` is required and brief

`argument-hint` is allowed when the skill accepts arguments. Keep it within 7 words.

Add no other fields, such as `user-invocable`. Vendors support them unevenly, and they add little.

### Description

Anti-patterns:

- "A helpful skill for..." - too vague to match real requests
- No trigger phrases - the model cannot tell when to load the skill
- Longer than 1024 characters - the harness truncates it

Patterns to follow:

- Keep it short: skill lists show it, and the model matches requests against it.
  It is not documentation
- Start `description` with the phrase `You should use this skill when...`, then give specific
  trigger conditions
- Prefer this format for `description`:

```markdown
description: >-
    You should use this skill when:
    [trigger condition 1],
    [trigger condition 2],
```

Write the value as a `>-` block, so that you can break it into lines within 100 columns

## Body Structure

Put the sections of the body in this order:

- The first paragraph after the title states the goal in one or two sentences
- `## DependsOn`, if the skill depends on other files
- `## Inputs` (optional): what the skill needs from the user or the context, when listing it
  makes the run simpler
- `## Procedure`: the steps, if the skill has steps
- `## Output Format`: the structure of the output. Define it if a person or another tool reads
  the output in a fixed form

**NEVER include a `## When to Use` section or its equivalent.**

Why:

- The model decides to load a skill from `description` alone, by gradual disclosure of context
- The body loads only after the model selects the skill, so trigger conditions in the body
  come too late
- The content of `## When to Use` belongs in `description`
- A copy in the body wastes context tokens, and the two copies drift apart

If `description` lacks a trigger condition, add it to `description`, not to the body.

## Scripts

- Move a step to `scripts/` only when you know the environment that runs it. This is rare:
  a skill cannot assume a runtime or tools
- A script replaces its step in `SKILL.md` and does not duplicate it
- Write a script in Python by default, with inline script metadata of PEP 723, and run it with
  `uv run`. Its `# /// script` comment block declares `requires-python` and `dependencies`.
  This default does not suit every project
