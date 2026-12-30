---
name: Tool Instructions
applyTo: '**/*'
---

# Tool instructions

## Manual approvals

Each manual approval lowers the chance that the task completes. Choose every step so that it runs without an approval. When every route needs one, choose the call that the user can check fastest.

Why: the IDE asks the user to approve each complex console command and each tool call on a file outside the workspace. The task stops until the user approves the call.

### Workspace of the task

Before the first step of a task, find where its files are. If most planned reads and edits are outside the open workspace, stop. Offer to open the workspace that holds them. One read of one outside file needs no offer.

Why: in another workspace, every read and edit of the task waits for a manual approval.

### Tooling priority

If a skill covers the task, follow it instead of building your own procedure. The skill decides what to do. The tiers below decide how to run each step, including the steps of a skill.

Use the narrowest tool built for the action. Move to a broader tool only when the narrower one lacks a capability the step needs. Name that capability before the call. The tiers below run from narrowest to broadest:

1. Tasks from `.vscode/tasks.json`. Build, test, lint, and run the project through a defined task, not through the same command in the terminal. Read `.vscode/tasks.json` for the labels. If the task-running tool is not in your tool list, it is usually deferred. Find it with tool search (query: `run VS Code task`). Use the console only when the search finds nothing.
2. Dedicated tools. Use IDE tools for search, file reads, edits, diagnostics, and test runs. Use a web fetch tool for pages and an MCP tool for the code host and the issue tracker.
3. Console. Use `run_in_terminal` as a last resort.

✘ `curl` to read a page, `sed -i` to edit a file
✔ the web fetch tool, the edit tool

Why: a broader tool costs the user more review. A task is checked in advance, and a dedicated tool call shows its effect at a glance. A console command has to be read and understood before the user can approve it.

#### Console calls

Expect the user to stop any console call that is not obvious at a glance.

- Write one short command per call, with well-known tools and common flags, in every shell, PowerShell included. Do not join commands with pipes, `&&`, `;`, or line breaks.

  ✘ `git add plugin.json && git commit -m "..." && git rebase --continue`
  ✔ three separate calls: `git add plugin.json`, `git commit -m "..."`, `git rebase --continue`

  ✘ `Set-Location build; cmake --build . | Select-String error`
  ✔ one call: `cmake --build build`, then read its output

  Why: auto-approve rules let simple commands, such as `git status`, run without an approval. When a joined command misses these rules, the user gets an approval request for a long chain that they cannot read. The user treats commands joined with `&&`, or with `;` in PowerShell, as a clear abuse of trust and rejects the whole task.

- If the user interrupts a console call, ask what to do next or return to a narrower tool. An interrupt means no, not "try another form".

Run each read-only filesystem operation through its IDE tool:

| Instead of | Use |
|---|---|
| `ls` | `list_dir` |
| `find` | `file_search` with a glob |
| `grep`, `rg` | `grep_search` |
| `cat`, `head`, `tail` | `read_file` |
| `wc` | `read_file`, which reports the total line count |
| `Test-Path`, `Get-ChildItem`, `Get-Command` (is a tool or file present?) | `file_search` with a glob over the known install or output folder |

Use the `Explore` subagent only for a broad search across many files, when one direct call cannot answer the question.

## Artifacts and references

Register at most five items of the conversation with the `add_artifact_or_reference` tool. The tool shows them next to the chat input. When the task has an issue in a tracker, the issue is always one of them. Choose the other items by their importance in the context. Register an item as soon as you create it or it appears in the chat. Pick the kind by what you did with the item:

- `artifact`: a file the user reopens, such as a report in `notes/`, a plan, or an exported result. A pull request or an issue is also an artifact when you create it, change it, or try to fix or unblock it. A comment, a label, or a closing counts as a change.
- `reference`: a pull request, an issue, or a page that you only read. When you later change it or try to fix it, register it again as an artifact.

When a more important item appears, remove the least important registration. Remove a registration when the item is no longer relevant.

Why: the user opens the key items in one click and does not search the conversation for a link. A list of five items is still quick to scan.

## VS Code editor comments

An editor comment is a thread that VS Code anchors to a range of a file. It is not part of the file text, and it does not live on the code host or in the issue tracker. Handle editor comments with these tools:

- `addComment({ resourceUri, range, text })` adds a comment on a range. Lines and columns count from 1.
- `replyToComment({ commentId, text })` replies in a thread.
- `listComments({ includeResolved? })` lists the comments of the session.
- `resolveComments({ commentIds, resolved? })` resolves threads. `resolved: false` reopens them.
- `deleteComments({ commentIds })` deletes comments.
- `viewUnreviewedComments()` lists the unreviewed comments of a pull request or a code review.

No tool edits a comment. To change one, delete it and add a new one.

## Efficiency

Each request sends the whole conversation again. A cache makes the repeated part cheaper, but not free. Each step adds one more request, and each large tool output stays in the context for the rest of the task. A long context also lowers the quality of the answers. Cut steps and bulky tool output. Keep the full depth of the work.

- Batch independent lookups (reads, searches, diagnostics) into one round of parallel tool calls. A second round is only for questions the first round's answers raised.
- Some long-running commands send no notification when they complete. Examples are a task that you read with `get_task_output` and a build that you check with `get_errors`. To recheck by hand, use exponential backoff: wait 2s, 4s, 8s, and 16s, then 32s for each later check.
