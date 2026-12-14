# C++ best practices

## File naming

### Naming

Name every C++ file and directory in lowercase `snake_case`, starting with a
letter. Use only `a-z`, `0-9`, and `_`. A module partition file name can
also contain one hyphen. A file name matches this pattern:

```text
^(?:[a-z][a-z0-9_]*\.(?:cpp|hpp|ipp)|[a-z][a-z0-9_]*(?:-[a-z][a-z0-9_]*)?\.cppm)$
```

```text
text_tools/
  http_server.hpp
  http_server.cpp
  http_server_test.cpp     # tests: <stem>_test.cpp, singular
  graph.cppm               # module `Graph`
  graph-node.cppm          # partition `Graph:Node`
```

- A header, its source, and its test share the same stem.
- The hyphen appears only in module partition files, where it stands for
  the colon of `module:partition`.
- Module names are `CamelCase`, like the types they export. The file name
  is the `snake_case` form of the module name (acronyms count as words):
  `Graph.GraphLayout` → `graph/graph_layout.cppm`.
- Two module names must not differ only by case.
- Do not use Windows reserved stems: `con`, `prn`, `aux`, `nul`, `com1` to
  `com9`, `lpt1` to `lpt9`.

Why:

- Case-insensitive filesystems. NTFS and APFS ignore case by default,
  but ext4 does not. Uppercase letters make three failures possible:
  - `#include "HttpServer.h"` for a file named `HTTPServer.h` builds on
    Windows and macOS and fails on Linux.
  - Two paths that differ only by case break checkout on Windows and
    macOS.
  - Git does not notice a case-only rename made outside `git mv`.

  A lowercase name has exactly one spelling, so these failures cannot
  occur.
- Standard library. Standard headers are lowercase, and multi-word
  ones use underscores: `<string_view>`, `<unordered_map>`,
  `<source_location>`. Project includes then read like the standard ones
  next to them. File names match the `snake_case` of standard identifiers.
- Acronyms. In CamelCase, both `HTTPServer` and `HttpServer` are valid.
  `http_server` has one spelling.
- Predictability. With one convention for all files, you can guess the
  name without opening the file. A style that depends on the content
  (CamelCase for classes, `snake_case` for functions) breaks that.
- Underscore over hyphen. File names leak into include guards and target
  names, where a hyphen is not a valid identifier character.
- `_test` over `_tests`. A test file covers one unit, so its name reads
  as "the test of `<stem>`", in the singular like the stem itself. Go
  enforces the same `_test` suffix in its toolchain, and Abseil uses
  it for C++. On GitHub, `*_test.cpp` files outnumber `*_tests.cpp`
  files roughly three to one (1.2M against 364k in code search on
  2026-10-03).
- Suffix over prefix (`http_server_test.cpp`, not
  `test_http_server.cpp`). The stem comes first, so a search by stem
  finds the header, the source, and the test together. A directory
  listing shows them side by side.
- CamelCase module names. Unlike `#include`, `import Graph;` does not
  name a file, so a module name does not have to follow the file name
  rules. Project-defined types should stand out in code, so name modules
  like the types they export. File names stay `snake_case` because
  filesystems treat case differently.
- Module names must not differ only by case. Compilers name the compiled
  interface file after the module, so `Graph` and `graph` collide on
  case-insensitive filesystems.

### Extensions

| Extension | Use for |
| --------- | ------- |
| `.cpp`    | Source files, including module implementation units |
| `.hpp`    | Headers |
| `.cppm`   | Anything importable: module interfaces and partitions |
| `.ipp`    | Template definitions included at the end of a `.hpp` |

Never use `.h`, `.cc`, `.C`, `.H`, `.c++`, or `.h++`.

Why:

- Never `.h`. It is the C header extension, and C and C++ are
  different languages. A `.h` file does not say which one it contains.
  Every tool without a compile command must guess: editors, clangd,
  clang-format, GitHub syntax highlighting. `.hpp` has one meaning. A
  header that must compile as C is a C file and is outside this
  convention.
- `.cppm` for importable units. An importable unit is a file that starts
  with `export module ...;`, such as a module interface or a partition, so
  other files can `import` it. Editing one rebuilds all importers.
  That role should be visible in the file tree and in diffs, not only in
  `CMakeLists.txt`. The same argument justifies `.hpp` next to `.cpp`.
- `.ipp` for template definitions. Such a file cannot be included or
  compiled on its own, so it must stay out of both the header and the
  source sets.
- Never `.cc`. It is a second spelling of `.cpp`. In a tree that mixes
  the two, globs and tool configs must list both. It also has no
  matching header extension, so it does not form a pair like `.cpp` and
  `.hpp`.
- Never `.C` or `.H`. Case carries the meaning, and case-insensitive
  filesystems discard case.
- Never `.c++` or `.h++`. `+` needs escaping in regex, make, and URLs.

### Exceptions

- The language or tool dictates the name: a QML component starts with an
  uppercase letter. Other examples are `CMakeLists.txt` and `README.md`.
- An existing codebase with one consistent convention keeps it. When
  you review, report only deviations from the project's own convention
  and case-only path collisions.
