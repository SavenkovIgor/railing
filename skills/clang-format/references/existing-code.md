# Format an existing codebase

Format the whole codebase in one commit that holds only the output of the tool. If you format only
the changed lines instead, the code never becomes uniform, and CI needs the merge base and a second
command. Do that only if a mass commit is impossible, as in a fork that merges from upstream:
`git clang-format --diff --diff_from_common_commit origin/main HEAD`.

## What formatting can break

Whitespace alone does not change C++ code, except in these cases:

- Include order, with `SortIncludes` on, which is the default of the LLVM style. A header that needs
  an earlier one stops compiling, for example the headers after `windows.h`. Worse, a header with
  `#ifndef FEATURE` can take its default value, and the code compiles with a different behavior.
  A blank line between two includes keeps their order, unless `IncludeBlocks` is changed
- `#x` in a macro: `S(a+b)` becomes the text `a + b`. This changes logs, keys, and expected test
  output. List such macros in `WhitespaceSensitiveMacros`
- `__LINE__`: the value changes. Two macro calls without `;` can move to one line, and then the
  names that they build from `__LINE__` collide
- Long `NOLINTNEXTLINE(...)` comments: a line break inside the list disables the suppression
- Data tied to line numbers: patch files, baselines of static analysis, and expected test output
- UTF-16 files without a byte order mark: clang-format corrupts them. Convert them to UTF-8 first

## Options that change tokens

The documentation warns that `InsertBraces`, `RemoveBracesLLVM`, `RemoveSemicolon`,
`RemoveParentheses`, `QualifierAlignment`, and `EnumTrailingComma` can produce incorrect code.
Enable each one in its own commit after `F`, and review that commit.

## Verify

Build before and after in the same directory, with GCC or Clang, optimized, with `NDEBUG`, and
without debug information. Then compare the object files:

```bash
find build -name '*.o' -exec sha256sum {} + | sort -k 2 > before.txt
# format, rebuild, and write after.txt with the same command
diff before.txt after.txt
```

Equal files prove that this build has not changed. Explain each difference: usually `__LINE__` or
`#x`. Repeat this for each platform, because the compiler skips the other `#ifdef` branches.
