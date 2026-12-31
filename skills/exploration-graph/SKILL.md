---
name: exploration-graph
description: >-
    You should use this skill when:
    asked for an exploration graph or a hypothesis tree,
    asked to record what was tried, what came back, and why a path worked or failed,
    a search for a cause has several hypotheses and needs several checks
argument-hint: Optional question to explore
---

# Exploration graph

Keep a graph of one investigation from top to bottom: question, hypothesis, check, result,
conclusion. The user and the agent use it to choose the next check and to skip paths that already
failed.

## Inputs

- A question in plain words: the cause of a bug or an outage, a choice between options, or a
  security property of the user's own system
- The graph gives no permission to act. Run only the checks that the task already allows. Draw any
  other check as planned and ask the user

## Procedure

1. Write the question, then the hypotheses. A hypothesis is a statement that a check can disprove:
   `The proxy limits the body size`, not `Something is wrong with the proxy`
2. Before a check, look for it in the graph. Repeat it only under changed conditions, and name the
   change in the new node
3. Before you run the check, add it as planned and write which result would contradict the
   hypothesis. If no result would, choose another check
4. After the check, add two nodes:
   - Result: what the output shows, such as `403 Forbidden`. Copy it, do not explain it
   - Conclusion: what the result means, and its effect on the hypothesis: `supports`,
     `contradicts`, or `inconclusive`
5. Update the status of the hypothesis as [Statuses](#statuses) defines
6. Choose the next check: the cheapest one that separates the open hypotheses. If a result opens a
   new hypothesis, draw it under the conclusion that led to it
7. Stop when the question has an answer or no allowed check remains. Then state the answer, or what
   blocks it

Keep every failed path in the graph. A deleted path gets tried again.

## Statuses

| Status | When |
| --- | --- |
| `open` | A useful check remains |
| `confirmed` | It survived a check that could disprove it, and no other hypothesis fits |
| `refuted` | A result cannot occur if the hypothesis is true |
| `unclear` | No allowed check remains, and the results do not decide |

- A failed command or a timeout is usually `inconclusive`: the check did not test the hypothesis
- A check covers only its own conditions. `403` for one user does not prove that every user gets
  `403`
- A status says whether the hypothesis is true, not whether that is good. A refuted vulnerability
  is good news
