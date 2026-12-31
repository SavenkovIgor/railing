# Railing

Engineering guardrails that keep AI coding agents on track.

## VS Code first

The plugin follows the [Agent Plugins](https://agent-plugins.org) standard where it can, but other
vendors have not yet adopted the standard. Rules and agents live in `com.github.copilot/`,
the only directory VS Code reads them from, so the plugin is VS Code first. Skills are plain
`SKILL.md` files and travel to other agents more easily than rules do.

To install the railing plugin in VS Code, open this URL:

`vscode://chat-plugin/install?source=SavenkovIgor/railing&plugin=railing&harness=copilot`

The URL installs the plugin and a marketplace that lists only this plugin.

To update the plugin, run this command in a Copilot chat:

```text
/plugin update railing@railing
```

## Contents

```text
├── plugin.json                                  plugin name, version, description, Agent Plugins schema
├── marketplace.json                             marketplace listing that lets VS Code install the plugin
├── com.github.copilot/                          the only directory where VS Code reads rules and agents
│   ├── agents/
│   │   ├── controller.agent.md                  owns the task, runs planner, coder, and reviewer
│   │   ├── planner.agent.md                     turns a brief into a plan
│   │   ├── coder.agent.md                       implements a plan
│   │   ├── reviewer.agent.md                    checks a change against its task
│   │   ├── inspector.agent.md                   runs one check of a skill, read-only
│   │   ├── verifier.agent.md                    runs one check of a skill with the build and the tests
│   │   ├── researcher.agent.md                  experimental, researches a question and reports options
│   │   └── gilfoyle.agent.md                    blunt code review and analysis
│   └── rules/
│       ├── global.instructions.md               general agent behavior and workflow guidance
│       ├── git.instructions.md                  how the agent splits work into commits
│       ├── tools.instructions.md                how the agent calls tools in the Copilot harness
│       ├── issues.instructions.md               scope of one issue in any tracker
│       ├── system-layout.instructions.md        default places of skills, instructions, and plugins
│       ├── naming.instructions.md               default names of OS, architecture, build type, environment, and artifacts
│       ├── code.instructions.md                 shared coding principles for C++, Python, JavaScript, TypeScript
│       ├── code-cpp.instructions.md             C++ coding style
│       ├── code-py.instructions.md              Python coding style
│       ├── markdown.instructions.md             formatting checks for all *.md files
│       ├── prose.instructions.md                how developer-facing prose reads, in all *.md files
│       ├── harness.instructions.md              where a rule of an AI context file lives and how it is phrased
│       ├── notes.instructions.md                path, task ID, and language of agent-written notes in notes/
│       └── plan.instructions.md                 how a plan in notes/ changes: in place, with no history
└── skills/
    ├── clang-format/                            add clang-format to a repository, format old code, choose and pin the version
    ├── comments/                                sort unanswered comments of a task, draft replies in the chat
    ├── compress/                                delete repeats and propose shorter wording in one markdown file
    ├── daily-work-digest/                       recall yesterday from the tracker, draft today's plan
    ├── debug-context/                           inspect the initial AI context state
    ├── decision-flow/                           walk through open decisions in short rounds of questions
    ├── design-system/                           create or audit design systems
    ├── engineering-maturity/                    rank missing engineering practices by return on effort
    ├── exploration-graph/                       keep a graph of hypotheses, checks, results, and conclusions
    ├── init-context/                            read the current task and its linked docs, summarize them
    ├── init-project/                            write the project instructions file: tracker, workflow, commands, CI, harness folders, project map, glossary
    ├── migration-skills/                        create skills for codebase migrations
    ├── network-graph/                           draw domains, subdomains, ports, and API endpoints as a graph
    ├── poke/                                    reprimand for console abuse, redo the step by the rules
    ├── reflect/                                 propose context improvements after a task
    ├── review/                                  review a change against its intent, report only
    ├── run/                                     execute a plan or a review, then review the result
    ├── tldr/                                    shorten the last answer or markdown file 3 to 5 times
    ├── to-issues/                               convert plans and discussions into tracker issues
    └── tour/                                    explain a codebase: one-page map, then a drill into one area
```

## File links

The diagram shows which rule and skill files depend on which. A solid arrow means "links to". A dashed arrow means that the `applyTo` scope of the file lies inside the scope of the target, so both attach together.

```mermaid
flowchart TD
    subgraph SK["Skills"]
        CP["skill: compress"]
        EG["skill: exploration-graph"]
        RF["skill: reflect"]
        RV["skill: review"]
        RN["skill: run"]
    end

    subgraph IN["Instructions"]
        NT["instruction: notes"]
        CF["instruction: harness"]
        PR["instruction: prose"]
        MD["instruction: markdown"]
    end

    RN --> RV
    RV --> PR
    RV --> MD
    CP --> PR
    EG --> NT
    NT -.-> PR
    NT -.-> MD
    RF --> CF
    CF -.-> PR
    CF -.-> MD
```
