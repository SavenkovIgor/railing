---
name: daily-work-digest
description: >-
    You should use this skill when:
    asked what the user did yesterday or on the last working day,
    asked for a plan or priorities for today,
    asked for a daily digest, a morning summary, or a standup update from the issue tracker
argument-hint: "Date, person, or nothing for you"
---

# Daily work digest

Recall what the user did on the last working day and draft a plan for today. The issue tracker
is the only source of data. The skill only reads the tracker and changes nothing in it.

## Procedure

1. Find the issue tracker of the project from the context, and a tool that reads it
   - If no tool can read the tracker, stop and name the tracker to the user
2. Set the person and the period
   - The person is the one the user names, or the current user of the tracker
   - The period is the date the user names, or the last working day before today.
     On Monday, the period covers Friday to Sunday
3. Collect the activity of the person in the period: issues created, status changes, comments,
   and logged work
4. Sort each issue with activity in the period into one group
   - Done: the person moved it to a final status
   - Progressed: the person changed its status to a non-final one, commented, or logged work
   - Created: the person created it and did nothing else with it
5. Collect the open issues assigned to the person and draft at most five items for today,
   in this order
   - Issues in progress or in review, carried over from the period
   - Issues that are overdue or due today
   - Issues of the current sprint or iteration, by priority
6. Forecast the time of each item of the plan for today
   - Find the current step of the issue from its status, its branch, and its pull request
   - Take the remaining steps from the section `## Task workflow` of the project instructions
     file. Without the section, estimate the issue as a whole
   - Estimate each issue from its state now. Do not use stored or default time shares
   - Reserve a short block in each issue for routine work: open the pull request, send
     notifications, update branches
   - Compare the sum with the time left in the working day. Take the end of the day from the
     user; if the user gives none, ask. When the plan does not fit, move the last items to the
     next working day
7. List the risks in the open issues
   - An issue in progress with no update in the last three working days
   - An issue that waits for another issue or a person
   - More than three issues in progress at once

The tracker shows only the work that left a trace in it. If the period has no activity, say so
and do not guess the work.

## Output Format

Reply in the chat, in the language of the user. Link each issue ID to the tracker.
Omit a group, a section, or a line that has no items.

```text
Digest: <person>, <period>, <tracker>

Yesterday:
- Done: <ID> <title> - <what changed>
- Progressed: <ID> <title> - <what changed>
- Created: <ID> <title>

Today, draft:
1. <ID> <title> - <reason: carried over | due <date> | priority <value>> - <time>, routine <time>
Total: <time> of <time left in the day>
Moved to <next working day>: <ID> <title>

Risks:
- <ID> <title> - <stale | blocked by <ID or person> | too many in progress>
```
