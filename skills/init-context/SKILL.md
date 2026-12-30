---
name: init-context
description: >-
    You should use this skill when:
    asked to load or collect the context of the current task,
    asked what the current task or branch is about,
    starting work on a branch whose name holds a task ID
argument-hint: "Task ID, or nothing for the current branch"
---

# Init context

Find the current task in the issue tracker, read it and its linked documents, and give the user
a short summary with a time plan for the rest of the task. The skill changes nothing in the
tracker or in the repository.

## DependsOn

- [tools.instructions.md](/com.github.copilot/rules/tools.instructions.md)

## Procedure

1. Find the task ID
   - Take the ID that the user gives
   - Otherwise, take it from the name of the current branch, in the ID format of the tracker,
     such as `PROJ-123` in `feature/PROJ-123-login`
   - If no ID is found, or the branch name holds several, ask the user
2. Read the task with the tools of the tracker: the title, the description, the status,
   the comments, and the parent and blocking tasks
3. Read each document that the task links to, such as a spec, a design doc, an attachment,
   or a pull request
   - Read the documents of the task and of its parent. Do not follow links inside a document
   - When no tool can read a document, record it as unread and go on
4. Register these links next to the chat input, in this order: the task, its main document,
   its open pull requests. If the harness has no tool for it, skip this step
   - The main document is the one that sets the requirements, such as a spec or a design doc
   - Find the pull requests by the links in the task and by the task ID in their titles and
     branch names. Start with the pull request of the current branch
   - If the links exceed the limit of registered items, name the remaining pull requests in
     the summary
5. Plan the time left for the task
   - Take the expected end of the task from the tracker. If the task gives none, ask the user
   - Find the current step from the status of the task, its branch, and its pull request
   - Take the remaining steps from the section `## Task workflow` of the project instructions
     file. Without the section, ask the user for the steps. Use no default steps
   - Estimate a time frame for each remaining step from the state of this task now. Do not use
     stored or default time shares
   - Always reserve a short final block for routine work: open the pull request, send
     notifications, update branches. Keep it even when the time is short
6. Give the summary in the chat, in the language of the request

## Output Format

- Task: the ID, the title, the status, and a link
- Goal: what the task must achieve, in 1-3 lines
- Requirements and constraints from the task and its documents
- Time: the time left until the expected end, the current step, a time frame for each remaining
  step, and the final block for routine work
- Open questions: contradictions between the sources, and gaps
- Sources: each read document with a link, and each unread document with the reason
