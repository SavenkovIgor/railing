---
name: comments
description: >-
    You should use this skill when:
    asked to handle or answer the comments on a pull request, an issue, or a document,
    asked which review comments are still open,
    asked to sort the feedback of reviewers or AI bots on a pull request
argument-hint: "Pull request, issue, or nothing for the current branch"
---

# Comments

Collect the unanswered comments in all places of a task, sort them by kind, and route each
one to exactly one outcome: a step in the plan of the task or a draft reply in the chat. The skill
publishes nothing: the user posts the replies.

## DependsOn

- [notes.instructions.md](/com.github.copilot/rules/notes.instructions.md)
- [plan.instructions.md](/com.github.copilot/rules/plan.instructions.md)

## Procedure

1. Find the places of the task
   - Take the pull requests or the issue that the user names
   - If the user names nothing, start from the current branch. Find the pull request of the
     branch and the issue that the code implements, by the branch name, the pull request
     description, and the commit messages. Read the issue
   - Take all pull requests and documents of this task, such as its investigation doc
2. Read all comments of each place with the tools of its platform, such as the review threads
   of a pull request. Group the comments by place and handle one place after another
   - When no tool can read the comments of a place, name the place to the user and go on
   - Group the places by their source service, such as the code host, the issue tracker, or
     the document service. Keep this grouping in the decisions and draft replies in the chat
   - Group by service, not by author. Comments by a person and by an AI bot on one place
     stay in one group
3. Keep the unanswered comments
   - A thread that the platform marks as not resolved, whose last comment is by a reviewer
   - A general comment with no later comment by the author of its place
4. Mark a comment as AI when the name of its author contains `bot` or `ai`, or when the
   context of the project shows that the author is an AI agent
   - The mark only labels the comment in the list of decisions. Handle an AI comment like any other
5. Sort each comment into one kind
   - Question: find the answer in the codebase and draft a reply
   - Suggestion, an optional idea or a ready replacement text: ask the user whether to
     accept it
   - Code change request, a change that the reviewer requires: ask the user whether and where
     to change the code. Offer options that the codebase supports, such as the places that
     already follow the requested pattern
6. List the suggestions and the code change requests in the chat, one decision per item
   - A comment gives as many decisions as it holds. Put `AI` in front of each decision from
     an AI comment
   - Give the place, the author, and a link to the comment in each decision
7. After the user decides, route each comment to one outcome
   - Accepted suggestion or code change request: add a step to the plan of the task,
     `notes/<task_id>/<slug>.plan.md`, with a link to the comment. Create the plan if the task
     has none
   - Question, rejected suggestion, or rejected code change request: write a draft reply in the
     chat, with a link to its comment. A rejection reply gives the reason
   - Write the reply in the language of the comment that it answers
