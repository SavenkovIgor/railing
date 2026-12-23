# Tools

Run the formatter and the linter of the project in check mode on the changed files. Find them in
the project configs and the CI config. Report each failure as a finding.

If the project has no linter for a changed file type, run the default from this table. Run it from
the root of the repository, and replace `<config>` with the path of the config file.

| Files | Command | Config |
|-------|---------|--------|
| `*.md` | `uvx rumdl@0.4.3 check --no-cache --config <config> <changed files>` | [rumdl.toml](/skills/review/assets/rumdl.toml) of this skill |

If a command does not start, list it under `Not checked` and go on. If neither the project nor the
table has a tool for the changed files, write `Tools: none found`.
