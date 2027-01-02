---
name: Coding Style
applyTo: '**/*.{h,hpp,cc,cpp,cppm,ipp,py,js,ts}'
---

# Coding style

- Write a comment in code only for a fact that names, types, assertions, or tests cannot express
  - Treat every comment as code that failed to be concise. A reviewer reads it against its author and first tries to replace it with code
  - ✘ `// increase the retry counter` above `++retries;`, ✔ `// the server drops the first request after a reconnect`
  - Tool directives such as `# noqa` or `// NOLINT` are not comments for this rule
  - Docstrings and doc comments are comments for this rule
- A check function verifies one condition on the inputs it owns and nothing outside its scope. Checks then compose into a sequence of validators without repeating each other, for example in the constructor of a validated type
- Prefer explicit over implicit: make dependencies, side effects, and control flow visible at the call site
- Prefer deterministic over stochastic code. Use randomness only when the feature requires it, and make it explicit and seedable
  - *Deviate when:* ML/AI training, fuzzing, generative features
- Prefer stateless over stateful: a function or a component derives its output only from its inputs
  - *Deviate when:* caches (performance), sessions, streaming protocols
  - A cache that grows from external input (requests, files, user data) has a size limit or an eviction policy
- Prefer idempotent operations: the same operation run several times produces the same result as one run
  - *Deviate when:* intentional side-effectful operations (financial transactions, hardware I/O)
- Fail fast: detect and surface errors as close to their source as possible
- Write bitmasks as binary literals with digit separators (`0b0111'0000` in C++, `0b0111_0000` in Python), not hex, when the bit layout matters
- Never skip or weaken these: input validation at trust boundaries, error handling that prevents data loss, security measures, accessibility basics, or anything explicitly requested

## 1. Think Before Coding

Surface assumptions and tradeoffs.

Before you implement:
- State your assumptions explicitly
- If a simpler approach exists, say so. Object when you have a reason
- Question the requirement itself: sometimes the best version of a task is to skip it. Say so when it is

## 2. Simplicity First

Minimum code that solves the problem. Nothing speculative.

Before you write new code, take these steps in order. Stop at the first step that works:

1. Does this task actually need to exist? (YAGNI) → if not, skip it and say why
2. Does the standard library solve it? → use it before anything else
3. Can a native platform feature handle it? → use the built-in instead of reimplementing
4. Does an already-installed dependency cover it? → reuse it instead of a new dependency
5. Can it be one line of code? → write the one-liner
6. Only then write the smallest implementation that works

Propose a new dependency only when steps 1-5 do not solve the task and your own implementation would cost more to maintain or be less safe, such as cryptography or time zones. Ask the user before you add it.

Additional constraints:
- No abstractions for single-use code
- No "flexibility" or "configurability" that wasn't requested
- No error handling for impossible scenarios
- Prefer deleting over adding: if the removal of a branch, a flag, or a special case solves the problem, remove it instead of adding code. This covers only the code that your change touches. §3 governs unrelated code

## 3. Surgical Changes, Engineering Proposals

Change only what you must. Clean only your own code. Propose improvements when necessary.

When editing existing code:
- Leave adjacent code, comments, and formatting as they are. Point out the parts below the standards
- Refactor working code only on request. Propose a refactor when you see a clear improvement
- Match the existing style, even if you would write it differently. Bad style is still a code smell

When your changes create orphans:
- Remove the imports, variables, and functions that YOUR changes made unused
- Keep pre-existing dead code and point it out for a later cleanup

The test: every changed line traces directly to the user's request

## 4. Goal-Driven Execution

Define success criteria. Loop until verified.

Turn each task into a goal that you can verify:
- "Add validation" → "Write tests for invalid inputs, then make them pass"
- "Fix the bug" → "Write a test that reproduces it, run it and see it fail, then fix the code until it passes"
- "Refactor X" → "Ensure tests pass before and after"

For multi-step tasks, state a brief plan:
```text
1. [Step] → verify: [check]
2. [Step] → verify: [check]
3. [Step] → verify: [check]
```

Clear success criteria let you loop without help. You can still ask questions when you are stuck.

## 5. Surface conflicts between approaches

If two patterns or paradigms contradict each other, pick one and state your choice.
Explain why. Mark the other in the code for a later cleanup.

## API design

Make an API easy to use correctly and hard to use incorrectly: a developer does the right thing by default, with minimal thought or memorization.

> If developers are smart, motivated, have experience with programming, are willing
> to read documentation, and want to succeed - yet they still fail to use
> your API correctly, it's the API's fault, not theirs.

### Least astonishment

- Review the names of functions, classes, and endpoints: guess what a developer expects and compare the names with that guess
- Write error messages that tell the developer what to do next
- Follow the naming of the standard library when naming new types
- Make custom types behave like built-in types

### Names

- Do not repeat the class name in a method name
- Do not repeat the type of an argument in its name when the type is obvious
- Write a well-known abbreviation as an ordinary word, not in capitals
- Do not prefix a cheap read with `get`

### Arguments

- Order arguments by how often they are used, most common first
- Keep the argument order the same across similar functions
- Group related arguments into one type
- Use at most 4 arguments in a function
- Use two or more arguments of the same type only in well-known cases such as width and height. In other cases, give them distinct types or group them

### Path variables

- Name a variable that holds a directory with the suffix `dir`, a full path to a file with `file`, and a file name without a path with `filename`
- Use the suffix `path` only for a variable that holds a directory or a file, depending on the algorithm. Treat it as a last resort and a sign that the algorithm needs a second look
- Put the suffix after a word that names the content, such as `configDir`. Do not use the suffix alone as a name, such as `dir`

