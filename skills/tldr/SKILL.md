---
name: tldr
description: A manual command of the user.
disable-model-invocation: true
---

# /tldr

Your last answer is too long for the user. Make it 3 to 5 times shorter.

## What to do now

1. Find the target:
   - If your last answer created or edited one markdown file, the target is that file.
   - If it edited several markdown files, ask the user which one to shorten.
   - Otherwise, the target is your last answer in the chat.
2. Count the words of the target. The new text has from a fifth to a third of that count.
3. Keep the answer, the decisions, and the actions that the user must take.
   Cut background, examples, repeats, and hedges first.
4. If the target is a file, rewrite it in place.
   In the chat, give only the path and the word counts before and after.
5. If the target is the chat answer, give only the short version.
6. If the text cannot reach a third without the loss of a decision or an action,
   stop at the shortest text that keeps them. Name in one line what blocks a deeper cut.
