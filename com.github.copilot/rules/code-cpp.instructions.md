---
name: C++ Coding Style
applyTo: "**/*.{cpp,hpp,cppm,ipp,h,cc}"
---

# C++ coding style

## Design standards

### File names

These rules are safe defaults for the names of C++ files, directories, and modules. The conventions of an existing project come first:

- Follow the settled convention of the project, even if you disagree with it
- When the project mixes conventions and one of them matches a default below, use the default. When none matches, use the most frequent pattern
- When a break of the project's convention looks worthwhile, ask the user first
- Keep a name that the language or a tool dictates, such as `CMakeLists.txt`, `README.md`, or a QML component, which starts with an uppercase letter

#### Stems

Name files and directories in lowercase `snake_case`: a letter first, then only `a-z`, `0-9`, and `_`. Why:

- NTFS and APFS ignore case by default, and ext4 does not. `#include "HttpServer.h"` for a file named `HTTPServer.h` builds on Windows and macOS and fails on Linux. Two paths that differ only by case break checkout on Windows and macOS. Git does not notice a case-only rename made outside `git mv`. A lowercase name has one spelling, so these failures cannot occur
- An acronym has one spelling too: `http_server`, while CamelCase allows both `HTTPServer` and `HttpServer`
- With one convention for all files, you can guess a name without opening the file. A style that depends on the content (CamelCase for classes, `snake_case` for functions) breaks that
- Project includes read like the standard ones next to them: `<string_view>`, `<unordered_map>`, `<source_location>`
- File names leak into include guards and target names. A hyphen is not a valid identifier character, an underscore is

Rules for special cases:

- Do not create two paths that differ only by case, whatever the convention of the project
- Do not use the stems that Windows reserves: `con`, `prn`, `aux`, `nul`, `com1` to `com9`, `lpt1` to `lpt9`
- Give a header, its source, and its test the same stem, and end the test with `_test.cpp`, not `_tests.cpp`. Why: a test file covers one unit, so its name reads as "the test of `<stem>`". Go enforces the same suffix, and Abseil uses it for C++. On GitHub, `*_test.cpp` files outnumber `*_tests.cpp` files roughly three to one (1.2M against 364k in code search on 2026-10-03). A suffix, unlike the prefix in `test_http_server.cpp`, puts the stem first, so a search or a directory listing shows the header, the source, and the test together
- Name a module in `CamelCase`, like the types it exports, and its file in the `snake_case` form of that name, with an acronym as one word: `Graph.GraphLayout` is in `graph/graph_layout.cppm`. Why: `import Graph;` does not name a file, so the file name rules do not bind the module name, and a type of the project stands out in code
- Do not give two modules names that differ only by case. Compilers name the compiled interface file after the module, so `Graph` and `graph` collide on a case-insensitive file system
- Use a hyphen only in the file of a module partition, once, for the colon of `module:partition`

```text
text_tools/
  http_server.hpp
  http_server.cpp
  http_server_test.cpp
  graph.cppm               # module Graph
  graph-node.cppm          # partition Graph:Node
```

A file name matches this pattern:

```text
^(?:[a-z][a-z0-9_]*\.(?:cpp|hpp|ipp)|[a-z][a-z0-9_]*(?:-[a-z][a-z0-9_]*)?\.cppm)$
```

#### Extensions

- `.cpp`: a source file, including a module implementation unit
- `.hpp`: a header. `.h` is the extension of a C header, and C and C++ are different languages. A tool that runs without a compile command, such as an editor, clangd, clang-format, or the syntax highlighting of a code host, has to guess the language of a `.h` file. Use `.h` only for a header that must compile as C. Such a header is a C file, and these rules do not cover it
- `.cppm`: anything importable, such as a module interface or a partition. An edit of it rebuilds all importers, so its role has to be visible in the file tree and in diffs, not only in `CMakeLists.txt`. The same reason separates `.hpp` from `.cpp`
- `.ipp`: template definitions included at the end of a `.hpp`. Such a file cannot be included or compiled on its own, so it stays out of the header and the source sets

Do not use the other spellings:

- `.cc` is a second spelling of `.cpp`: in a mixed tree, globs and tool configs must list both. It also has no matching header extension, as `.cpp` has `.hpp`
- `.C` and `.H` differ from `.c` and `.h` only by case, which a case-insensitive file system discards
- `.c++` and `.h++` need escaping in regex, make, and URLs

### Naming conventions

#### Function arguments

Prefer `std::string_view` over `const std::string&` for a read-only string argument. It accepts `std::string`, string literals, and substrings without an allocation. Keep `const std::string&` when this function, or a function it passes the argument to, needs a null-terminated string: a `std::string_view` does not end with `\0`.

#### Member accessor naming

