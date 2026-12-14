# Python Best Practices

- `Scripts` - Python files that you run directly from the command line
- `Modules` - Python files that other Python files import. You do not run them directly

## Style

- Follow the PEP 8 style guide
- Use 4 spaces for indentation
- Sort imports with the command of the IDE that organizes imports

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

## Script structure and requirements

Organize a script by the following pattern. Leave out its comments.

If the script takes no arguments:

```python
#!/usr/bin/env python3
import sys

def main(args: list[str]) -> int:
    # Main function code
    return 0

if __name__ == '__main__':
    sys.exit(main(sys.argv))
```

With this structure, tests can call `main`, and the shell gets an explicit return code.
The script also has one clear entry point, so other tools and scripts can call it.

If the script parses arguments, use this extension of the pattern:

```python
#!/usr/bin/env python3
import sys
import argparse

def main(args: argparse.Namespace) -> int:
    # Main function code
    return 0

if __name__ == '__main__':
    arg_parser = argparse.ArgumentParser()
    # Configure the parser here, to keep the syntax of the arguments
    # apart from the main logic
    args = arg_parser.parse_args()
    sys.exit(main(args))
```

Make the script executable with `chmod +x` and commit the mode.
`git ls-tree HEAD <path>` must show `100755`.

## Module structure and requirements

- In a module, use a `main` function only for unit tests
