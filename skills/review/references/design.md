# Design

Read the changed code with the code around it. Check names, API design, and code structure
against these rule files, each as a whole:

- Every instruction file whose `applyTo` matches a changed file: those of the project, of the
  user, and of this plugin
- The `best-practices` references that its
  [selection table](/skills/best-practices/SKILL.md#2-select-checks) picks for the
  changed files

Check these criteria on every changed file of code, whether a rule file matches or not:

- A reader can tell what a function does from its name, signature, and body, without a
  comment and without a read of its callees
- A function that needs a comment to explain what it does is split into smaller functions
- A function that computes a value has no side effects and reads no global state, unless the
  intent needs them
- Each class and function has one responsibility: one sentence without "and" describes it
- A name states what the entity holds or does, in the fewest words that stay clear.
  Filler words such as `data`, `info`, `manager`, or `helper` fail
- One concept has one name within its class, namespace, or module
- A test can create a new component without the setup of components that it does not use
- A module exposes only what its callers use, and keeps its helpers private
- The files of one component change together, and one package holds only related components
- A constructor returns an object that is ready to use. A separate initialization method, such
  as `initialize()` after the constructor, fails unless the code cannot avoid it. In C++, such a
  method breaks the object model: the object exists in an unusable state
- A common operation has its own short method, such as `setTheme("dark")`, instead of a generic
  call with section and key strings

If no rule file matches and the change has no code, list Design under `Not checked`.
