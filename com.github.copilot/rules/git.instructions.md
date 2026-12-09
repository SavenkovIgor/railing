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
- Leave the project consistent after each commit: it builds, its checks pass, and no reference points to a missing target.
- A change that a reviewer judges by other criteria goes in its own commit.

Why: a reviewer reads a pure move at a glance and reads a hand edit line by line. In an inconsistent commit, the reviewer cannot tell a bug from an unfinished step.