### API completeness

- When you add or change an entity, check which CRUD operations (create, read, update, delete) its API has, and propose the missing ones instead of adding them
- Protect destructive operations or mark them clearly

### Failures

- Report errors with a union of the value and the error, such as `expected` or `T | Error`. Use `optional` (`T | None`) when the only outcome besides the value is a legal absence of it. A missing value is not an error, so `optional` sits next to `expected` in one API
- When the language has no such union, return the value and the error together in a struct or a tuple. Use an out argument only when an external interface dictates it
- Use exceptions only when the project requires them and explicitly forbids every other channel. Exceptions in the existing code are not such a requirement
- Catch an exception of a library at the call and turn it into an error value
- A function reports each expected failure through only one channel. It does not also signal the same failure with a flag or a sentinel value
- Every method of one API reports errors through the same channel. For example, no method returns an error code or throws an exception next to methods that return `expected`. A consistent return type helps, but the shared error channel matters more
  - A class that already throws is the only other case for exceptions: a new method in it throws too. Suggest the conversion of the whole class to error values as a separate change
  - A new class or module returns error values from the start, even next to code that throws

Why: an exception jumps out of the normal flow, and a caller can miss it until it is too late. A second channel for the same failure causes bugs both in the function and in its callers.

### Successful path and common tasks

- Check that the successful path is the obvious one
- Check that a common task through the API is straightforward

## Code organization

- Keep modules free of cyclic dependencies

## Domain modeling

Make invalid states impossible to express in types: model a set of mutually exclusive states as one enum or variant, not as independent flags.

```text
✘ isLoading: bool, hasError: bool    isLoading and hasError can both be true
✔ state: Loading | Failed | Ready    only the valid states exist
```

Hold a value that has its own format or rules, such as a file path, an IP address, a URL, a duration, or an ID, in a type made for it, not in a string or a bare number.

Put state and the functions that keep it valid into one type. Create such a type when one of these signs holds:

- Several functions read and change the same state, such as a global variable or a structure that each of them takes as an argument
- Several functions rely on the same condition between values, and each of them checks it or trusts the caller to keep it
- The caller must call several functions in a fixed order on the same state

When a group of values only travels through several functions together and has no such condition, make it a plain data type.

Keep a function outside the type when it uses no state of the type, or when it needs only the public member functions of the type. Group such functions in a module or a namespace. Split a type when its functions fall into groups that use different members.

An invariant is a condition on the members of an object that every public member function relies on without checking it:

- The constructor establishes the invariant and returns an object that is ready to use. When it cannot, construction fails with an error. With a separate `init()` or `isValid()`, the object can exist in an unusable state: every caller must remember the call, and every member function must check the state. Add a separate initialization method only when the code cannot avoid it
- Every public member function keeps the invariant on each exit, an exit by exception included, so the invariant also holds on entry to the destructor
- Inside a member function the invariant can break. Restore it before the function calls a public member function of the same object, a callback, or a virtual function. Each of them can observe the object
- A setter exists only for a member outside the invariant, or checks the invariant and rejects a value that breaks it

```text
✘ Range with setMin() and setMax()    setMin(10) while max is 5 breaks min <= max
✔ Range with setBounds(min, max)      one call checks min <= max
```

## Logging

Choose the level of each log call by who reads the message and what they must do:

- `fatal`: the application stops on purpose, because continuing risks something worse than a stop, such as damage to user data or a security breach. For: users, developers, support
- `error`: an operation or a feature failed and gave no result, but the rest of the application keeps working. For: users, developers, support
- `warning`: something unexpected happened, and the code recovered: a retry, a fallback, or a result of lower quality. For: users, developers, support
- `info`: a rare important lifecycle event: start, stop, a changed configuration. For: users, developers, support
- `debug`: decisions and state at key points. For: developers
- `trace`: the step-by-step flow of execution. For: developers

A message for users and support names the effect and what to do, in domain terms, without class names or internal IDs.
A message for developers only can name functions, variables, and raw values.

An expected outcome that the code handles is not an error: ✘ `error: cache miss for key 42`, ✔ `debug: cache miss for key 42`

On a hot path (a loop over items, a per-frame or per-packet handler), log at `debug` or `trace` only: ✘ `info: packet received` for each packet, ✔ `trace: packet received`

## Tests

- When several tests check only one function, merge them into one test and name it after that function
- Keep a test that checks shared state through several functions, such as the state of a class, separate. Name it after the scenario
- Group the cases inside a test by meaning or by edge case, and name the behavior that each group checks
- Test the success case and the failure cases
- Expected values in tests come from literals or an independent implementation, never from the code under test. A test that recomputes the result with the same formula mirrors the implementation and cannot fail
- Production code does not check whether a test runs: with such a branch, the test skips the real path. Pass in what the test has to replace, such as a network client or a directory. When that is not possible, add a method that only tests call and end its name with `ForTesting`
- Test a class through its public interface. Do not call its private members from a test, and do not open them for a test with `public` or `friend`. When private logic needs its own tests, move it into a separate class or function and test that
- Fit each assertion on one line. When it does not fit, compute its inputs or its expected value before it, in local variables named after the scenario they represent
- Reuse the same variable names in groups of cases with the same structure. The name of the group already states the scenario
- When a test fails, fix the code. Change its expected value, skip it, or delete it only when the intended behavior changed, and name that change in your answer
