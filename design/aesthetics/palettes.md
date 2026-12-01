<!-- This chapter is written from the color configuration, src/styles/palettes.dhall, read through -->
<!-- dist/tokens.json, and from the template by which a component's text is made from its -->
<!-- background, in src/components/vocabulary.dhall. -->
# Palettes
<!--raw-typst <palettes> -->
wacss ships <!--raw-typst #palette-list.len() --> palettes: <!--raw-typst #listed(names) -->. They are set,
with everything every palette shares, in `src/styles/palettes.dhall`, the
top of the color hierarchy; this chapter is written from that file. It
sets out what a palette consists of and the rules every palette follows,
so that new palettes can be made to the same standard. The pages after it
show each palette's modes.

## Anatomy of a palette
<!--raw-typst <palettes:anatomy> -->
A palette is every color of the semantic level: the colors a page is
made of. It is named after its accent, whose hue is the prima from which
its colors are made; Kinari is both a palette and its accent. A palette
is only the colors of a theme: fonts, spacing, border radius, shadows and
motion belong to the theme, and are the same whichever palette is chosen.
Every palette has a light mode and a dark mode, and each mode has
<!--raw-typst #(decor.len() + intent.colors.len()) --> colors in two groups:

- the *decor colors*, <!--raw-typst #listed(decor.map(c => c.name)) -->, made from the
  palette's hue;
- the *intent colors*, <!--raw-typst #listed(intent.colors.map(c => c.name)) -->,
  which report the intent of what they mark. Each keeps a hue of its own in
  every palette, with a small mix of that palette's complement.

