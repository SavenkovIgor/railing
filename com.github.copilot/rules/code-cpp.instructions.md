---
name: C++ Coding Style
applyTo: "**/*.{cpp,hpp,cppm,ipp,h,cc}"
---

# C++ coding style

## Core principles

```cpp
// BAD: Easy to use incorrectly
class Buffer {
    // Based on data type impossible to distinguish between 1 char and char array
    char* data;
    size_t size;
public:
    Buffer(size_t size) : data(new char[size]), size(size) {}
    char* getData() { return data; }  // Raw pointer exposed
    size_t getSize() { return size; }  // c++ standard has clear reserved names for size operations
    // No destructor - memory leak! And zero/three/five rule violation
};

// GOOD: Hard to use incorrectly. Internal structure is protected and hidden
class Buffer {
    // Proper data type explicitly indicates it is a buffer of characters
    vector<char> data;
public:
    Buffer(size_t size) : data(size) {}

    // Fast access - precondition: index < size(), no bounds check
    char& operator[](size_t index) {
        assert(index < data.size());
        return data[index];
    }

    const char& operator[](size_t index) const {
        assert(index < data.size());
        return data[index];
    }

    // Safe access - returns nullopt on out-of-range (char is trivially copyable, copy is fine)
    std::optional<char> at(size_t index) const {
        if (index >= data.size())
            return std::nullopt;
        return data[index];
    }

    size_t size() const { return data.size(); }  // Naming consistent with standard library
    char* rawData() { return data.data(); }  // Explicit name when raw access needed
};
```

### Principle of least astonishment

- Use the operators and patterns that a C++ developer expects.

```cpp
// BAD: Unexpected behavior and poor error messages
class Vector3 {
    float x, y, z;
public:
    Vector3 multiply(const Vector3& other) {  // Expected operator* instead
        return Vector3{x * other.x, y * other.y, z * other.z};
    }

    // using int for index allows negative indices and almost always wrong
    // in contemporary C++ code
    float get(int index) {
        // Throws too generic exception
        if (index < 0 || index > 2) throw runtime_error("Error");
        // UB access to y and z components
        return (&x)[index];
    }
};

// GOOD: Intuitive interface with clear error messages
class Vector3 {
    float x, y, z;
public:
    // Use operator* for multiplication because it is expected by developers
    // and supports natural syntax
    Vector3 operator*(const Vector3& other) const {
        return Vector3{x * other.x, y * other.y, z * other.z};
    }

    // Standard array-like access
    // size_t limits the index to >= 0 so we don't need to check
    // for negative indices - it is guaranteed by the type system
    float operator[](size_t index) const {
        switch (index) {
            case 0: return x;
            case 1: return y;
            case 2: return z;
            // Precondition: index must be 0, 1, or 2
            default: std::unreachable();  // Clear indication of invalid index, no exceptions needed
        }
    }

    // Behaves like built-in types
    bool operator==(const Vector3& other) const = default;
};
```

## Design standards

### Naming conventions

#### Function names

- Write a well-known abbreviation in camelCase, such as `setHtml`, not `setHTML`.
- Use the `get` prefix only for an explicit owning copy of a non-trivial member, such as `getTitle()`. Member accessor naming defines it.

```cpp
// BAD: Non-descriptive and inconsistent naming
class Document {
    void proc();           // What does this process? Unnecessary abbreviation
    void setHTML(string);  // Inconsistent capitalization
    int getSize();         // Getter with get prefix, wrong return type and inconsistent with std lib
    void changeTitle();    // Inconsistent with setter pattern
    void openDocument();   // Redundant class name in method name
};

// GOOD: Descriptive and consistent naming
class Document {
    void processContent();                // Clear, not shortened name
    void setHtml(string_view content);  // Consistent with camelCase and abbreviation rules
    size_t size() const;                    // Consistent with standard library naming conventions and dont have get prefix
    void setTitle(string_view title);  // Valid marker for setter
    void open();                          // No class name prefix to avoid redundancy like `Document::openDocument`
};
```

#### Function arguments

- Group arguments with type aliases or structs.
- Prefer `std::string_view` over `const std::string&` for a read-only string argument. It accepts `std::string`, string literals, and substrings without an allocation.

```cpp
// BAD: Too many arguments and confusing order
void createWindow(bool resizable, int32_t x, int32_t y, string title, int32_t width, int32_t height, bool visible) {
    // Which size parameter is which?
}

// GOOD: Logical order, grouped parameters and default values
struct WindowConfig {
    string title;
    int32_t x, y;
    int32_t width, height;
    bool resizable = true;
    bool visible = true;
};

void createWindow(const WindowConfig& config) {
    // Clear and extensible
}

// GOOD: For simple, well-known cases of arguments
void setSize(int32_t width, int32_t height) {
    // This is intuitive and expected
}
```

```cpp
// BAD: Inconsistent argument order across similar functions
void copyFile(string_view source, string_view destination, bool overwrite);
void moveFile(bool overwrite, string_view destination, string_view source);

// GOOD: Consistent argument order
void copyFile(string_view source, string_view destination, bool overwrite = false);
void moveFile(string_view source, string_view destination, bool overwrite = false);
```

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

Give a member a setter `setObj(view)` only when no argument value can break the class invariant. This covers a direct break and a break through a pointer or a reference that the member keeps. Change the members of an invariant with one operation that keeps it.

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

#### Variable and path naming

