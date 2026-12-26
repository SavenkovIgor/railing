# Design

Read the changed code with the code around it. Check names, API design, and code structure
against the references of the standards checks of `review` whose `When` glob matches the changed
files, each as a whole. Skip a dependency file of such a reference when it is an instruction file:
an instruction-file check of `review` owns it.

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
- An object with several states names them in one enum or variant. A hidden state machine fails:
  dependent flags and nullable fields with meaningless combinations, such as `paused` and
  `finished` both true. Independent flags, such as `visible` and `readOnly`, pass.
  Fix: name the states, keep the data of a state inside it, and change the state in one place
- A test can create a new component without the setup of components that it does not use
- A module exposes only what its callers use, and keeps its helpers private
- The files of one component change together, and one package holds only related components
- A common operation has its own short method, such as `setTheme("dark")`, instead of a generic
  call with section and key strings

If no reference matches and the change has no code, list Design under `Not checked`.