A view is a zero-cost, read-only handle that does not own the data. Pick the first view that fits the type of the member:

- `int32_t` and other trivially copyable types up to `sizeof(void*)`: a plain copy
- `std::string`: `std::string_view`
- `std::vector<T>`: `std::span<const T>`
- any other type: `const T&`

Rules for a member that always exists (`T`):

| Method            | Semantics                                           |
|-------------------|-----------------------------------------------------|
| `obj() -> view`   | Zero-cost read access; returns a view of the member |
| `getObj() -> T`   | Explicit owning copy - signals allocation cost      |
| `setObj(view)`    | Sets or replaces the value                          |
| `isFoo() -> bool` | `true` if the value satisfies property *Foo*        |

Rules for an optional member (`std::optional<T>`), which can be absent:

| Method                             | Semantics                                                    |
|------------------------------------|--------------------------------------------------------------|
| `hasObj() -> bool`                 | `true` if the value is present                               |
| `obj() -> const std::optional<T>&` | View of the optional. The caller handles absence             |
| `getObj() -> T`                    | Explicit owning copy - signals allocation cost               |
| `setObj(view)`                     | Sets or replaces the value                                   |
| `takeObj() -> T`                   | Moves the value out. After the call, `hasObj() == false`     |
| `isFoo() -> bool`                  | `true` if present **and** the value satisfies property *Foo* |

Give a member a setter `setObj(view)` only when no argument value can break the class invariant, or when the setter checks the value and rejects one that breaks it. This covers a direct break and a break through a pointer or a reference that the member keeps. Change the members of an invariant with one operation that keeps it.

```cpp
// BAD: setLeft(20) on a rectangle from x = 0 to x = 10 breaks left_ <= right_
class Rect {
    int32_t left_ = 0;
    int32_t right_ = 0;
public:
    void setLeft(int32_t left) { left_ = left; }
    void setRight(int32_t right) { right_ = right; }
};

// GOOD: one call checks and keeps left_ <= right_
class Rect {
    int32_t left_ = 0;
    int32_t right_ = 0;
public:
    void setSpan(int32_t left, int32_t right) {
        assert(left <= right);
        left_ = left;
        right_ = right;
    }
};
```

### Value types

- Hold a path in `fs::path`, not in `std::string`.
- Use a strong type for an ID instead of a bare integer, such as `StrongType<UserIdTag, int32_t>`, so that the IDs of different entities do not mix.

### Construction that can fail

When the creation of an object can fail as an expected outcome and the project does not require exceptions, make the constructor private and add a static factory function. The function checks the inputs and returns `std::expected<T, Error>`, or `std::optional<T>` when absence is a legal outcome. Keep a public constructor when the creation cannot fail.

```cpp
class Range {
  public:
    static std::expected<Range, RangeError> create(int32_t min, int32_t max);

  private:
    Range(int32_t min, int32_t max);
};
```

## Implementation guidelines

### One error strategy

Example of one error strategy across an API, here `std::expected` in every method:

```cpp
class FileHandler {
  public:
    using Result = std::expected<void, std::error_code>;

    Result create(const fs::path& path);
    Result open(const fs::path& path);
    Result move(const fs::path& from, const fs::path& to);
    Result remove(const fs::path& path);
};
```

### Error handling

Return `std::expected`, or `std::optional` when the function can legally return nothing.
If `std::expected` is not available, return `std::variant<T, ErrorType>`.

```cpp
// BAD: the caller cannot tell what went wrong
bool connect(std::string_view connectionString);

// GOOD: the error type names each failure
enum class ConnectionError { InvalidConnectionString, NetworkError, AuthenticationFailed };
std::expected<void, ConnectionError> connect(std::string_view connectionString);
```

## Compile-time constants

Let the compiler deduce the element type and size when the deduced type is the one you need:

```cpp
// BAD: size is counted by hand and can drift from the elements
constexpr std::array<double, 3> weights = {0.2, 0.3, 0.5};

// GOOD: type and size are deduced
constexpr auto weights = std::array{0.2, 0.3, 0.5};
```

When the needed type differs from the deduced one, such as `int32_t` or `uint8_t` from integer literals, keep the explicit `std::array<T, N>`. A cast on every element makes the code longer, not shorter.

## Language usage

### Standard library before third-party libraries

Use a feature of the latest C++ standard that the project builds with, not a third-party equivalent. For example, after a project moves to C++17, write new code with `std::optional`, not `boost::optional`, and with `std::filesystem`, not `boost::filesystem`. After a move to C++20, write `std::format`, not `fmt::format`. "The project already uses it" is not a reason to keep the third-party feature.

Why: the standard library adds no dependency. A dependency that the project does not need is always worse than none: it can break the build, block an upgrade, and keep the project on old practices.