- Hold a path in `fs::path`, not in `string`.
- End the name of a path variable with a suffix for its kind: `Dir` for a directory, `File` for a file, and `Filename` for a bare name. Use the `Path` suffix when the kind is not obvious.
- Put the suffix after a word that names the content, such as `configDir`. Do not use the suffix alone as a name, such as `fs::path dir`.

```cpp
// BAD: Unclear path naming, bad type usage
string data = "/home/user/documents";
string info = "config.json";
string location = "/tmp/cache/";

// GOOD: Clear path naming
fs::path documentsDir = "/home/user/documents";
fs::path configFile = "/home/user/config.json";
fs::path configFilename = "config.json";
fs::path cachePath = "/tmp/cache/";
```

### ID types

Use a strong type for an ID instead of a bare integer, such as `StrongType<UserIdTag, int32_t>`, so that the IDs of different entities do not mix.

## Implementation guidelines

### Consistent return types

```cpp
// BAD: Inconsistent API patterns within the same class
class FileManager {
    // Naming duplication between class and methods
    // Non-specific argument types
    bool openFile(string path);          // Returns bool
    File* createFile(string path);       // Returns pointer
    void deleteFile(string path);        // Returns void
    int moveFile(string fromPath, string toPath); // Returns int (error code).
};

// GOOD: Consistent error handling and return patterns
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

When the project has not chosen an error reporting channel, do not throw exceptions from an API.
An exception breaks the flow of the program, so the code is harder to reason about.
A caller can also ignore an exception until it is too late.
Return `std::expected`, or `std::optional` when the function can legally return nothing.
If `std::expected` is not available, return `std::variant<T, ErrorType>`.

```cpp
// BAD: Unhelpful error messages and unclear failure modes
class Database {
    bool connect(string connectionString) {
        // Returns false with no indication of what went wrong
        return false;
    }

    void executeQuery(string sql) {
        // Can fail silently or throw generic exception
        throw runtime_error("Query failed");
    }
};

// GOOD: Clear error messages with actionable guidance
class Database {
    enum class ConnectionResult {
        Success,
        InvalidConnectionString,
        NetworkError,
        AuthenticationFailed
    };

    ConnectionResult connect(string_view connectionString) {
        // Clear indication of what went wrong
        if (connectionString.empty()) {
            return ConnectionResult::InvalidConnectionString;
        }
        // ... other checks
        return ConnectionResult::Success;
    }

    struct SuccessQueryResult {
        vector<Row> data;
    };

    std::expected<SuccessQueryResult, string> executeQuery(string_view sql) {
        if (sql.empty()) {
            return std::unexpected{"SQL query cannot be empty. Provide a valid SQL statement."};
        }
        // ... execute query
        return SuccessQueryResult{data};
    }
};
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
// BAD: 1999 ms silently becomes 1 s; the unit is lost in an int
auto seconds = std::chrono::duration_cast<std::chrono::seconds>(elapsed);
void wait(int timeoutMs);

// GOOD
auto seconds = std::chrono::round<std::chrono::seconds>(elapsed);
void wait(std::chrono::milliseconds timeout);
```

### Const correctness

- Enable the clang-tidy checks `misc-const-correctness` and `readability-make-member-function-const`. If the build lacks them, propose adding them in your answer.
- Fix a missing `const` where it is missing instead of hiding it with `mutable` or `const_cast`. `mutable` stays for members that are not part of the observable state, such as a mutex or a cache.

### Namespaces

- Put all internal helpers of a `.cpp` file into one anonymous namespace at the top, after the includes, so the reader finds them in one place.
- Enable the clang-tidy check `modernize-concat-nested-namespaces`. If the build lacks it, propose adding it in your answer.
- In a test `.cpp` file, shorten a repeated namespace qualifier longer than 10 characters, `::` included, with `using namespace`. Put the directive at file scope. When the change adds a function to an existing file, put it inside that function.

### The `std::` prefix

The `std::` prefix makes every line longer and harder to read. Drop it only in these cases:

- Write the fixed-width integer types, `size_t`, `ptrdiff_t`, `intptr_t`, and `uintptr_t` without `std::`. The headers `<stdint.h>` and `<stddef.h>` guarantee these global names.
- Write `char8_t` without `std::`. It is a keyword, and `std::char8_t` does not exist.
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

### Assertions in tests

Fit each assertion on one line. Compute the inputs and the expected value before the assertion, in local variables named after the scenario they represent.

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
ASSERT_TRUE(rng::all_of(order.items(),
                        [](const Item& item) { return item.price() > 0; }));

// GOOD
const auto hasPrice = [](const Item& item) { return item.price() > 0; };
ASSERT_TRUE(rng::all_of(order.items(), hasPrice));
```

### Unused values

Mark a variable or a parameter that is unused in some builds with `[[maybe_unused]]`, not with `(void)x;`. Drop the name of a parameter that is never used.

### `switch` over a closed enum

In a `switch` over a closed enum, list every enumerator and write no `default:`. Enable `-Werror=switch` in GCC and Clang, or `/we4062` in MSVC. If the build lacks the flag, propose adding it in your answer.

### Special member functions

Enable the clang-tidy check `cppcoreguidelines-special-member-functions`. If the build lacks it, propose adding it in your answer.

### Include paths

Write an `#include` path from an include directory, never with `../`. Include a header of another target through its public include directory. Include a private header of the same target by a path from the target directory.

Why: a `../` path breaks when the including file moves, and it reaches into another component without linking to it, so the dependency is invisible in the build.
