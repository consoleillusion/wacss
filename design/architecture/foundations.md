# Primitive and semantic tokens
<!--raw-typst <foundations> -->
L1, L2 and the L4 channels are the tokens written by hand. The primitives
and the semantic tokens live in two SCSS files, each of which declares its
tokens on `:root`; the channels live in a third
([channels](#channels)).

## Primitives
<!--raw-typst <foundations:primitives> -->
`primitives.scss` holds literals, and the few colors defined from other
primitives. A scale is recorded as a base and a
step or ratio (`--space-step: 0.25`, `--font-size-ratio: 1.2`), never as a
series of sizes; L2 calculates the points it needs. Steps that will be
applied in both `em` and `rem` are unitless. Units appear only where the
quantity is physical, such as `px` for hairlines and `ms` for durations.

Primitives also hold the hues, the only color values in L1: one for each
palette, `--hue-<palette>`, and one for each intent color,
`--hue-<intent>`. They are not written by hand but come from the color
configuration ([the color hierarchy](#foundations:color)).

## The color hierarchy
<!--raw-typst <foundations:color> -->
Color is configured at the top, in one file, `src/styles/palettes.dhall`,
and flows down the levels. Nothing else holds a color value.

1. **Configuration.** `palettes.dhall` lists the palettes, each a name,
   its name in Japanese, a hue and a description, the first the default; the
   decor colors every palette has (base, surface, accent, pop), each with its
   use, its turn of the palette's hue, and its lightness and chroma in each
   mode; and the intent colors (positive, warning, danger, informational),
   each with its fixed hue and use, and one lightness, chroma and mix with
   the prima's complement for them all in each mode. The token generator
   checks it and writes it to
   `src/styles/_palettes.scss` as Sass maps, which the primitives and
   the semantic tokens read; the book writes its Palettes chapter from it
   ([palettes](#palettes)), and the demo lists its palettes from it.
1. **L1.** `--hue-<palette>` for each palette and `--hue-<intent>`
   for each intent color.
1. **L2, the prima.** `--hue-accent`, the hue of the palette in
   effect. It is the only token that knows which palette that is
   ([choosing a palette](#foundations:switching)).
1. **L2, the colors of each mode.** For each color and mode,
   `--color-<color>-<mode>`: `oklch(<lightness> <chroma> <hue>)`, where the
   lightness and chroma are the configured values, written as literals, and
   the hue is `var(--hue-accent)` for the decor colors, turned by
   `calc(var(--hue-accent) + <turn>)` when the turn is not 0. An intent
   color is `color-mix(in oklch, oklch(<lightness> <chroma> var(--hue-<intent>)) (100 - mix)%, oklch(<lightness> <chroma> calc(var(--hue-accent) + 180)) mix%)`:
   its fixed hue, pushed away from the prima by a small share of its
   complement.
1. **L2, the colors in use.** `--color-<color>`, which the mode
   points at `--color-<color>-dark` or `--color-<color>-light`.
1. **Everything else** refers to `--color-<color>`: the colors
   derived from them (`--color-ring`, `--selection`), the tints, the
   charts, the L4 channel tokens, and the component slots.

Color reaches a component through its background slot and its channels.
With the shipped defaults, the default variant's slot,
`--<component>-background-color`, takes `--tertiary-background-color`,
which is `--color-surface`; a non-default variant rule sets the same slot
from its channel, such as `--secondary-background-color: color-mix(in oklch, var(--color-accent) var(--wash), var(--color-surface))`
or `--primary-background-color: var(--color-pop)`. The intent variants take
their intent colors. A dark fill, such as one under a photograph, is a value
given to the background slot, not a variant. There are no
tokens between `--color-<color>` and the component's own slot, and no
per-component color role maps. A library user can change which color a
variant uses by editing `channel.scss`
([choosing your own channels](#channels:choosing)). A component that
wants an intent color washed into the base, such as a Notice, mixes it in
its own `values` entry.

Text and borders are not palette colors, and no token above a component
holds them: a text color depends on what the text sits on, which only the
component knows. A component makes its text, underline and border from its
own background slot, by the templates under `derived` in `vocabulary.dhall`:

- `color`: <!--raw-typst #raw(vocabulary.derived.color) -->, near-black or
  near-white at 0.9 opacity, whichever contrasts more with the background;
- `text-decoration-color`: <!--raw-typst #raw(vocabulary.derived.at("text-decoration-color")) -->, the text;
- `border-color`: <!--raw-typst #raw(vocabulary.derived.at("border-color")) -->,
  the background moved part of the way toward its inverse.

The background is the component's own background slot when it has one, such
as `--card-color: oklch(from var(--card-background-color) clamp(0.02, calc((0.5 - l) * 1000 + 0.5), 0.98) 0 0 / 0.9)`,
and `--color-base` when it is transparent or has none. Because the derived
token points at the slot rather than at a particular variant's value, a
variant or state that changes the background changes the text, underline and
border with it, without any extra tokens. A component may give its own
value for a property in its schema's `values`.

The webpage is a component, Page, whose element is `body`; text outside any
other component is the page's text. A component
without a text token of its own inherits the text of the component it is
in. Where a component's own value stands for text (a syntax color, a
chart's labels), it is `currentColor` or mixed from it, the component's
own text, never a color of its own. The same choice of
near-black or near-white makes the text of selected text from the pop. The
contrast the text template gives on each fill is measured in
[legibility](#palettes:legibility).

## Semantic tokens
<!--raw-typst <foundations:semantic> -->
`semantic.scss` gives primitives meaning. Its tokens fall into these
groups.

| Group | Contents |
| --- | --- |
| Colors | The prima, `--hue-accent`; each color in each mode, `--color-<color>-<mode>`; and each color in use, `--color-<color>` ([the color hierarchy](#foundations:color)). |
| Meanings | Defaults by use, which components reference: the webpage's fill, `--webpage-background`, the palette's base; colors derived from the colors in use, such as `--color-ring`; space (`--space`, `--space-page`), type (`--font-size-heading`), depth (`--shadow-overlay`) and motion (`--duration-interaction`, `--easing`). |
| Interaction amounts | The quantities channels are built from: `--ring` and `--ring-gap` for the two rings, `--scale-active`, `--opacity-disabled` and `--font-weight-heading`. `--interaction` and `--mix-hover` remain available for custom channels; the shipped hover channel draws a ring rather than mixing a color. |

`channel.scss` holds the L4 channel tokens; they are described in
[channels](#channels).

No semantic token is named after a CSS property, such as a bare
`padding` or `font-size`, and none is named for or specific to one
component. A default is named for its use: `--padding-control-block` for
the padding inside a control, `--padding-content` around a block of
content, `--border-width-hairline` for a control's border,
`--border-radius-corner` for every corner. A keyword, such as `none`,
`transparent`, `currentColor` or `cover`, is written in the component's own
value rather than given a token.

Values that only make sense for one component live with that component.
A code block's syntax colors and a chart's series colors, with the
variables of the library each draws with (Shiki's `--syntax-*`,
LayerChart's `--color-primary` and `--color-surface-*`), are set on the
component's own root, in its schema's structural properties, from the L2
colors.

## Choosing a theme
<!--raw-typst <foundations:theme> -->
The theme is an attribute of the `html` element, beside the palette and
mode:

```html
<html data-theme="hon" data-palette="aizome" data-mode="light">
```

The build writes one rule per theme in `themes.dhall`, on
`:root:where([data-theme="<theme>"])`, in the tokens layer after the
semantic tokens. The rule sets the prima to the theme's default palette,
`--hue-accent: var(--hue-<palette>)`, and redeclares the levers the theme
sets. `:where()` keeps the rule as specific as `:root`, so it outranks the
default tokens only by coming after them, and a `data-palette` rule, which
is more specific, still chooses the palette. With no `data-theme`, the
default tokens are in effect: those of the default theme, in the first
palette.

## Choosing a palette and a mode
<!--raw-typst <foundations:switching> -->
The palette and the mode are the two parts of a theme chosen by
attribute rather than by redeclaring tokens. Every palette has a light
and a dark mode, so the two are chosen independently. They are
attributes of the `html` element:

```html
<html data-palette="sakura" data-mode="light">
```

`semantic.scss` implements the choice in two steps.

1. **Palette.** The prima, `--hue-accent`, is the hue of the first
   palette in `palettes.dhall` on `:root`, and `--hue-<palette>` on
   `:root[data-palette="<palette>"]` for each palette. Nothing above L2
   knows which palette is in effect: every color is derived from the
   prima.
1. **Mode.** The `mode` mixin points each color in use,
   `--color-<color>`, at that mode's `--color-<color>-<mode>`. Dark is
   applied to `:root`. Light is applied by a `light` mixin, which also sets
   `color-scheme: light` and points `--interaction` at black; it is applied to
   `:root[data-mode="light"]` and, inside a `prefers-color-scheme: light`
   query, to `:root:not([data-mode="dark"])`. The rule is on `:root`, not
   on any element with `data-mode`: the colors derived from the colors in
   use, such as `--color-ring`, are computed where they are declared, on
   `:root`, so a mode set on an inner element would change its colors but
   not what is derived from them.

Every other color meaning is an expression over these, so it follows
automatically. Because every generated token is declared on `:root`,
changing either attribute restyles the whole page.
