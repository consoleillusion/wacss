# Token reference
<!--raw-typst <reference> -->
Every L1, L2 and L4 token, with its value as its source declares it. The
chapters describe what the tokens are for and refer here for their values;
the tables are written from `dist/tokens.json` as the book compiles, so
they are always the stylesheet's own. A value that refers to another
token, `var(--x)`, is shown as written. L3 tokens are not listed here:
one is generated for each themable property of each component. The colors
of each palette are in [the Palettes chapter](#palettes).

<!--raw-typst
#let level-table(group) = table(
  columns: (auto, 1fr),
  [Token], [Value],
  ..tokens.filter(t => t.group == group).map(t => (raw(t.name), raw(t.value))).flatten(),
)
-->

## Primitive tokens (L1)
<!--raw-typst <reference:primitives> -->
From `src/styles/primitives.scss`; the hues from `src/styles/palettes.dhall`.

<!--raw-typst #level-table("primitives") -->

## Semantic tokens (L2)
<!--raw-typst <reference:semantic> -->
From `src/styles/semantic.scss`; the colors of each mode from
`src/styles/palettes.dhall`. The values are those of the dark mode, which
is the default; the light mode changes the colors in use and the tokens
the `mode` and `light` mixins set ([choosing a palette and a mode](#foundations:switching)).

<!--raw-typst #level-table("semantic") -->

## Channel tokens (L4)
<!--raw-typst <reference:channels> -->
Hand-authored in `src/styles/channel.scss`. Each gives one variant or state
one CSS property ([channels](#channels)); the shipped defaults are two
channels per variant and one per state.

<!--raw-typst #level-table("channel") -->
