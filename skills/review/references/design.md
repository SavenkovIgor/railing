# Design

Read the changed code with the code around it. Check these criteria on every changed file of code:

- A reader can tell what a function does from its name, signature, and body, without a
  comment and without a read of its callees
- A function that needs a comment to explain what it does is split into smaller functions
- A function that computes a value has no side effects and reads no global state, unless the
  intent needs them
- Each class and function has one responsibility: one sentence without "and" describes it
- A name states what the entity holds or does, in the fewest words that stay clear.
  Filler words such as `data`, `info`, `manager`, or `helper` fail
- One concept has one name within its class, namespace, or module
- A common operation has its own short method, such as `setTheme("dark")`, instead of a generic
  call with section and key strings

If the change has no code, list Design under `Not checked`.
