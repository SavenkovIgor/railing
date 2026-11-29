---
name: design-system
description: >-
  You should use this skill when: designing or auditing a design system,
  extracting design tokens from code, validating design tokens and UI consistency,
  reviewing an implementation against the spec, applying design best practices.
---

# Design System Skill

Create, audit, or update a project's `DESIGN.md` and keep the UI code consistent with it.

## Procedure

### Mode: Create `DESIGN.md`

1. Explore the project - read existing UI files to extract conventions.
   - CSS/SCSS, Tailwind config, component files, constants, tokens
   - If none exist, ask the user for their intent.
2. Extract foundations from code or the user's description:
   - Spacing scale (base unit and multiples)
   - Color palette: backgrounds, surfaces, borders, text roles, semantic colors
   - Typography: families, weights, sizes, line-heights
   - Shape: border-radius, shadows, z-index
3. Document components - for each reusable UI component, record:
   - Visual anatomy (background, border, icons)
   - All states: default, hover, active, disabled, loading, error
   - Variants keyed by semantic role, not appearance
4. Document interactions - transitions, animation durations, zoom/scale behavior
5. Write `DESIGN.md` from the [template](assets/DESIGN.md.template). Put it at the project root or in `docs/`.
6. Define design tokens - create a token file (`tokens.css`, Tailwind, or JS) that gives a name to each raw value.
7. Validate the draft - trace every value in `DESIGN.md` to the code or to a design decision. Flag each value without a source as an assumption.

### Mode: Audit Project

1. Read the current `DESIGN.md`.
2. Scan UI source files for:
   - Hex/rgba color literals outside the token file
   - Pixel sizes not in the spacing scale
   - Font sizes/weights not in the typography scale
   - Border-radius/shadow values not in the shape scale
3. Classify findings:
   - 🔴 Critical - contradicts `DESIGN.md` (wrong color or spacing)
   - 🟡 Token opportunity - matches `DESIGN.md` but is a raw literal
   - 🔵 Undocumented - consistent, but missing from `DESIGN.md`
4. Report the findings in order of severity.
5. Fix - after the user confirms, replace the raw literals with tokens.

### Mode: Update `DESIGN.md`

1. Find the changes, such as a new component, a new color, or a new interaction pattern.
2. Edit only the affected sections. Keep the structure of the file.
3. An additive change needs no migration path.
4. Mark each breaking change with `> ⚠️ Breaking:` and add its migration path.

## Best Practices Reference

Apply the [Design System Best Practices](references/best-practices.md) when you create or review a design system.

## Output Format

- [ ] `DESIGN.md` placed at the project root or in `docs/`
- [ ] All foundations documented: spacing, color roles, typography, radius, shadows
- [ ] Every semantic color has a name (not just a hex value)
- [ ] All reusable components documented with all interactive states
- [ ] Design tokens defined (CSS variables, JS constants, or Tailwind theme)
- [ ] Interactions documented: hover, active, transitions, zoom breakpoints
- [ ] Audit findings prioritized: 🔴 Critical → 🟡 Token opportunities → 🔵 Undocumented
