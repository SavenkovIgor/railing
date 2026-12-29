---
name: clang-format
description: >-
    You should use this skill when:
    asked to add clang-format to a repository,
    asked to format an old C++ codebase for the first time,
    asked to pin, update, or distribute clang-format
argument-hint: "Repository, and new or existing code"
---

# clang-format integration

Integrate clang-format with standard config files and one entry point. A developer and the CI system
run the same script.

## Procedure

1. Add the files of [Files](#files) in one commit, without formatting any code
2. Run `tools/format.sh` until `tools/format.sh --check` passes, and commit the result
3. Add `tools/format.sh --check` as an ordinary step of the CI. It needs `uv` and no full history,
   changes no file, and fails with a nonzero exit code if a file is not formatted

Do not install a git hook or change `core.hooksPath`. Each developer decides about personal hooks.

## Files

`tools/format.sh` is a copy of [format.sh](assets/format.sh). It pins the version, takes the files
from `git ls-files`, and runs clang-format through `uvx`. On Windows, run it in Git Bash.

`.clang-format` holds a base style and only the differences from it. A full `--dump-config` output
can fail on an older version, because an unknown key is an error.

`.clang-format-ignore` lists third-party and generated code, such as `third_party/**`. It is not a
`.gitignore`:

- `third_party/` matches nothing, and `**` needs version 20
- `!` patterns work as expected only from version 23
- Only the nearest file applies, so a nested one cancels the rules of the root

`.gitattributes` holds `* text=auto`, so that the repository stores LF on every platform, and
`*.sh text eol=lf`, so that the script runs on Windows.
Leave `LineEnding` unset: clang-format then keeps the line endings of each working copy.