They are called intent colors, not semantic colors, because "semantic"
names the token level L2 ([foundations](#foundations:semantic)).

<!--raw-typst
#table(
  columns: 2,
  [Color], [Use],
  ..decor.map(c => (strong(title-case(c.name)), c.use)).flatten(),
  ..intent.colors.map(c => (strong(title-case(c.name)), c.use)).flatten(),
)
-->

## Where a palette's colors come from
<!--raw-typst <palettes:source> -->
A palette is named after one thing, and its hue is the hue of the color
a person would name that thing by. Its decor colors carry that hue: the
accent at full strength, the pop turned a little further round the wheel,
and the base and surface as a trace on a fixed neutral tone. The intent
colors keep their own hues and take a little of the prima's complement,
so they stay distinct when a prima happens to lie near one of them. A
palette reads as a single idea because its decor shares one origin and
its intent colors are pushed away from it.

Deriving everything from the hue is the default, not a limit. A one-hue
palette works by giving only its hue; any decor or intent color can also be
given by hand, in either mode, and replaces the derived one. Every color made
from it, such as the focus ring, the intent tints and the text on it,
follows the given color as it follows a derived one. At runtime this is a
redeclaration of `--color-<color>` or `--color-<color>-<mode>`
([changing a value at runtime](#customising:runtime)); for a palette that
wacss ships, the colors are given in its entry in `palettes.dhall`, so the
configuration stays the top of the color hierarchy (planned).

## Character
<!--raw-typst <palettes:character> -->
Every palette is elegant and restrained, in keeping with the palette of
this book. Its colors are chosen for their tone and their relationships
rather than for intensity, so saturation is spent only where it guides
the eye.

## How the colors are made
<!--raw-typst <palettes:derived> -->
Each decor color is the palette's hue, turned by the color's turn, at
a lightness and chroma set for each mode. The values are the same in
every palette, so the palettes differ only in hue, and each is equally
legible and equally strong:

<!--raw-typst
#table(
  columns: 6,
  [Color], [Turn], [Light lightness], [Light chroma], [Dark lightness], [Dark chroma],
  ..decor.map(c => (title-case(c.name), str(c.turn) + "°", num(c.light.lightness), num(c.light.chroma), num(c.dark.lightness), num(c.dark.chroma))).flatten(),
)
-->

<!--raw-typst
#table(
  columns: 1 + decor.len(),
  [Palette], ..decor.map(c => [#title-case(c.name) hue]),
  ..palette-list.map(p => (title-case(p.name), ..decor.map(c => str(calc.rem(p.hue + c.turn, 360))))).flatten(),
)
-->

The intent colors each keep a hue, and share one lightness, chroma and
mix for each mode: <!--raw-typst #num(intent.light.lightness) -->, <!--raw-typst #num(intent.light.chroma) -->
and <!--raw-typst #str(intent.mix) + "%" --> in light mode, and
<!--raw-typst #num(intent.dark.lightness) -->, <!--raw-typst #num(intent.dark.chroma) -->
and the same mix in dark. That share of the prima's complement is mixed
into each fixed hue in `oklch`; it is small enough to keep the intent's
character, but moves the color away from a prima that would otherwise be
too close to it.

<!--raw-typst
#table(
  columns: 3,
  [Intent color], [Fixed hue], [Use],
  ..intent.colors.map(c => (title-case(c.name), str(c.hue) + "°", c.use)).flatten(),
)
-->

The generator writes each color as a token in each mode, and the token
in use, which the mode chooses ([foundations](#foundations:color)):

```css
--color-pop-dark: oklch(0.75 0.11 calc(var(--hue-accent) + 15));
--color-danger-light: color-mix(
  in oklch,
  oklch(0.4 0.09 var(--hue-danger)) 90%,
  oklch(0.4 0.09 calc(var(--hue-accent) + 180)) 10%
);
--color-danger: var(--color-danger-dark);
```

No color of text or border is set for a palette. Text and borders belong
to components: each component makes them from its own background, by the
templates in `src/components/vocabulary.dhall`, so they are the same rule
on every background in every palette. The page itself is a component,
Page, on the base; text outside any other component is the page's text.

| Property | Made from the component's background as | So that |
| --- | --- | --- |
| Text, `color` | <!--raw-typst #raw(derived.color) --> | Near-black or near-white, at 0.9 opacity: whichever reads better on the background |
| Underline, `text-decoration-color` | <!--raw-typst #raw(derived.at("text-decoration-color")) --> | An underline is the text's color |
| Border, `border-color` | <!--raw-typst #raw(derived.at("border-color")) --> | The background is moved part of the way toward its inverse: a little darker on light backgrounds, a little lighter on dark |

A component with a transparent background reads against the page, so its
text is made from the base instead, and it has no border. Other colors
derived from the palette:

| Color | Derived as | Used for |
| --- | --- | --- |
| Ring | The accent | The focus outline |
| Selection | The pop, with near-black or near-white text | Selected text, everywhere |
| Intent tint, `--color-<intent>-tint` | The intent color washed into the base by `--tint`: <!--raw-typst #resolved("--tint-base") --> in light mode, and `--tint-step` more in dark | A background a component may choose for itself, such as a Notice's: given in its schema's `values` or by a user's channel. Its text is made from it, as every component's is |

## Legibility and distinction
<!--raw-typst <palettes:legibility> -->
WCAG 2.2 AAA asks for 7:1 between text and what it sits on. The table
gives, for each color, the contrast between a fill of it and the text a
component makes on it, the lowest across the palettes, as the
stylesheet renders them. `bun run palette-swatches` fails if any ratio
falls below 7:1.

<!--raw-typst
#table(
  columns: 3,
  [Fill], [Light], [Dark],
  ..(decor + intent.colors).map(c => (title-case(c.name), ratio(lowest(c.name, "light")), ratio(lowest(c.name, "dark")))).flatten(),
)
-->

Each intent color keeps a hue of its own, apart from every palette's
accent and pop, so emphasis and warning are not confused.

## Color in each state
<!--raw-typst <palettes:states> -->
The shipped states add no colors of their own; each sets a different
property from its channel token ([channels](#channels)), so a state does
not have to know which fill the variant chose. Hover draws a ring with
`box-shadow`: a gap in the page's color and, outside it, a ring in
`--color-ring`. Focus draws its ring with `outline`; active presses in with
`transform`, open turns with `rotate`, current reads heavier with
`font-weight`, disabled lowers its opacity to `--opacity-disabled`, and
buffering desaturates with `--buffering-filter`, `saturate(50%)`. A library
user can instead give a state a color channel, mixing a fill toward
`--interaction` by `--mix-hover`, by declaring it in `channel.scss`
([choosing your own channels](#channels:choosing)). Movement belongs to
[animation](#animation).

## The palette pages
<!--raw-typst <palettes:pages> -->
Each mode has its own page, drawn in that mode's colors. It opens with
the mode, the palette's name and its description, aligned left
and wrapping in a column a little over half the page wide. The
characters of the palette's Japanese name fill a column of their own on
the right, written vertically and sized to reach the depth of the text
beside them. One
row follows for each decor color. The rows leave the left part of the page empty: in the
rest, the color's name is aligned to the right with its value on
the same line, to its left, and its uses below; then comes a
square of the color at the right edge, with its tints, tones and shades
in a column on the square's left. The intent colors sit in a row at
the foot of the page, each value on its name's line, to its right. Every
value is written in CSS oklch notation. Every value shown is the one the stylesheet renders.
