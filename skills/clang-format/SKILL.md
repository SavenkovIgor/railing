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
2. Format the code
   - If the code has a history worth keeping in `git blame`, or open branches, follow
     [existing-code.md](references/existing-code.md)
   - Otherwise run `tools/format.sh` until `tools/format.sh --check` passes, and commit the result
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

## Version

For a new integration, take the latest stable release, not a release candidate. Then keep that exact
version until there is a reason to change it, such as new C++ syntax that it formats badly. The
output differs between major versions, so "always the latest" reformats the code at random times.

- Update `version` in the script in its own commit together with the reformatted code, and add that
  commit to `.git-blame-ignore-revs`

## Source of the binary

Take the PyPI package `clang-format`, which `uvx` downloads. It has binaries for Linux, macOS, and
Windows on x86-64 and ARM, so one version number covers every platform. For an editor, install
the same version: `uv tool install clang-format==23.1.8`.

Use another source only for its reason:

- Binary in the repository: avoid it. Each update adds several megabytes per platform to the history
  forever, and nobody can review it in a diff. Offline, use an internal mirror of PyPI instead
- Conan: Conan Center has no `clang-format` package, and its `llvm-core` does not contain the tool.
  Your own recipe is custom code to maintain, so write one only if Conan is the only allowed source
- Package of the operating system: its version depends on the distribution, so machines differ
- `find_program` in a CMake target: it can find a different version on each machine. If the project
  wants a target, let the target call the script
- The pre-commit framework: use its `mirrors-clang-format` hook instead of the script only if the CI
  of the project already runs `pre-commit run --all-files`

## Third-party code and submodules

- Third-party code in the repository: do not format it. A formatted copy conflicts with each update
  from upstream. List it in `.clang-format-ignore`
- clangd does not read `.clang-format-ignore`. If developers format on save through clangd, also put
  a `.clang-format` with `DisableFormat: true` into the third-party directory
- Submodule: `git ls-files` does not enter it, so the script needs no exclusion
- An editor does enter a submodule. If the submodule has no `.clang-format`, the editor finds the
  one of the parent repository and formats foreign code. List a third-party submodule in the
  ignore file of the parent
- Your own submodule: integrate clang-format in its repository, with its own copy of the
  files and the same version. It must also work when someone clones it alone

## Editors

An editor often has its own clang-format and updates it without notice. Then the CI check fails on
code that the editor formatted. To avoid this:

- C/C++ extension of VS Code: set `C_Cpp.clang_format_path` to the pinned binary
- clangd: its formatter is built in, so install the same major version of clangd

## Common failures

- A `.h` file fails with `not support Objective-C`: clang-format guessed the language from the
  content. Put `// clang-format Language: Cpp` at the top of the file, from version 20
- A table or a macro block becomes unreadable: wrap it in `// clang-format off` and
  `// clang-format on`. A reason goes after a colon: `// clang-format off: register map`. Any other
  spelling has no effect and gives no warning
- The second run changes the code again: some macros need two or three passes. Repeat the script
  until the check passes, or wrap the macro
- The code has the wrong style and no error appears: clang-format found no `.clang-format` and used
  the LLVM style