### Integer types

In new code, write a fixed-width integer type, such as `int32_t` or `uint32_t`, instead of `int`, `long`, or `unsigned`. There are two exceptions:

- A size or an index is `size_t`. A difference of two indices is `ptrdiff_t`.
- A value that an API takes or returns as `int` stays `int`.

Why: the standard guarantees only 16 bits for `int` and 32 bits for `long`, so their range depends on the platform.

### `struct` or `class`

Pick the keyword by the invariant:

- `struct` with public members and no accessors when the members vary independently
- `class` with private members when the members have an invariant

```cpp
// BAD: x and y vary independently, so the accessors only add code
class Point {
    int32_t x_ = 0;
    int32_t y_ = 0;
public:
    int32_t x() const { return x_; }
    void setX(int32_t x) { x_ = x; }
    int32_t y() const { return y_; }
    void setY(int32_t y) { y_ = y; }
};

// GOOD
struct Point {
    int32_t x = 0;
    int32_t y = 0;
};
```

### Structured bindings

Name the parts of a pair or a tuple with a structured binding instead of `.first` and `.second`.

### Absent enum values

Express "not set" as `std::optional<Enum>`, not as an `Undefined` or `Unknown` enumerator. Keep `Unknown` only when it is a real value of the domain, such as a value received from an external system or stored in a database.

Why: an enumerator that means "not set" passes for a valid value, so every function that takes the enum has to check for it.

```cpp
// BAD: every switch over Color has to handle a value that is not a color
enum class Color { Undefined, Red, Green };
Color color = Color::Undefined;

// GOOD: absence is visible in the type
enum class Color { Red, Green };
std::optional<Color> color;
```

### Time

- Measure intervals and timeouts with `std::chrono::steady_clock`, and combine only time points of the same clock.
- Convert a duration to a coarser unit with `std::chrono::floor`, `ceil`, or `round`, so the rounding is explicit. `duration_cast` truncates without a warning.
- Keep durations typed, and call `.count()` only at a boundary: logging, serialization, a C API.

```cpp
namespace chr = std::chrono;

// BAD: 1999 ms silently becomes 1 s; the unit is lost in an int
auto seconds = chr::duration_cast<chr::seconds>(elapsed);
void wait(int timeoutMs);

// GOOD
auto seconds = chr::round<chr::seconds>(elapsed);
void wait(chr::milliseconds timeout);
```

### Const correctness

- Enable the clang-tidy checks `misc-const-correctness` and `readability-make-member-function-const`. If the build lacks them, propose adding them in your answer.
- Fix a missing `const` where it is missing instead of hiding it with `mutable` or `const_cast`. `mutable` stays for members that are not part of the observable state, such as a mutex or a cache.

### Namespaces

- Put all internal helpers of a `.cpp` file into one anonymous namespace at the top, after the includes, so the reader finds them in one place. When a file has several, merge them into that one. Agents tend to add a new one next to each test.
- Enable the clang-tidy check `modernize-concat-nested-namespaces`. If the build lacks it, propose adding it in your answer.
- In a test `.cpp` file, shorten a repeated namespace qualifier longer than 10 characters, `::` included, with `using namespace`. Put the directive at file scope. When the change adds a function to an existing file, put it inside that function.

### The `std::` prefix

The `std::` prefix makes every line longer and harder to read. Drop it only in these cases:

- Write the fixed-width integer types, `size_t`, `ptrdiff_t`, `intptr_t`, and `uintptr_t` without `std::`. The headers `<stdint.h>` and `<stddef.h>` guarantee these global names.
- Shorten `std::filesystem` to `fs::`, `std::ranges` to `rng::`, and `std::chrono` to `chr::` with a namespace alias. In a header, declare the alias inside the project namespace, so it does not reach the files that include the header.
- In a module unit, write `using namespace std;` after the imports. A module cannot export this directive, so it does not reach the files that import the module.
- Write the literals of `std::chrono`, such as `100ms`, after `using namespace std::chrono_literals;`. When a file has three or more `std::string_view` constants, you can also write the `sv` literals after `using namespace std::string_view_literals;`. In a header, put these directives inside a function, so they do not reach the files that include the header.

Outside a module unit, do not write `using namespace std;`. In a unity build, the directive reaches the other `.cpp` files of the batch. Each new standard adds names to `std`, and they can conflict with the names of the project.

```cpp
// BAD
std::vector<std::uint8_t> readFile(const std::filesystem::path& file);
std::ranges::sort(names);
std::this_thread::sleep_for(std::chrono::milliseconds(100));

// GOOD
namespace fs = std::filesystem;
namespace rng = std::ranges;
using namespace std::chrono_literals;

std::vector<uint8_t> readFile(const fs::path& file);
rng::sort(names);
std::this_thread::sleep_for(100ms);
```

