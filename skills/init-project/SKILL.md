---
name: init-project
description: >-
    You should use this skill when:
    asked to set up a project for agents or to update its project instructions file,
    asked to record the issue tracker or the task ID format of a project,
    asked to record the workflow of a project: the steps of work on a task,
    asked to record the build, test, format, and lint commands of a project,
    asked to record the CI of a project: its pipelines and the checks a merge needs,
    asked to record the folders of the instructions, skills, and plugins that a project uses,
    asked to record the project map: the important paths of a project and what lives there,
    asked to build or update a glossary, dictionary, or ubiquitous language of a project,
    asked to collect the terms a team uses from its issue tracker, docs, and code,
    asked which word the team uses for a domain concept
argument-hint: Optional part, such as the tracker, the workflow, the commands, the CI, the harness folders, the project map, or the glossary, and an area
---

# Init project

Write the facts about a project that agents otherwise search for in every chat into one file,
`<name>-project.instructions.md`, where `<name>` is the project name. A project can span
several repositories, so take the name and the list of its repositories from the user. The file has
`applyTo: '**/*'`, so it is in the context of every chat. Each part of the skill writes one
section of the file. The glossary part collects the domain terms of the project from its issue
tracker, docs, and code, and writes them to the section `## Glossary` with one canonical word
per concept. When the user asks for one part only, run that part.

## Place of the file

Before the first write, ask the user where the file goes, with the project first:

- The project: `.github/instructions/`, shared with the team through the repository
- The user space: `~/.copilot/instructions/`, for a team that keeps agent files out of the
  repository. Warn the user that this file loads in every workspace and costs context there,
  because `applyTo` is relative to the workspace root and cannot name one project. Write the
  line `Apply this file only in the repositories <list>.` right after the title

When the file exists, update the sections of the parts that run and keep the other sections.

## Task tracker part

Write down where the tasks of the project live, so that other skills read the section
`## Task tracker` instead of searching for the tracker in every chat.

1. Find the issue tracker from the git remote, config files, links in the README and in recent
   commit messages, and the available tools
2. Find the tool that reaches the tracker: a Model Context Protocol (MCP) tool, a CLI, or a web
   API. Read one recent task with it to confirm that it works. If no tool reaches the tracker,
   write the tracker without a tool and say so in the section
3. Find the task ID format from the IDs of recent tasks, and how a branch name holds the ID from
   the names of recent branches
4. Find the parts that every issue must have, such as acceptance criteria, from the issue
   templates and the bodies of recent tasks
5. Ask the user to confirm the tracker, the tool, the ID format, and the required parts of an
   issue in one batch. When the project has several trackers or ID formats, ask which part of
   the project uses each one
6. Write the section `## Task tracker` by the
   [project.instructions.md.template](assets/project.instructions.md.template): the tracker
   with a link, the tool, the ID format, one branch name example with an ID, and the required
   parts of an issue

## Task workflow part

Write down the steps of work on a task in their order, so that other skills read the section
`## Task workflow` instead of guessing the process of the project. The section holds no time:
skills that plan time estimate each task when they run.

1. Take the tracker and its tool from the section `## Task tracker`. Without the section, run
   the task tracker part first
2. Find the steps and their order from the statuses of tasks, the columns of the boards, and the
   status history of recent closed tasks
3. Note for each step what happens in it and when it ends
4. Ask the user about each step and comment that the tracker does not show, in one batch. Use no
   default steps
5. Write the section `## Task workflow` by the
   [project.instructions.md.template](assets/project.instructions.md.template): the steps in
   order, each with its comment

## Commands part

Write down the commands that build, test, format, and lint the project, so that the review tools
check, Verifier, and Reviewer read the section `## Commands` instead of searching the configs and
the CI in every chat.

1. Find the commands in `.vscode/tasks.json` first, then in the build and package configs, such
   as `CMakePresets.json`, the scripts of `package.json`, `pyproject.toml`, or a `Makefile`, then
   in the CI config, the README, and the contributing docs. For format and lint, find the check
   mode that changes no files, and the fix mode when the tool has one
2. Run each command once to confirm that it works. Run a VS Code task with the task tool. Run
   format and lint in check mode only. When a command fails for a reason other than a finding in
   the code, such as a missing tool or a wrong path, note the error
3. Ask the user in one batch to confirm the commands, to give the ones not found, and to fix the
   ones that failed
4. Write the section `## Commands` by the
   [project.instructions.md.template](assets/project.instructions.md.template): one line per
   command, with the directory it runs from when that is not the repository root. When a command
   is a task in `.vscode/tasks.json`, write its label as `task: <label>` instead of the console
   command, so that agents run the same task as the team. Write `none` for a command the project
   does not have. When the project has several repositories, put the commands of each under a
   `###` heading named after the repository

## CI part

Write down the CI system, its pipelines, and the checks that gate a merge. An agent that follows
a pull request then reads the section `## CI` instead of searching for them in every chat.

1. Find the CI system and its pipelines in the config files of each repository. Note the trigger
   of each pipeline: push, pull request, or schedule
2. Find the tool that reads the runs and their logs: an MCP tool, a CLI, or a web API. Read one
   recent run and its log with it to confirm that it works. If no tool reaches the CI, write the
   section without a tool and say so in it
3. Find the checks that must pass before a merge in the branch protection settings of the code
   host. The CI config shows which checks run, not which of them block a merge. If the settings
   are not readable, ask the user in step 5
