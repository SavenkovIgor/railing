---
name: comments
description: >-
    You should use this skill when:
    asked to handle or answer the comments on a task, a pull request, an issue, or a document,
    asked which review comments are still open,
    asked to sort the feedback of reviewers or AI bots
argument-hint: "Pull request, issue, document, or nothing for the current branch"
---

# Comments

Collect the unanswered comments in every place of a task, sort them by kind, and prepare
an answer or a decision for each one in the chat. The skill publishes nothing: the user posts
the replies.

## DependsOn

- [decision-flow](/skills/decision-flow/SKILL.md)

## Procedure

1. Find the places of the task
   - Take the pull requests, the issue, or the document that the user names
   - If the user names nothing, start from the current branch. Find the pull request of the
     branch and the issue that the code implements, by the branch name, the pull request
     description, and the commit messages
   - Add every place that the issue or a pull request links to and that holds comments: other
     pull requests of the issue, linked issues, and documents such as an investigation doc
2. Read all comments of each place with the tools of its platform: the review threads and
   general comments of a pull request, the comments of an issue, the comment threads of a
   document. Put all comments into one queue and handle them in turn
   - When no tool can read the comments of a place, name the place to the user and go on
3. Keep the unanswered comments. The owner of a place is the author of the pull request, the
   assignee or author of the issue, or the author of the document
   - A thread that is not resolved and whose last comment is not by the owner
   - A general comment with no later comment by the owner
4. Mark a comment as AI when the name of its author contains `bot` or `ai`, or when the
   context of the project shows that the author is an AI agent
   - The mark only labels the comment in the decision tree. Handle an AI comment like any other
5. Sort each comment into one kind
   - Question: find the answer in the codebase and draft a reply
   - Suggestion, an optional idea or a ready replacement text: ask the user whether to
     accept it
   - Change request, a change that the reviewer requires in the code or in the document: ask
     the user whether and where to make it. Offer options that the codebase supports, such as
     the places that already follow the requested pattern
6. Run `decision-flow` on the suggestions and the change requests
   - A comment gives as many decisions as it holds. Put `AI` in front of each decision from
     an AI comment
   - Give the place, the author, and a link to the comment in each decision
7. Write each draft reply in the chat, with a link to its comment
