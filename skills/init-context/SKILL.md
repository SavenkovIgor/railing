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
a short summary. The skill changes nothing in the tracker or in the repository.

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
4. Give the summary in the chat, in the language of the request

## Output Format

- Task: the ID, the title, the status, and a link
- Goal: what the task must achieve, in 1-3 lines
- Requirements and constraints from the task and its documents
- Open questions: contradictions between the sources, and gaps
- Sources: each read document with a link, and each unread document with the reason