4. Find how to rerun a failed job with the tool. Rerun no job to test it, because a job can
   deploy or publish
5. Ask the user in one batch to confirm the pipelines, the required checks, and the rerun, and to
   give what you did not find
6. Write the section `## CI` by the
   [project.instructions.md.template](assets/project.instructions.md.template). Write `none` for
   the required checks when no check blocks a merge. When the project has no CI, write only the
   line `No CI`. When the repositories have different pipelines, put those of each under a `###`
   heading named after the repository

## Harness folders part

Write down the folders that hold the instructions, the skills, and the plugins, and the paths of
the `tasks.json` files. Agents and the `review` skill start their search in these places.

1. Find the folders with `*.instructions.md` files, the folders with skills, and
   `.vscode/tasks.json` in each repository of the project
2. When the project instructions file is in the user space, also find the user's folders of
   instructions, skills, and installed plugins, most often under `~/.copilot`, and the
   `tasks.json` of the VS Code user profile. When the project and the user each have a
   `tasks.json`, write both. In a file shared with the team, write only the project paths,
   because the user paths differ between systems
3. Keep only the paths that exist and hold such files. Take the exact folder, such as
   `~/.copilot/skills/`, not its parent `~/.copilot/`
4. Ask the user to confirm the paths in one batch
5. Write the section `## Harness folders` by the
   [project.instructions.md.template](assets/project.instructions.md.template). Leave out a line
   with no path. Do not list the instruction files, the skills, or the plugins themselves: such a
   list drifts from the folder when a file is added, renamed, or deleted

## Project map part

Write down the important paths of the project, so that agents read the section `## Project map`
instead of exploring the directory tree in every chat.

1. Find the paths in the README, the build and package configs, and the top-level tree of each
   repository: the main modules, the tests, the docs, the build and deploy configs, and the
   generated or vendored code that agents must not edit
2. Keep folders. Keep a single file only when it is an entry point, such as `src/main.cpp`. The
   section is in the context of every chat, and a list of files or a full tree drifts from the
   repository
3. Leave out a path whose name already says everything, and the paths in the section
   `## Harness folders`
4. Ask the user in one batch to confirm the paths and to add the ones that matter but do not show
   in the tree
5. Write the section `## Project map` by the
   [project.instructions.md.template](assets/project.instructions.md.template). When the project
   has several repositories, put the paths of each under a `###` heading named after the
   repository

## Glossary part

### Inputs

- An optional area or bounded context. Without it, cover the whole project
- An existing section `## Glossary`: update it and keep its decisions unless a source
  contradicts them
- An existing `GLOSSARY.md`: take its terms and decisions into the section, then ask the user
  whether to delete it
- Access to the issue tracker through the tool in the section `## Task tracker`, or an export
  from the user

One run reads one batch of the tracker and fits in a few minutes. Run the skill again to read
the next batch.

### Source priority

1. Issue tracker: issue titles, descriptions, and comments, pull request descriptions, and
   review comments. Here the team writes to each other, so these are the words the team uses
2. Docs: README, `docs/`, wiki, architecture decision records (ADRs), onboarding notes
3. Code: names of modules, types, functions, enum values, config keys, and API routes. Code
   shows what exists. Its names can be older than a rename and can contain implementation words

The canonical term for a concept comes from the highest source that names it. Within one source,
take the word used more often in the last year. Put the other words under `_Avoid_`, and the code
identifier under `_Code_` when it differs from the term.

### Procedure

1. Take the tracker and its tool from the section `## Task tracker`. Without the section, run
   the task tracker part first. If no tool reaches the tracker, ask the user for an export. Run
   without the tracker only if the user agrees
2. Read the tracker comment at the end of the section `## Glossary` to find the items that
   earlier runs read. Read 30 issues and pull requests with comments. Take items newer than the
   read range first, then continue back in time. Without the comment, start from the newest item
3. Note each candidate term with the words used for it and one link. A candidate is a domain
   noun, verb, or state that an outsider would not understand. A common word that the team uses
   in a narrower sense is also a candidate
4. Search the docs, then the code, for the words of each candidate. On the first run, also read
   the README and the top-level module names, and add concepts that appear only there
5. Drop general programming terms such as timeout, retry, or DTO. Drop words seen only once in
   all sources
6. Group the words into concepts and pick each canonical term by the source priority
7. Collect the open cases. An open case is a tie between words, one word for two concepts, or a
   meaning in docs or code that contradicts the tracker. Ask the user about all of them in one
   batch. Put the recommended option first
8. Write the section `## Glossary` by the
   [project.instructions.md.template](assets/project.instructions.md.template). Put the terms of
   an area with its own words under a `###` heading named after the area
9. Update the tracker comment with the range of items read so far

### Glossary rules

- Define what the concept is, in one or two sentences, without implementation details
- Write terms in the language the team uses in the tracker, spelled as the team spells them
- If several terms form a cluster, group them under a `###` heading. Otherwise, keep a flat list
- Put cases the user left open under `### Flagged ambiguities`
- Change no code. Report code identifiers that differ from their term as rename candidates

## Output Format

Report in chat:

1. Path of the written file
2. A table of the added and changed terms: term, words under `_Avoid_`, and the sources that use
   it (tracker, docs, code)
3. Rename candidates: code identifiers that differ from their canonical term
4. Sources not read: docs and directories skipped, and the next tracker batch
