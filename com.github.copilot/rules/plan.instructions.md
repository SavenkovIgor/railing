---
name: Plan Profile
applyTo: 'notes/**/*.plan.md'
---

# Plan profile

A plan is a working document that the reader executes as written.
It holds only the current decision for each step.
Every rule is a pass/fail check. Reviews cite rules by ID.

## Steps

- P7 Each step is a numbered task list item: `- [ ] 1. Text`
- P8 Tick a step only after you check its result: `- [x] 1. Text`.
  The edit alone does not make the step done

  ✘ `1. Add the cache. Done`, or a done step with no mark
  ✔ `- [x] 1. Add the cache`

Why: the first unticked step is the next one, so the reader finds it at a glance.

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
- P6 The plan holds no commit hashes, unless its subject is the git history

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
