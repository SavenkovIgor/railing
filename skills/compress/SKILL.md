---
name: compress
description: >-
    You should use this skill when:
    asked to compress, tighten, or shorten a markdown file,
    asked to remove sentences that repeat each other
argument-hint: "One markdown file"
---

# Compress

Make one markdown file shorter with the same meaning.

## DependsOn

- [prose.instructions.md](/com.github.copilot/rules/prose.instructions.md)

## Procedure

1. Work on the one file that the user names. Edit the prose of its body: paragraphs, list
   items, `Why:` lines, and ✘/✔ examples
2. Propose to delete each sentence that matches a [removal candidate](#removal-candidates).
   If it holds a detail that the kept text lacks, such as a condition, rewrite it in step 3
3. Rewrite a sentence, or two adjacent sentences, that use more words than their fact needs:
   1. Write three different rewrites. Keep them out of the answer
   2. Combine the three into one final variant, the shortest that keeps the meaning
   3. Check that the variant has fewer words than the original
   4. List the facts of the original and of the variant, with each condition, exception, and
      modal verb. Check that the two lists match
   5. When either check fails, drop the variant
4. Ask the user about each proposal as its own question in the dialog tool: apply or skip.
   After all answers, apply only the accepted proposals
5. Check the diff: each changed paragraph has fewer words than before. If one grew, the skill
   failed. Tell the user which step let it grow, and propose a fix of this skill
6. Commit the result separately from other changes

## Removal candidates

- A sentence that repeats an earlier sentence of the section in other words
- A `Why:` line or a ✘/✔ example that a reader infers from its rule alone. Keep both in a
  rule about code
- A repeat of a fact that belongs to the topic of another section
- A claim about how models behave, such as `Agents tend to`. Propose it as a questionable
  deletion, and recommend to delete it

## Output Format

The user decides from the question alone, without the file. The question text holds three
parts in this order. Option previews repeat none of them:

1. Original: the full paragraph or list item that holds the proposal, with its parent list
   item, without a line number
2. Proposal: the kind of change, the sentence it changes, and the reason. The reason quotes
   the sentence that already states the fact, or names the claim about the model or the word
   count
3. Result: the same text after the change

```text
Original: <full paragraph before the change>
Proposal: <deletion | questionable deletion | rewrite> of "<sentence>". <reason>
Result: <full paragraph after the change>
```
