# Design System Best Practices

## Foundations

1. 4-unit spacing grid - all paddings, gaps, margins, and sizes must be multiples of 4 (4, 8, 12, 16, 24, 32, 48, 64).
2. Semantic color names - `color-surface`, `color-text-primary`, not `gray-100`. Raw literals in components break refactoring.
3. Limit the palette - 2-3 background layers, 2-3 surface levels, one set of semantic role colors (error, warning, success, info, neutral), plus the brand or accent colors.
4. Minimum interactive target - 48 units for touch, 24 units for pointer.

## Typography

1. One typeface family - multiple weights (light/regular/bold) are enough for hierarchy. Add a second only for a distinct role, such as monospace for code. Use at most two.
2. One role per typeface - two families for body copy make the system incoherent.
3. Type scale mirrors the spacing grid - steps: 12, 14, 16, 20, 24, 32. Use a unitless line-height ratio (1.2, 1.4, 1.6), not a fixed px value.
4. Limit the type styles - define heading, subheading, body, caption, and label. Code uses only the sizes of this set.

## Tokens

1. Three-layer hierarchy - primitive tokens hold raw values. Semantic tokens refer to primitives (`color-error = red-500`). Component tokens refer to semantic tokens (`button-bg-error = color-error`). Components reference only semantic or component tokens, never primitives.
2. Tokens everywhere, literals nowhere - write every color and size in a component as a token.
3. Token naming: role > category > variant - `color-node-concept`, `spacing-card-padding`, `radius-card`. Avoid positional names (`color-1`) and purely visual names (`blue-500`).
4. One source of truth for tokens - one file or module. Token definitions in several files diverge.
5. Semantic tokens exist to enable theming - to switch a theme (light or dark, a brand variant), change only the token values, not the component code.

## Components

1. Document all states - every interactive component requires: default, hover/focus, active/selected, disabled, and (if applicable) loading and error. A missing state gets a different ad-hoc design in each place that needs it.
2. Semantic variants over visual variants - name by meaning (`type: "warning"`), not by appearance (`color: "yellow"`). Visual decisions belong in the token, not the variant name.
3. One source of truth for anatomy - if `DESIGN.md` says card padding is `16 units`, the component must reference the `spacing-card-padding` token. Any divergence is a bug, not a style preference.

## Documentation

1. Single `DESIGN.md` per project - keep the whole spec in one file and update it in place. Humans and agents read the same source of truth.
