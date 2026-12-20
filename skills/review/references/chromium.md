# Chromium C++ guidelines

## Code style

- Prefer the existing patterns, components, and style of Chromium
- Follow the Google and Chromium C++ style guides consistently

## Best practices

- At the start of each method, add at least one `DCHECK` for each pointer member that the method accesses. The check catches use-after-free bugs early, in development and testing
- Avoid callbacks bound with `base::Unretained(this)`. Use the `WeakPtr` pattern: add `base::WeakPtrFactory<ClassName> weak_factory_{this};` to the class and bind callbacks with `weak_factory_.GetWeakPtr()`
- If a class uses `SEQUENCE_CHECKER`, apply it to all methods of the class

## KeyedService derived classes

- Do not store a class derived from `KeyedService` in `std::unique_ptr`. The keyed service factory manages the lifetime of the service. Use `raw_ptr` instead
- Reset each `raw_ptr` to another service in the `Shutdown()` method, not in the destructor. Otherwise the pointer dangles while the services shut down
