---
name: Python Coding Style
applyTo: "**/*.py"
---

# Python coding style

## Scripts and modules

A script is a standalone file that you run directly from the command line, often with arguments.
A module is a file that other files import. It runs from the command line only for its own unit tests.

## Core principles

Make the API hard to use incorrectly and consistent with Python conventions.

```python
# BAD: Easy to use incorrectly
class Buffer:
    def __init__(self, size):
        self._data = [0] * size
        self._size = size

    def get_data(self):  # Exposes internal list directly
        return self._data

    def get_size(self):  # Unnecessary getter prefix
        return self._size

    def set_item(self, index, value):  # No bounds checking
        self._data[index] = value

# GOOD: Hard to use incorrectly, follows Python conventions
class Buffer:
    def __init__(self, size: int):
        self._data = [0] * size

    def __getitem__(self, index: int) -> int:
        if not 0 <= index < len(self._data):
            raise IndexError(f"Buffer index {index} out of range [0, {len(self._data)})")
        return self._data[index]

    def __setitem__(self, index: int, value: int) -> None:
        if not 0 <= index < len(self._data):
            raise IndexError(f"Buffer index {index} out of range [0, {len(self._data)})")
        self._data[index] = value

    def __len__(self) -> int:
        return len(self._data)

    @property
    def raw_data(self) -> list[int]:  # Explicit when raw access needed
        return self._data.copy()
```

### Principle of least astonishment

- Use Python operators and patterns, such as dunder methods and context managers.
- Name things by PEP 8.

```python
# BAD: Unexpected behavior and poor error messages
class Vector3:
    def __init__(self, x, y, z):
        self.x, self.y, self.z = x, y, z

    def multiply(self, other):  # Expected __mul__ instead
        return Vector3(self.x * other.x, self.y * other.y, self.z * other.z)

    def get(self, index):  # Throws generic exception
        if index > 2:
            raise Exception("Error")
        return [self.x, self.y, self.z][index]

# GOOD: Intuitive interface with clear error messages
class Vector3:
    def __init__(self, x: float, y: float, z: float):
        self.x, self.y, self.z = x, y, z

    def __mul__(self, other: "Vector3") -> "Vector3":  # Expected operator
        return Vector3(self.x * other.x, self.y * other.y, self.z * other.z)

    def __getitem__(self, index: int) -> float:  # Standard sequence access
        if not 0 <= index <= 2:
            raise IndexError(f"Vector3 index must be 0, 1, or 2, got: {index}")
        return [self.x, self.y, self.z][index]

    def __eq__(self, other: object) -> bool:  # Behaves like built-in types
        if not isinstance(other, Vector3):
            return NotImplemented
        return (self.x, self.y, self.z) == (other.x, other.y, other.z)

    def __repr__(self) -> str:
        return f"Vector3({self.x}, {self.y}, {self.z})"
```

## Design standards

### Error handling and return types

By default, a module returns an error value, such as `T | None`.
A module that defines an API can raise an exception for an exceptional case. Use a custom exception type for it.
A script raises no exceptions. It can catch an exception of a library and turn it into the exit code of `main`.
A script checks an invariant with `assert`.
Return a union type (`A | B`) or a dataclass when a result has several kinds or several fields.

```python
from dataclasses import dataclass

# Default: an error value
def find_user(user_id: int) -> User | None:
    return database.get_user(user_id)

# An API module: a custom exception for an exceptional case
class DatabaseError(Exception):
    pass

class SchemaVersionError(DatabaseError):
    def __init__(self, found: int, expected: int):
        super().__init__(f"Schema version {found}, expected {expected}")

def open_database(path: str) -> Database:
    db = Database(path)
    if db.schema_version != SCHEMA_VERSION:
        raise SchemaVersionError(db.schema_version, SCHEMA_VERSION)
    return db

# For a complex result: data only, with no success flag
@dataclass
class ProcessResult:
    message: str
    data: dict
```

