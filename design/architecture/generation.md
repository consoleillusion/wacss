# Generating tokens
<!--raw-typst <generation> -->
This chapter specifies, step by step, how the build turns its inputs into
tokens and CSS. The next chapter specifies the CSS written from them.
Together they are sufficient to reimplement the generator; the reference
implementation is `src/lib/generateTokens.ts`, driven by
`scripts/generate-tokens.ts`.

## Inputs
<!--raw-typst <generation:inputs> -->
1. Load the color configuration, `src/styles/palettes.dhall`. Check that
   there is at least one palette, that no name appears twice, that every
   name is lowercase letters, digits and hyphens, and that every hue is below
   360. Write it to `src/styles/_palettes.scss` as four Sass maps: the
   palettes' hues, the decor colors (each with its turn and its lightness
   and chroma per mode), the intent colors' hues, and the intent
   colors' lightness and chroma per mode. The primitives and the semantic
   tokens read these maps ([the color hierarchy](#foundations:color)).
1. Load the theme configuration, `src/styles/themes.dhall`. Check that
   there is at least one theme, that no name appears twice, that every name
   is lowercase letters, digits and hyphens, that every default palette is
   one of the palettes, and that every font file exists. Write a font face
   for each font file, before the token layer, and one rule per theme in the
   token layer after the semantic tokens ([choosing a theme](#foundations:theme)),
   and copy the font files to `dist/fonts`.
1. Load the shared vocabulary, `src/components/vocabulary.dhall`: the
   variants, the states with their selectors and pointer flags, the `derived`
   templates, the interactive elements, the color properties, the component
   levels, functions and categories ([the shared vocabulary](#schema:vocabulary)).
1. Compile `primitives.scss`, `semantic.scss`, `channel.scss` and
   `helpers.scss` to CSS.
1. From the first three, read the declarations in the first top-level
   `:root` block. These are the L1 primitives, the L2 semantic tokens and
   the L4 channel tokens. Channel tokens remain a separate set; they are not
   folded into the L2 defaults.
1. Load every `src/components/<Name>/schema.dhall`, in alphabetical order of
   folder name, and derive each component's name as the kebab case of its
   title. `variants` is an array of variant names, in vocabulary order;
   `states` is an array of state names.

## Targets
<!--raw-typst <generation:targets> -->
A component's *targets* are the component itself, then each of its
pseudo-elements, then each of its parts, in the order the schema lists
them. Every target has its own themable and structural properties. A
property's slot name is the CSS property itself for the component; the
pseudo-element's name without colons, a hyphen and the property name for
a pseudo-element: `background-color`, `after-rotate`. A
pseudo-element may be drawn only on elements matching a selector, its `on`
field ([fields](#schema:fields)).

A *part* is a set of descendant elements the component styles, such
as a table's cells or a slider's thumbs, so that a component never needs
another component only to style the elements inside it. Its token name is
the part's name, a hyphen and the CSS property, except for a part named
`text`: text is the component's `color` property, so it uses
`--<component>-color` and never invents a `text-color` property. A part's
colors are derived from its own background when it has one, otherwise
from the component's background.

## Channels
<!--raw-typst <generation:channels> -->
Read the names in `channel.scss` as `--<condition>-<property>`, giving a map
from condition (variant or state) to the properties it owns and their
token names ([the channel map](#channels:map)). The shipped defaults give
each condition one property, but every condition may declare any number of
them. A channel applies only to a target that declares its property as
themable; no channel creates a property on a component that does not use
it. There is no generated L4 token and no variant × state matrix.

## Component tokens (L3)
<!--raw-typst <generation:l3> -->
For each target and each of its themable properties `p`, write one token
`--<name>-<property>` whose value is the first that applies; a `text` part
adds no second token, because it uses the component's `color` slot:

1. The schema's `values` entry for the property slot, if it has one: the component
   chooses which semantic token its slot refers to, such as
   `var(--font-size-heading)` for a Stat's number.
1. If the default variant declares a channel for `p`, that channel token:
   the base value of a slot with a default-variant channel comes from the
   channel, even though the default variant has no rule of its own.
1. For a property with a `derived` template in `vocabulary.dhall`
   (`color`, `text-decoration-color` and `border-color`), that template, with
   `{background}` replaced by the target's own background token when it has
   one, otherwise the component's; and by `var(--color-base)` when neither
   has one or the schema's value of that background is `transparent`.

A property that none of these gives stops the build ([checks](#schema:checks)).

The token name holds no variant or state. A derived color token therefore
references the component's own background slot. A custom property's
`var()` is resolved on the element that declares it, so a derived token
declared on `:root` reads the default background; the variant rule below
declares it again on the variant's element, where it reads that variant's
fill.

## Rules
<!--raw-typst <generation:l4> -->
For each target, in order, write:

1. **Base rule.** Select the component (plus its `on` selector,
   pseudo-element or the part's elements, if the target is one). Declare the
   `static` structural literals, then each themable property as
   `var(` its L3 token `)`.
1. **Variant rules.** For each non-default variant the component declares,
   select it with its class (`:where(.<variant>)` on an element component;
   `.<variant>` on a class component). Redeclare the target's L3 slot for
   *every* channel token declared for that variant whose property is
   themable on this target: `var(--<variant>-<property>)`. With the shipped
   channels this is one declaration of the `background-color` slot; a user
   who declares another channel gets another declaration, without a change
   to the generator. When the variant owns the `background-color` slot,
   the rule also redeclares, with the same value, every derived color token
   of the component and its parts that is made from that slot and has no
   schema value, so text, underlines and borders follow the variant's fill.
   A variant with no channel on this target writes no rule.
1. **State rules.** For each state the component declares other than
   `static`, in vocabulary order, select the component with
   `:where(` the state selector `)`. Declare the structural literals listed
   under that state, then redeclare the target's L3 slot for every channel
   token declared for that state whose property is themable on this target.
   With the shipped channels this is one slot per state: `box-shadow` on
   hover, `outline` on focus, `transform` on active, `rotate` on open,
   `font-weight` on current, `opacity` on disabled and `filter` on
   buffering. A state with no channel and no structural literals on this
   target writes no rule.

State rules use the base selector, not a variant selector: one hover rule
applies to every variant. There is no rule for a variant × state pair.
Because the rules are written in the order above and have the same
specificity, a state overrides a variant on the property it owns, while a
different property set by a simultaneous state is left alone. A component
that declares only `tertiary` and `static` emits no variant or state rules.

## A worked example
<!--raw-typst <generation:example> -->
For a button that declares `tertiary`, `secondary`, `primary` and the state
`hover`, with the default tokens:

```css
/* L4 channels, hand-authored in channel.scss */
--tertiary-background-color: var(--color-surface);
--secondary-background-color: var(--color-accent);
--hover-box-shadow:
  0 0 0 var(--ring-gap) var(--color-base),
  0 0 0 calc(var(--ring-gap) + var(--outline-width-focus)) var(--ring);

/* L3: one slot per themable property, no variant or state in the name */
--button-background-color: var(--tertiary-background-color);
--button-color: oklch(from var(--button-background-color) clamp(0.02, calc((0.5 - l) * 1000 + 0.5), 0.98) 0 0 / 0.9);
--button-box-shadow: var(--box-shadow-rest);  /* the schema's value, an L2 default */

/* CSS: the base rule reads the slots */
:where(button:not(.chip, [class^="lc-"]), a[data-button-root]) {
  background-color: var(--button-background-color);
  color: var(--button-color);
  box-shadow: var(--button-box-shadow);
}
/* CSS: a variant redeclares its slot from its channel, and the derived colors made from it */
:where(button:not(.chip, [class^="lc-"]), a[data-button-root]):where(.secondary) {
  --button-background-color: var(--secondary-background-color);
  --button-color: oklch(from var(--button-background-color) clamp(0.02, calc((0.5 - l) * 1000 + 0.5), 0.98) 0 0 / 0.9);
  --button-border-color: oklch(from var(--button-background-color) calc(l + (1 - 2 * l) * 0.15) c h);
}
:where(button:not(.chip, [class^="lc-"]), a[data-button-root]):where(.primary) {
  --button-background-color: var(--primary-background-color);
  --button-color: oklch(from var(--button-background-color) clamp(0.02, calc((0.5 - l) * 1000 + 0.5), 0.98) 0 0 / 0.9);
  --button-border-color: oklch(from var(--button-background-color) calc(l + (1 - 2 * l) * 0.15) c h);
}
/* CSS: the state redeclares a different slot, so hover and focus coexist */
:where(button:not(.chip, [class^="lc-"]), a[data-button-root]):where(:is(a[href], button, …):hover) {
  --button-box-shadow: var(--hover-box-shadow);
}
```

The base rule reads these slots, so redeclaring one on the element changes
the computed property. There is no `--button-secondary-background-color`,
no `--button-primary-background-color-hover` and no hover rule for each
variant. The text and border colors are made from `--button-background-color`;
each variant rule declares them again, on the element where the variant's
fill is in effect, so they follow `secondary` and `primary` without a token
of their own. Hover changes
the `box-shadow` slot, leaving `background-color` and the focus `outline`
alone.

## Recording the result
<!--raw-typst <generation:record> -->
Every token, hand-written or generated, is recorded with its name, level
(1 to 4), group (`primitives`, `semantic`, `channel`, or the component's name
for L3), value, and references: the names inside its `var()` calls. Each
component's record lists its variants, states and the properties it uses
from each condition's channels. These records are written to
`dist/tokens.json` ([outputs](#build:outputs)).

## Checks
<!--raw-typst <generation:checks> -->
The build stops, naming the component, only where the CSS it would write
would be broken: a schema whose title differs from its folder, a missing
default variant, an unknown variant or state, and a themable property with
no schema value, no derived template and no channel on the default
variant. There is no fallback to a token named after the property: a
property the schema gives no value would have nothing to refer to. Everything else is left to the person choosing the
tokens and channels ([checks](#schema:checks)).
