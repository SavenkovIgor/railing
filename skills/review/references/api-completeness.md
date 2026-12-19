# API completeness

Read each class that the change adds or changes, with its callers and tests. Check the public
API of the class as a whole, not only the changed lines:

- A class that stores entities offers each operation its callers need: create, read, update,
  and delete. It offers a bulk form where callers loop over the single one
- A destructive operation reports its outcome, such as `not found`, instead of failing in
  silence
- A bulk delete takes an explicit confirmation from the caller, such as a token or a separate
  method name, so that a slip of one argument does not erase every entity

Write the scenario of each gap: the caller that needs the missing operation, and the workaround
it forces. For example, with no update, a caller deletes and re-creates a user and loses its
history. Drop a gap that no caller and no stated intent needs.
