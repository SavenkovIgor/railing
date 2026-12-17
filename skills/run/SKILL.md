---
name: run
description: >-
    You should use this skill when:
    asked to execute a plan file or the findings of a review,
    asked to apply a plan or a review and then review the result
argument-hint: "Plan file or review"
---

# Run

Execute a plan or a review, then review the result.

## DependsOn

- [review](/skills/review/SKILL.md)

## Procedure

1. Read the plan file or the review that the user names. If the user names none, ask
2. Execute each step of the plan or fix each finding of the review, in order
3. Tick each plan step after you check its result
4. Run `review` in `quick` mode on the uncommitted changes
