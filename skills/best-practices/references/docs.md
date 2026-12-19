# Documentation Validation

Check that each documentation file meets the principles below and matches the current state of the code.

Also check each file against every rule of these dependency files, and cite a finding against
one by the file and its heading:

- [markdown.instructions.md](/com.github.copilot/rules/markdown.instructions.md)
- [prose.instructions.md](/com.github.copilot/rules/prose.instructions.md)

## Evaluation Framework

### Key Documentation Principles

1. Clarity
   - CL1 Use language, terminology, and detail appropriate for the target audience.

2. Conciseness
   - CN1 Omit details that do not affect the reader's decision or next action.
   - CN2 Cover one specific topic or task in each document.
   - CN3 Handle edge cases without letting them dominate the main content.

### Documentation Categories (Diátaxis Framework)

Check that the documentation covers these categories:

1. Tutorials - Help new developers learn the project and start work.
   - TU1 Provide step-by-step instructions for new contributors.
   - TU2 Explain the context and the reasons, not only the steps.

2. How-to Guides - Address specific tasks and goals.
   - HT1 Provide clear instructions for common development tasks.
   - HT2 Focus on practical outcomes.

3. Explanation - Provide understanding of concepts and architecture.
   - EX1 Explain the project's structure and design decisions.
   - EX2 Explain the relationships between components.

4. Reference - Provide technical specifications.
   - RF1 Make API documentation clear and complete.
   - RF2 Document every configuration option.