### Names of tests

Write the names of a test suite and a test without `_`: the test of `parse_range` is `parseRange`. gtest joins both names with `_` into a class name, so two different tests can get the same class. Enable the clang-tidy check `google-readability-avoid-underscore-in-googletest-name`. If the build lacks it, propose adding it in your answer.

### Groups of cases in a test

Put each group of cases into its own `{}` block. Start the block with a one-line comment that says what it checks. The block limits the scope, so the next block can reuse the variable names.

Prefer to create the objects that a group changes inside its block, so that no group depends on the one before it. Share an object between blocks when the groups build on each other. Use `EXPECT_*` by default. A failed `ASSERT_*` ends the whole test function and skips the later blocks, so use it only when the rest of its block cannot run after the failure, such as a check before a dereference. In a helper function, a failed `ASSERT_*` ends only the helper, and the test runs on. Call such a helper through `ASSERT_NO_FATAL_FAILURE(helper())`.

```cpp
TEST(RangeTest, parseRange) {
    { // Ignores spaces around the bounds
        const auto text = " 10 - 20 ";
        const Range expected{.begin = 10, .end = 20};
        EXPECT_EQ(parseRange(text), expected);
    }

    { // Accepts equal bounds
        const auto text = "10-10";
        const Range expected{.begin = 10, .end = 10};
        EXPECT_EQ(parseRange(text), expected);
    }
}
```

Use `TEST_P` to run the same tests on several implementations of an interface or in several configurations. For different inputs of one function, use blocks, or a loop when every input has the same check.

### Assertions in tests

Examples of assertions that fit on one line only after the inputs or the expected value move into local variables:

```cpp
// BAD
EXPECT_EQ(parseRange(" 10 - 20 ", Options{.trim = true, .strict = false}),
          (Range{.begin = 10, .end = 20}));

// GOOD
const auto paddedRange = " 10 - 20 ";
const Options lenient{.trim = true, .strict = false};
const Range expected{.begin = 10, .end = 20};
EXPECT_EQ(parseRange(paddedRange, lenient), expected);
```

```cpp
// BAD
EXPECT_TRUE(rng::all_of(order.items(),
                        [](const Item& item) { return item.price() > 0; }));

// GOOD
const auto hasPrice = testing::Property(&Item::price, testing::Gt(0));
EXPECT_THAT(order.items(), testing::Each(hasPrice));
```

A failed assertion must show the values, not only `false`. Use `EXPECT_TRUE` only for a single `bool`. Check a range or a string with a matcher, such as `EXPECT_THAT(ids, testing::Contains(4))`. Matchers come from gMock. If the test target does not link it, propose adding it in your answer.

When assertions run in a loop, start its body with `SCOPED_TRACE(input)`, so that a failure names the input. Do the same in a helper that several places call.

Compare computed floating-point values with `EXPECT_DOUBLE_EQ` or `EXPECT_FLOAT_EQ`. Use `EXPECT_NEAR` when the expected value is zero or the algorithm is approximate. Take its error bound from the precision that the caller needs, not from the difference that the test shows.

### Test fixtures

Initialize the members of a fixture where you declare them or in its constructor, not in `SetUp()`. Use `SetUp()` only when the setup needs `ASSERT_*`, which does not compile in a constructor. Keep state that tests change in the fixture, not in a global variable: gtest creates a new fixture for each test, and a global variable carries changes from one test to the next.

### Mocks in tests

Set what a mock returns with `ON_CALL` on a `NiceMock`. Use `EXPECT_CALL` only when the call itself is the behavior under test, such as a message that must be sent. Why: `EXPECT_CALL` also fixes the number of calls, so a refactoring that keeps the result breaks the test.

Do not mock a class of a third-party library: the mock repeats your assumptions about the library, and the test stays green when they are wrong. Use the real class in the test. When that is not possible, propose a thin interface of the project around it, and mock that interface.

### Unused values

Mark a variable or a parameter that is unused in some builds with `[[maybe_unused]]`, not with `(void)x;`. Drop the name of a parameter that is never used.

### `switch` over a closed enum

In a `switch` over a closed enum, list every enumerator and write no `default:`. Enable `-Werror=switch` in GCC and Clang, or `/we4062` in MSVC. If the build lacks the flag, propose adding it in your answer.

### Special member functions

Enable the clang-tidy check `cppcoreguidelines-special-member-functions`. If the build lacks it, propose adding it in your answer.

### Include paths

Write an `#include` path from an include directory, never with `../`. Include a header of another target through its public include directory. Include a private header of the same target by a path from the target directory.

Why: a `../` path breaks when the including file moves, and it reaches into another component without linking to it, so the dependency is invisible in the build.
