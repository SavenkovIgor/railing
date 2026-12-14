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

- "A helpful skill for..." - too vague, won't trigger on real queries
- No trigger phrases - model cannot infer when to load
- Longer than 1024 characters - will be truncated

Patterns to follow:

- Keep it short and actionable: it is shown in skill lists and used for matching,
  not for documentation
- description should start with phrase `You should use this skill when...` followed by specific
  trigger conditions
- Prefer this frontmatter formatting for description:

```markdown
description: >-
    You should use this skill when:
    [trigger condition 1],
    [trigger condition 2],
```

It should be formatted with `>-\n` to preserve newlines and keep 100 column width

## Body Structure

Structure of the body, in this order:

- The first paragraph after the title states the goal in one or two sentences
- `## DependsOn`, if the skill depends on other files
- `## Inputs` (optional): what the skill needs from the user or the context, when listing it
  makes the run simpler
- `## Procedure`: the steps, if the skill has steps
- `## Output Format`: the structure of the output; define it if a person or another tool reads
  it in a fixed form

**NEVER include a `## When to Use` section (or equivalent).**

Why:

- The decision to load a skill is made solely from `description` (gradual context disclosure)
- By the time the body is loaded into context, the skill has already been selected - trigger
  conditions are irrelevant
- Any content that belongs in `## When to Use` already belongs in `description`
- Including it wastes context tokens and creates maintenance drift between the two

If trigger conditions are not fully expressed in `description`, fix `description` - do not add
a body section.

## Scripts

- Move a step to `scripts/` only when the environment that runs it is known; this is rare,
  since a skill cannot assume a runtime or tools
- A script replaces its step in `SKILL.md` and does not duplicate it
- Default script format: Python with inline script metadata (PEP 723), a `# /// script` comment
  block that declares `requires-python` and `dependencies`, run by `uv run`; this is a default,
  not the best choice for every project
