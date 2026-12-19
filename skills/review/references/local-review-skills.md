# Local review skills

- Find them in the skills list of the current context and in the skill directories of the
  project and the user: `.claude/skills`, `.github/skills`, `.agents/skills` and their `~/`
  counterparts
- Take a skill when its name or description says it reviews code or changes and its scope covers
  the target
- Skip `review` itself, and skip any skill that invokes `review`: it would loop
