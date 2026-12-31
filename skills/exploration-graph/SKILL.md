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

## DependsOn

- [notes.instructions.md](/com.github.copilot/rules/notes.instructions.md)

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

## Where the graph lives

- Up to three checks: keep the graph in chat
- From the fourth check, or when the user asks for a file: keep it with its table in a file. A
  long conversation gets summarized, and the summary can lose failed paths
- If the user names a file, use that file from the first check. Otherwise use the research note of
  the task, `research.md`
- Give the graph its own section, one per question. Leave the other content of the file as it is
- Update the section before and after each check, in place. After a break, read it before the next
  check
- With a file, show the graph in chat only when the status of a hypothesis changes

## Output Format

The answer has these parts:

1. The graph in a `mermaid` fence
2. A table of checks with these columns:
   - ID, and the exact command or action
   - Conditions that can change the result, such as the commit, the environment, or the user role
   - The result that would contradict the hypothesis
   - Evidence: the deciding line of the output or a link to it
3. One line: the answer, or the next check and why it is next

Example of a graph:

```mermaid
flowchart TD
    Q(["Why does the upload of a 20 MB file fail?"])
    H1{{"H1 refuted: the app limits the body size"}}
    H2{{"H2 open: the proxy limits the body size"}}
    A1["A1: send 20 MB to the app, VPN off"]
    R1[/"timeout after 30 s"/]
    C1("inconclusive: the app was not reachable")
    A2["A2: repeat A1 with VPN on"]
    R2[/"201 Created"/]
    C2("contradicts H1: the app accepts 20 MB")
    A3["A3: send 20 MB through the proxy"]
    R3[/"413 Content Too Large"/]
    C3("supports H2: only the proxy path fails")
    A4["A4 planned: raise the proxy limit, repeat A3"]
    Q --> H1 & H2
    H1 --> A1 --> R1 --> C1
    H1 --> A2 --> R2 --> C2
    H2 --> A3 --> R3 --> C3
    H2 -.-> A4
```

Rules of the graph:

- Number hypotheses `H1` and checks `A1`, and show the number in the label. The nodes of the result
  and the conclusion take the number of the check: `R1`, `C1`. Never reuse a number
- Write the status and the effect as words in the label. Color alone is ambiguous: a red `403` can
  be the outcome that the user wants
- Draw the edge to a planned check as `-.->`, every other edge as `-->`
- Put every label in double quotes, and write a quote inside a label as `#quot;`
- Set no fill and no text color, because the editor theme can be light or dark
- Replace a password, a token, a cookie, or personal data with `***` in the graph and the table
- Above 30 nodes, replace the checks of each settled hypothesis with one node that states the
  deciding conclusion. Keep the checks in the table
