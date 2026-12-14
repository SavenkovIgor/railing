# Python Best Practices

- `Scripts` - Python files that you run directly from the command line
- `Modules` - Python files that other Python files import. You do not run them directly

## Style

- Follow the PEP 8 style guide
- Use 4 spaces for indentation
- Sort imports with the Organize Imports command of VS Code

## Type hints

- Keep the existing type hints of local variables
- Add type hints to the arguments and the return value of every function
- Consider a class that joins a family of related functions
- In type hints, use `list`, `dict`, and `tuple` instead of `List`, `Dict`, and `Tuple` from `typing`. Since Python 3.9, built-in types support generics, so these imports only add noise

## Language core and libraries

- Use Python 3 syntax and features
- Prefer the standard library. Add a third-party dependency only when the standard library cannot do the task
- Use the `pathlib` module for paths instead of `os.path` or strings
- In complex scripts, use the `logging` module instead of `print`

## Code organization

- Comment only complex or non-obvious code. Keep a docstring to one line, or omit it when the function name and type hints explain the function
- For an expected outcome, return `None` with a `T | None` return type instead of raising an exception. Raise an exception only for a rare, unexpected case

## Strings

- Format strings with f-strings
- When you build a `Path` from string literals, write one literal: `'a/b/c'` instead of `'a' / 'b' / 'c'`

## Script structure & requirements

Scripts should be organized using the following pattern (exclude comments):

For simple cases where no arguments are needed:

```python
#!/usr/bin/env python3
import sys

def main(args: list[str]) -> int:
    # Main function code
    return 0

if __name__ == '__main__':
    sys.exit(main(sys.argv))
```

This structure allows for better testability, making return codes explicit and usable in CLI.
It also provides a clear entry point for the script, and allows for easier integration with other tools and scripts.

If you need to parse arguments, you can use an extension of this pattern:

```python
#!/usr/bin/env python3
import sys
import argparse

def main(args: argparse.Namespace) -> int:
    # Main function code
    return 0

if __name__ == '__main__':
    arg_parser = argparse.ArgumentParser()
    # Parser configuration should be done here, so that separation between
    # argument syntax declaration and main logic is clear
    args = arg_parser.parse_args()
    sys.exit(main(args))
```

Also ensure the script has executable permissions (`chmod +x`) at git repo level
(Verify with `git ls-tree HEAD <path>` - should show `100755`)

## Modules structure & requirements

- In modules if a main function exists, it is reserved for unit tests