### Naming conventions

#### Function names

- Use `snake_case` for functions and variables.
- Write a well-known abbreviation in lowercase, such as `set_html`.
- Expose a cheap read with the `@property` decorator.

```python
# BAD: Non-descriptive and inconsistent naming
class Document:
    def proc(self):           # What does this process? Unnecessary abbreviation
        pass

    def setHTML(self, content):  # Wrong case convention
        pass

    def get_size(self):       # Unnecessary getter prefix
        pass

    def change_title(self):   # Inconsistent with property pattern
        pass

    def open_document(self):  # Redundant class name in method name
        pass

# GOOD: Descriptive and consistent naming
class Document:
    def process_content(self):
        pass

    def set_html(self, content: str):
        pass

    @property
    def size(self) -> int:  # Property instead of getter
        return len(self._content)

    @property
    def title(self) -> str:
        return self._title

    @title.setter
    def title(self, value: str):
        self._title = value

    def open(self):  # No class name prefix
        pass
```

#### Function arguments

- Give every parameter a type hint.
- Write built-in generics, such as `list[int]`, and `T | None` in type hints.
- Import from `typing` only a construct that built-ins lack, such as `TypedDict` or `ClassVar`. A project that targets Python older than 3.9 imports generics from `typing` too, and older than 3.10 imports `Optional` and `Union`.
- Make an argument keyword-only when its value alone does not show its meaning at the call site, such as a `bool` flag.
- Group related arguments in a dataclass or a `TypedDict`.
- Keep one argument order across similar functions.

```python
from dataclasses import dataclass
from typing import TypedDict

# BAD: Too many arguments and confusing order
def create_window(resizable: bool, x: int, y: int, title: str,
                 width: int, height: int, visible: bool):
    pass

# GOOD: Using dataclass for configuration
@dataclass
class WindowConfig:
    title: str
    x: int = 0
    y: int = 0
    width: int = 800
    height: int = 600
    resizable: bool = True
    visible: bool = True

def create_window(config: WindowConfig):
    pass

# GOOD: For simple, well-known cases with keyword-only args
def set_size(*, width: int, height: int):
    pass

# GOOD: Using TypedDict for flexible configurations
class WindowOptions(TypedDict, total=False):
    resizable: bool
    visible: bool
    theme: str

def create_window(title: str, width: int, height: int,
                 *, x: int = 0, y: int = 0, **options: WindowOptions):
    pass
```

```python
# BAD: Inconsistent argument order across similar functions
def copy_file(source: str, destination: str, overwrite: bool):
    pass

def move_file(overwrite: bool, destination: str, source: str):
    pass

# GOOD: Consistent argument order, defaults for less common options
def copy_file(source: Path, destination: Path, *, overwrite: bool = False):
    pass

def move_file(source: Path, destination: Path, *, overwrite: bool = False):
    pass
```

#### Variable and path naming

- Use `pathlib.Path` for paths.
- Name a path by its kind: `_dir` for a directory, `_file` for a file, and `_filename` for a bare name.
- You can use the `_path` suffix in place of `_file`.

```python
from pathlib import Path

# BAD: Unclear path naming
data = "/home/user/documents"
info = "config.json"
location = "/tmp/cache/"

# GOOD: Clear path naming with pathlib
documents_dir = Path("/home/user/documents")
config_file = Path("/home/user/config.json")
config_filename = "config.json"
cache_dir = Path("/tmp/cache")
```

### API completeness

- Manage a resource with a context manager.

