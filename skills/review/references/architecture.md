# Architecture

Read the changed code with the modules that it uses and the modules that use it. Check the
borders of components and modules, the dependencies between them, and the states that they
form together.

Check these criteria on every changed file of code:

- A test can create a new component without the setup of components that it does not use
- A module exposes only what its callers use, and keeps its helpers private
- The files of one component change together, and one package holds only related components
- A dependency between layers follows the direction that the project already uses
- Look for accidental state machines: flags, nullable fields, and checks that together form
  states that nobody named. Example: `started`, `paused`, and `finished`, where only some
  combinations make sense. For each one, propose to remove it, or to make it explicit: one enum
  or variant with named states, changed in one place
