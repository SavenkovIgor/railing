---
name: Naming Defaults
applyTo: '**/*'
---

# Naming defaults

Default names for platforms, builds, and environments. Use them when you name a path, an artifact, a preset, or a CI job yourself.

- OS: `windows`, `linux`, `macos`
- Architecture: `x64`, `arm64`
- Build type: `debug`, `release`, `relwithdebinfo`
- Environment: `dev`, `test`, `stage`, `prod`. `test` is the config for automated tests, in CI or on a local machine
- Preset or build directory name: lowercase, joined with `-` in the order `<os>-<arch>-<build type>`, such as `linux-x64-debug`
- Artifact name: `<name>-<version>-<os>-<arch>[-<build type>].<ext>`, such as `railing-1.4.0-linux-x64.tar.gz`. Add `debug` to the name and omit `release`. Omit the environment: one artifact goes from `stage` to `prod`

Keep a name that a tool or a specification defines, such as `CMAKE_SYSTEM_NAME=Darwin`, `process.platform=win32`, or `GOARCH=amd64`. Follow a naming convention that the project already uses.

Why: agents name one platform in many ways, such as `win`, `windows`, and `win32`. Paths, artifacts, presets, and CI jobs then do not match each other.