```python
from collections.abc import Iterator
from contextlib import contextmanager

# BAD: Incomplete API with unclear destructive operations
class UserManager:
    def add(self, user: User):     # Create only
        pass

    def get(self, user_id: int):   # Read only
        pass

    def remove(self, user_id: int):  # Destructive operation not protected
        pass

# GOOD: Complete CRUD API with protected destructive operations
from enum import Enum

class DeleteResult(Enum):
    SUCCESS = "success"
    NOT_FOUND = "not_found"
    PERMISSION_DENIED = "permission_denied"

class UserManager:
    # Create
    def add_user(self, user: User) -> bool:
        pass

    # Read
    def user(self, user_id: int) -> User | None:
        pass

    def users(self) -> list[User]:
        pass

    def find_users(self, **criteria) -> Iterator[User]:
        pass

    # Update
    def update_user(self, user_id: int, user: User) -> bool:
        pass

    # Delete
    def delete_user(self, user_id: int) -> DeleteResult:
        pass

    def delete_all_users(self, *, confirmation_token: str) -> int:
        if confirmation_token != "CONFIRM_DELETE_ALL":
            raise ValueError("Invalid confirmation token")
        return self._delete_all()

    # Context manager for batch operations
    @contextmanager
    def batch_operation(self):
        try:
            self._begin_batch()
            yield self
        finally:
            self._commit_batch()
```

## Implementation guidelines

### Consistent return types

Give similar methods of a class one return pattern: the same result type, or exceptions in all of them.

```python
# BAD: Inconsistent API patterns within the same class
class FileManager:
    def open_file(self, path: str) -> bool:          # Returns bool
        pass

    def create_file(self, path: str) -> 'File':      # Returns object
        pass

    def delete_file(self, path: str) -> None:        # Returns None
        pass

    def move_file(self, from_path: str, to_path: str) -> int:  # Returns int
        pass

# GOOD: Consistent error handling and return patterns
from enum import Enum
from pathlib import Path

class FileResult(Enum):
    SUCCESS = "success"
    NOT_FOUND = "not_found"
    PERMISSION_DENIED = "permission_denied"
    ALREADY_EXISTS = "already_exists"

class FileHandler:
    def create(self, path: Path) -> FileResult:
        pass

    def open(self, path: Path) -> FileResult:
        pass

    def move(self, from_path: Path, to_path: Path) -> FileResult:
        pass

    def remove(self, path: Path) -> FileResult:
        pass

    # Alternative: Use exceptions consistently
    # def open_file(self, path: Path) -> File:  # raises FileError
    # def create_file(self, path: Path) -> File:  # raises FileError

    @property
    def current_file(self) -> Path | None:
        return self._current_file
```

### Testing requirements

- Write tests with `pytest`. Name each test after the behavior that it checks.
- Test the success case and the failure cases.

### Common tasks

```python
# BAD: Complex setup for simple operations
class ConfigManager:
    def __init__(self):
        self._initialized = False

    def initialize(self, config_dir: str, app_name: str):
        # Complex initialization required before use
        self._initialized = True

    def set_config_value(self, section: str, key: str, value: str) -> bool:
        if not self._initialized:
            return False
        # ...

    def get_config_value(self, section: str, key: str) -> str:
        if not self._initialized:
            return ""
        # ...

# Usage: Complex and error-prone
config = ConfigManager()
config.initialize("/etc/myapp", "MyApp")
config.set_config_value("ui", "theme", "dark")

# GOOD: Simple interface for common operations
from typing import ClassVar

class ConfigManager:
    _instance: ClassVar['ConfigManager | None'] = None

    def __init__(self, config_dir: Path = Path("/etc/myapp")):
        self._config_dir = config_dir
        self._load_config()

    @classmethod
    def instance(cls) -> 'ConfigManager':
        if cls._instance is None:
            cls._instance = cls()
        return cls._instance

    @property
    def theme(self) -> str:
        return self.get_value("ui.theme", "light")

    @theme.setter
    def theme(self, value: str):
        self.set_value("ui.theme", value)

    def set_value(self, key: str, value: str) -> None:
        # Simple dot notation for nested keys
        pass

    def get_value(self, key: str, default: str = "") -> str:
        pass

# Usage: Simple and intuitive
ConfigManager.instance().theme = "dark"
```
