---
name: compress
description: >-
    You should use this skill when:
    asked to compress, tighten, or shorten a markdown file,
    asked to remove sentences that repeat each other
argument-hint: "One markdown file"
---

# Compress

Make one markdown file shorter with the same meaning. Propose to delete the sentences that
repeat earlier ones, and propose shorter wording that passes two checks.

## DependsOn

- [prose.instructions.md](/com.github.copilot/rules/prose.instructions.md)

## Procedure

1. Work on one file per run, the file that the user names. Edit the prose of its body:
   paragraphs, list items, and `Why:` lines
2. In each section, find the sentences that add no new fact. They are usually of these kinds:
   - a sentence that repeats the previous one in other words
   - a `Why:` line that restates its rule
   - a repeat of a fact that belongs to the topic of another section
3. Make each such sentence a deletion proposal. If the sentence holds a detail that the kept
   text lacks, such as a condition, make it a rewrite in step 4 instead
4. Rewrite a sentence, or two adjacent sentences, that use more words than their fact needs:
   1. Write three different rewrites. Keep them out of the answer
   2. Combine the three into one final variant, the shortest that keeps the meaning
   3. Check that the variant has fewer words than the original
   4. List the facts of the original and of the variant, with each condition, exception, and
      modal verb. Check that the two lists match
   5. When either check fails, drop the variant
5. Make each claim about how models behave a questionable deletion, such as a sentence that
   starts with `Agents tend to`. Recommend to delete it. The user keeps the claims that
   describe real mistakes
6. Ask the user about each proposal as its own question in the dialog tool: apply or skip.
   After all answers, apply only the accepted proposals
7. Commit the result separately from other changes

## Output Format

Each question in the dialog tool shows the paragraph or list item that holds the proposal, in
full, before and after the change. For a deletion, the text after the change is the same
paragraph without the deleted sentence. Add the reason in one line. For a deletion, it is the
line that already states the fact. For a questionable deletion, it is the claim about the
model. For a rewrite, it is the word count.

```text
Line <N>, <deletion | questionable deletion | rewrite>. <reason>
Original: <full paragraph before the change>
Variant: <full paragraph after the change>
```
