---
name: Coding Style
applyTo: '**/*.{h,hpp,cc,cpp,cppm,ipp,py,js,ts}'
---

# Coding style

- Readability and maintainability are primary concerns
- Write a comment in code only for a fact that names, types, assertions, or tests cannot express
  - Treat every comment as code that failed to be concise. A reviewer reads it against its author and first tries to replace it with code
  - ✘ `// increase the retry counter` above `++retries;`, ✔ `// the server drops the first request after a reconnect`
  - Tool directives such as `# noqa` or `// NOLINT` are not comments for this rule
- Prefer small, focused, pure functions. If a function needs a comment to explain what it does, consider a split
  - A check function verifies one condition on the inputs it owns and nothing outside its scope. Checks then compose into a sequence of validators without repeating each other, for example in the constructor of a validated type
- Give each class and function a single responsibility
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

Don't assume. Don't hide confusion. Surface tradeoffs.

Before you implement:
- State your assumptions explicitly. If something is unclear, stop, name it, and ask
- If multiple interpretations exist, present them - don't pick silently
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

Additional constraints:
- No features beyond what was asked
- No abstractions for single-use code
- No "flexibility" or "configurability" that wasn't requested
- No error handling for impossible scenarios
- Prefer deleting over adding: if the removal of a branch, a flag, or a special case solves the problem, remove it instead of adding code. This covers only the code that your change touches. §3 governs unrelated code
- If you write 200 lines and it could be 50, rewrite it

Ask yourself: "Would a senior engineer say this is overcomplicated?" If yes, simplify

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
  - Run the test before and after the fix, and read its output both times. Before the fix, it fails on the assertion that shows the bug, not on a build, import, or setup error. After the fix, the same test passes with no change to the test
- "Refactor X" → "Ensure tests pass before and after"

Expected values in tests come from literals or an independent implementation, never from the code under test. A test that recomputes the result with the same formula mirrors the implementation and cannot fail

For multi-step tasks, state a brief plan:
```text
1. [Step] → verify: [check]
2. [Step] → verify: [check]
3. [Step] → verify: [check]
```

Clear success criteria let you loop without help. You can still ask questions when you are stuck.
Keep a clear definition of "done" in mind as you work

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

- Name descriptively and concisely
- Keep names consistent within their context (class, namespace, module)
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

### API completeness

- When you add or change an entity, check which CRUD operations (create, read, update, delete) its API has, and propose the missing ones instead of adding them
- Protect destructive operations or mark them clearly

### Failures

- Report errors through the channel that the project uses: exceptions, `expected`/`optional`, or result codes
- A function reports each expected failure through only one channel. It does not also signal the same failure with a flag or a sentinel value

Why: the error reporting channel is a decision at the project level. A second channel for the same failure causes bugs both in the function and in its callers.

### Successful path and common tasks

- Check that the successful path is the obvious one
- Check that a common task through the API is straightforward

## Code organization

- Make code modular. Testability is a good proxy for modularity
- Give modules clear, intuitive APIs that are hard to misuse
- Keep modules free of cyclic dependencies

- A component is the smallest unit of code that is cohesive both logically and physically
- A package is the primary unit of code organization in a repository. It holds
related, cohesive files and specifies the dependencies between them.
- A dependency is a relationship between two components in which one cannot
work or compile without the other.

## Domain modeling

Make invalid states impossible to express in types: model a set of mutually exclusive states as one enum or variant, not as independent flags.

```text
✘ isLoading: bool, hasError: bool    isLoading and hasError can both be true
✔ state: Loading | Failed | Ready    only the valid states exist
```

An invariant is a condition on the members of an object that every public member function relies on without checking it:

- The constructor establishes the invariant. When it cannot, construction fails with an error. LLMs often add a separate `init()` or `isValid()` instead. Then every caller must remember the call, and every member function must check the state
- Every public member function keeps the invariant on each exit, an exit by exception included, so the invariant also holds on entry to the destructor
- Inside a member function the invariant can break. Restore it before the function calls a public member function of the same object, a callback, or a virtual function. Each of them can observe the object
- A setter exists only for a member outside the invariant, or checks the invariant and rejects a value that breaks it

```text
✘ Range with setMin() and setMax()    setMin(10) while max is 5 breaks min <= max
✔ Range with setBounds(min, max)      one call checks min <= max
```

## Logging

Choose the level of each log call by who reads the message and what they must do:

- `fatal`: an error after which the application cannot continue and stops. For users and developers
- `error`: an operation failed, someone has to act to fix it, and the application keeps running. For users and developers
- `warning`: something unexpected happened that can degrade a feature, but the application keeps working. For users and developers
- `info`: a rare lifecycle event that users and developers care about: start, stop, a changed configuration
- `debug`: detail a developer needs to diagnose a problem
- `trace`: the step-by-step flow of execution, for developers only

An expected outcome that the code handles is not an error: ✘ `error: cache miss for key 42`, ✔ `debug: cache miss for key 42`

On a hot path (a loop over items, a per-frame or per-packet handler), log at `debug` or `trace` only: ✘ `info: packet received` for each packet, ✔ `trace: packet received`
