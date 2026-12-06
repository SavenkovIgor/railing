---
name: Plan Profile
applyTo: 'notes/**/*.plan.md'
---

# Plan profile

A plan is a working document that the reader executes as written.
It holds only the current decision for each step.
Every rule is a pass/fail check. Reviews cite rules by ID.

## Editing

- P1 To change a decision, rewrite the place in the plan that holds it, and
  delete the old option. Agents tend to append the new decision at the end,
  so the plan says one thing in step 2 and the opposite ten lines later.

  ✘ Step 2: `Store the cache in Redis`. At the end: `Update: use SQLite instead`
  ✔ Step 2: `Store the cache in SQLite`

- P2 No two statements in the plan contradict each other. After an edit,
  find the steps that depend on the changed decision and rewrite them too
- P3 The plan holds no history: no `Update:`, `previously`, `we first decided`,
  strikethrough, or changelog section. If the reason against the old option
  still matters for execution, state it as a current constraint:
  `Use SQLite. The CI runners have no Redis`

Why: the reader executes the plan without its history. Two versions of one
decision force the reader to guess which one is current. The history of
decisions belongs in git or in an ADR.

## Size

- P4 The plan has at most 120 lines
- P5 When the plan goes over 120 lines, shorten it before you add to it:
  delete done steps and resolved problems, delete text that repeats other text,
  and merge steps that change the same place. Then check P2

Why: a human and an agent each act on the plan in one reading. A long plan
hides the next step among finished ones.

## Progress

- P6 Each step of the plan is a checkbox item that ends with its check:
  a command or an observation that shows the step is done

  ✘ `- [ ] Move the cache to SQLite`
  ✔ `- [ ] Move the cache to SQLite. Check: the cache tests pass`

- P7 The plan starts with this line, in the language of the plan:
  `When the check of a step passes, mark the step [x] here. Do not ask the user first.`
- P8 When the check of a step passes, mark the step `- [x]` at once.
  Do not ask the user to confirm the mark. If the check fails, leave the step unmarked

Why: the user and the next agent see which steps are done without a report.
A mark without a check shows only that the agent stopped work on the step.
An agent that executes the plan can lack this file in its context, so the
line in the plan carries the rule to it. A question before each mark costs
the user a round trip.
