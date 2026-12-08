# The token hierarchy
<!--raw-typst <tokens> -->
Every value in wacss is a CSS custom property, and every custom property
belongs to one of four levels. Three levels flow from a decision to a
property; the fourth is an alternative, orthogonal way to style a
component ([channels](#channels)).

## Levels
<!--raw-typst <tokens:levels> -->
| Level | Name pattern | Example | Origin |
| --- | --- | --- | --- |
| L1 primitive | `--<name>` | `--space-step`, `--hue-sakura` | hand-written; the hues from `palettes.dhall` |
| L2 semantic | `--<name>` | `--color-accent`, `--font-size-heading` | hand-written; the colors from `palettes.dhall` |
| L3 component-property | `--<component>-<property>` | `--button-background-color` | generated, one per themable property |
| L4 channel | `--<condition>-<property>` | `--hover-box-shadow`, `--secondary-background-color` | hand-written in `channel.scss` |

Each level has one job:

- **L1 defines quantized values.** A primitive is a literal on one of a
  few scales: space, type, radius, border, depth, motion and hue. It
  belongs to no component.
- **L2 defines defaults that components can reference.** A semantic token
  is a design decision that holds across the library, such as the accent
  in use, the size of a heading or the padding of a control. It is named
  for its use, never for a CSS property, and never for or specific to one
  component: a value that only makes sense for one component is that
  component's own.
- **L3 defines component defaults that reference L2.** Every styled
  property of every component has its own L3 token, and its value
  references an L2 default chosen for that use, or an expression of them,
  or a CSS keyword such as `none` or `transparent`. The value is generated
  from the component's schema; the generator never picks a default the
  schema did not choose.

Color enters at the top, in `palettes.dhall`, and reaches a component
through L1 hues, the L2 colors and the component's own background slot; text
and borders exist only as component tokens
([the color hierarchy](#foundations:color)).

`<component>` is the component's name: its title in kebab case (a title
`DatePicker` would become `date-picker`). `<property>` is the property slot:
a CSS property name such as `background-color`; for a property of a
pseudo-element it is prefixed with the pseudo-element's name without
colons, so `rotate` on `::after` becomes `after-rotate`. `<condition>` is a
variant or a state, and its `<property>` is the single CSS property that
condition owns. Neither a variant nor a state appears in an L3 token name:
one slot is reused, and a variant or state rule sets it to the condition's
channel token.

## What exists at each level
<!--raw-typst <tokens:matrix> -->
A component has one L3 token per themable property of each of its targets
(the component itself, each pseudo-element and each part). That token holds
the static/base value of the slot. There are no per-variant L3 tokens and
no state tokens, and there is no variant × state matrix. Instead, a
non-default variant rule sets the slot from that variant's channel token,
and a state rule sets it from that state's channel token. Each shipped
variant has two channels, `background-color` and `background-image`, and
each shipped state one, but that is a default rather than a limitation of the generator: a library
user declares the channels in `channel.scss`
([choosing your own channels](#channels:choosing)).

Derived color tokens — a component's text, underline and border — reference
that component's own background slot. A variant or state that changes the
background therefore changes them too, without any extra tokens. A
component that declares only the default variant, `tertiary`, and the
default state, `static`, emits no variant or state rules.

The CSS reads only L3 slots and the hand-authored L4 channel tokens. This
makes the names short enough to read; the minified stylesheet will shorten
L3 names further ([planned](#build:planned)), never by adding a matrix of
state tokens.

## References
<!--raw-typst <tokens:references> -->
A token may refer only to the levels listed below. Every reference is a
`var()` naming the referenced token.

| Level | May refer to |
| --- | --- |
| L1 | nothing; it is a literal |
| L2 | L1 and other L2 tokens |
| L3 | L1 and L2 tokens, its own component's background slot for derived colors, and that component's default-variant L4 channels |
| L4 | L1 and L2 tokens; it is hand-authored in `channel.scss` |

L3's reference to the default variant's channel is the single place a
level is skipped. The default variant has no rule of its own, so its
channels provide the base value of a slot where it has one; elsewhere the
slot takes the schema's own value, or a derived color. A non-default
variant's channel is applied by a rule, not by copying it into an L3 token.

## Themable and structural properties
<!--raw-typst <tokens:properties> -->
A themable property's value goes through the hierarchy: it has one L3 token
and can be changed by changing a token or by a variant or state rule. A
structural property's value is a literal written in the component's schema:
it has no token, never contains `var()`, and is the same in every palette.
A property is structural when changing it would break the component
(`display`, `overflow`, `position`, grid and flex structure, `appearance`,
`cursor`). It is themable when a designer might reasonably change it, or
when it differs between variants or states.

## Units
<!--raw-typst <tokens:units> -->
Lengths inside components — padding, gaps, radii, offsets — are expressed
in `em`, so a component takes its size from the font size of its context.
Page-level lengths and font sizes are expressed in `rem`. There is
therefore no size axis: a component becomes smaller by being placed in
smaller text.
