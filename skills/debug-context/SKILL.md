---
name: debug-context
description: >-
  A manual debug command of the user. It prints a snapshot of the init state
  of the AI context: the instructions, commands, skills, MCP servers, and
  tools that the session loaded before the user typed anything.
disable-model-invocation: true
---

# Debug: AI Context Artifacts - Init State Snapshot

**Report only what your context holds now. Do not read files, search the codebase, call tools, or fetch external data.**

List every AI artifact in your context in the tables below.
The snapshot shows the **init state** of the chat session: the artifacts that the harness loaded before the user typed anything.

## Output Format

Print the tables below. If a category has no entries, print its table header and one row with `- none detected -`.

### Instructions and Rules

List the artifacts that shape behavior for all files or for a file pattern.
Examples are system prompts, `CLAUDE.md`, `.cursorrules`, and custom instructions.

| # | Name / File | Path | Location | Scope / applyTo | Content in Context? |
|---|-------------|------|----------|-----------------|---------------------|
| 1 | ...         | ...  | ...      | ...             | full / reference    |

Columns:

- Name / File - the display name or the filename.
- Path - the exact path that you know, relative to the repository or absolute. Write `injected` for content in the system prompt without a file path.
- Location - a value from *Path Location Taxonomy* in Notes.
- Scope / applyTo - a glob pattern, a directory, or `global`.
- Content in Context? - `full` if the text is in your context window, `reference` if only the path or the name is.

### Commands and Prompts

List the prompt templates that the user can invoke: `.prompt.md` files and slash commands.
A command expands into a prompt and has no conditions for activation.

| # | Name / File | Path | Location | Invocation | Content in Context? |
|---|-------------|------|----------|------------|---------------------|

Columns:

- Location - a value from *Path Location Taxonomy* in Notes.
- Invocation - the slash command name or the attachment method.
- Content in Context? - `full` if the text is in your context window, `reference` if only the path or the name is.

### Skills

List the knowledge bundles that activate on a condition.
A skill activates on a file type, an import, a keyword, or the context, or the user invokes it.
A skill differs from a command: it has activation logic, a lasting effect on behavior, or both.

| # | Skill Name | Path | Location | Activation Trigger | Active Now? | Content in Context? |
|---|------------|------|----------|--------------------|-------------|---------------------|

Columns:

- Location - a value from *Path Location Taxonomy* in Notes.
- Activation Trigger - `keyword`, `model-detected relevance`, `file-pattern`, `manual-only`, or `always-on`.
- Active Now? - `yes` if the content is loaded and affects behavior, `no` if the skill is available but inactive.
  Write `n/a` if the environment has no passive activation, and `unknown` if you cannot tell.
- Content in Context? - `full`, `reference`, or `not loaded`.

### MCP Servers and Extensions

List the external tool integrations, such as MCP servers and IDE extensions that expose tools.

| # | Server / Extension Name | Config Path | Location | Tools Exposed | Status |
|---|-------------------------|-------------|----------|---------------|--------|

Columns:

- Location - a value from *Path Location Taxonomy* in Notes.
- Tools Exposed - the names of the tools that you see now. If there are more than 5, list the first 5 and the count of the rest.
- Status - `connected`, `listed-only`, or `unknown`.

### Tools and Capabilities

List all tools of the session: built-in, deferred, and MCP tools.

| # | Tool Name | Source | Category | Availability |
|---|-----------|--------|----------|--------------|

Columns:

- Source - `built-in`, `deferred`, `mcp:<server-name>`, or `extension:<name>`.
- Category - `file`, `terminal`, `search`, `web`, `browser`, `planning`, `memory`, `scheduling`, `ide`, or `other`.
- Availability - `immediate` if you can call the tool now, `deferred` if you must fetch or activate it first, or `unknown`.

### Persistent State and Memory

List the persistent state that the session loaded on its own: file-based memory, conversation history, and cached context.

| # | Item | Path / Location | Location | Type | Content in Context? |
|---|------|-----------------|----------|------|---------------------|

Columns:

- Location - a value from *Path Location Taxonomy* in Notes.
- Type - `memory-index`, `memory-file`, `conversation-cache`, `settings`, or `other`.
- Content in Context? - `full`, `reference`, or `not loaded`.

### IDE and Workspace Context (if applicable)

List the IDE context: open files, the editor selection, terminal output, the problems panel, the git state, and environment metadata.
*If your environment is not an IDE, skip this table.*

| # | Context Item | Value / Path | Injected As |
|---|--------------|--------------|-------------|

Columns:

- Injected As - `full-content`, `path-reference`, or `metadata`.

### Workspace Task Definitions (if applicable)

List the tasks, run configurations, and build targets from workspace configuration files, such as `tasks.json`, `launch.json`, or `Makefile`.
*If you find no task definitions, skip this table.*

| # | Task Name | Source File | Type / Group | Content in Context? |
|---|-----------|-------------|--------------|---------------------|

Columns:

- Source File - the path of the configuration file.
- Type / Group - `build`, `test`, `run`, `lint`, `deploy`, or `other`.
- Content in Context? - `full` or `reference`.

### Environment and Isolation

List the runtime environment: the platform, the shell, the working directory, the isolation model, and the permission mode.
An isolation model is a worktree, a sandbox, or a container.

| # | Property          | Value                                                 |
|---|-------------------|-------------------------------------------------------|
| 1 | Platform          | ...                                                   |
| 2 | Shell             | ...                                                   |
| 3 | Working Directory | ...                                                   |
| 4 | Isolation Model   | ..., such as `git worktree`, `container`, or `none`   |
| 5 | Permission Mode   | ..., such as `auto-allow` or `prompt-per-tool`        |
| 6 | Git Branch        | ...                                                   |
| 7 | Git Status        | ...                                                   |

## Notes

- If you cannot determine a field with certainty, write `unknown` - do not guess.
- If a file path was mentioned anywhere in your context (system prompt, prior message,
  tool result), include it. If you know only the name but not the path, write `path unknown`.
- "Content in Context?" answers whether the **text body** of the artifact is in your
  context window right now, versus only its name or path being referenced.
- `IDE & Workspace Context` and `Workspace Task Definitions` are IDE-specific -
  omit them cleanly if not applicable,
  do not force-fill with unrelated data.
- For `Tools & Capabilities`, if there are more than ~30 tools, group MCP tools
  by server and list counts instead of individual rows.

### Path Location Taxonomy

Used in the Location column of any table with a file path. Pick the *most specific* matching value:

| Value        | Meaning                                                   | Typical paths                                          |
|--------------|-----------------------------------------------------------|--------------------------------------------------------|
| `repo`       | Inside the current git workspace / project                | `./`, relative paths inside workspace                  |
| `user`       | User home dir - personal config & dotfiles                | `~`, `%USERPROFILE%`, `AppData/Roaming` (user-level)   |
| `ide-ext`    | IDE extension installation directory                      | VS Code `extensions/`, Cursor extensions               |
| `ide-config` | IDE user-level config / settings (non-extension)          | `Code/User/`, `.cursor/`, `.vscode/` outside repo      |
| `agent`      | AI framework's own runtime storage                        | `/memories/`, session cache, Copilot workspace storage |
| `system`     | System-wide / global install paths                        | `/usr/`, `/etc/`, `Program Files/`                     |
| `injected`   | No real file - content embedded directly in system prompt | n/a                                                    |
