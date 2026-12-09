---
name: Git Instructions
applyTo: '**/*'
---

# Git instructions

## Commits

Each commit covers one topic, such as one section of one file or one kind of change across files. Before the first edit, plan the commits: name the topic and the rough changed lines of each. Commit each topic when it is done.

Why: a reviewer checks one topic at a time. A commit that mixes topics cannot be reviewed, reverted, or cherry-picked by topic.

### Where one topic ends

Split the work into commits by these criteria:

- Put a move, a rename, or a mechanical change, such as a replace across files, in its own commit. Make hand edits in other commits.
- Commit a preparation before the change that needs it.
- Leave the repository consistent after each commit: every link works, each rule lives in one place, and every file tree matches the files.
- A change that a reviewer judges by other criteria goes in its own commit.
- Keep a rule, its `Why` line, and its example in one commit. Keep a list in one commit.

Why: a reviewer reads a pure move at a glance and reads a hand edit line by line. In an inconsistent commit, the reviewer cannot tell a bug from an unfinished step.

## Fixes from a review

Commit a fix from a review with `git commit --fixup=<target>`, where `<target>` is the commit that the fix changes. Fold the fix into its target with `git -c sequence.editor=: rebase -i --autosquash <base>`. The empty editor `:` accepts the rebase todo list, so no editor waits for input.

In the Copilot harness, leave the push of the folded history to the user.

Why: each commit then stays one topic after the review. The fold rewrites published commits, and only a force push publishes them.
