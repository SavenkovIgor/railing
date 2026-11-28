---
name: compress
description: >-
    You should use this skill when:
    asked to compress, tighten, or shorten a markdown file,
    asked to remove sentences that repeat each other
argument-hint: "One markdown file"
---

# Compress

Make one markdown file shorter with the same meaning. Delete the sentences that repeat earlier
ones, and propose shorter wording that passes two checks.

## DependsOn

- [prose.instructions.md](/com.github.copilot/rules/prose.instructions.md)

## Procedure

1. Work on one file per run, the file that the user names. Edit the prose of its body:
   paragraphs, list items, and `Why:` lines
2. In each section, find the sentences that add no new fact. They are usually of these kinds:
   - a sentence that repeats the previous one in other words
   - a `Why:` line that restates its rule
   - an `Agents tend to` sentence that repeats the ✘ example
   - a repeat of a fact that belongs to the topic of another section
3. Delete each such sentence and keep the rest of the text as it is. If the sentence holds a
   detail that the kept text lacks, such as a condition, rewrite it in step 4
4. Rewrite a sentence, or two adjacent sentences, that use more words than their fact needs:
   1. Write three different rewrites. Keep them out of the answer
   2. Combine the three into one final variant, the shortest that keeps the meaning
   3. Check that the variant has fewer words than the original
   4. List the facts of the original and of the variant, with each condition, exception, and
      modal verb. Check that the two lists match
   5. When either check fails, drop the variant
5. Ask the user about each variant through the dialog tool: apply or skip. Apply only the
   accepted variants
6. Commit the result separately from other changes

## Output Format

| Deleted | Already stated in |
|---|---|
| `<sentence>` | line `<N>`: `<sentence>` |

| Original | Variant | Words |
|---|---|---|
| `<sentence>` | `<variant>` | `<before> → <after>` |
