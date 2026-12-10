# The stylesheet
<!--raw-typst <stylesheet> -->
The CSS that applies tokens is generated from each component's schema. It
reads the component's own L3 slots and the hand-authored L4 channel tokens;
there are no generated state tokens and no variant × state matrix.

## Selectors
<!--raw-typst <stylesheet:selectors> -->
|  | Element component | Class component | Example |
| --- | --- | --- | --- |
| Base | `:where(<elements>)` | `.<name>` | `:where(button:not(.chip, [class^="lc-"]), a[data-button-root])`, `.card` |
| Variant | base + `:where(.<variant>)` | base + `.<variant>` | `:where(button, …):where(.secondary)`, `.card.secondary` |
| State | base + `:where(<state selector>)` | same | `:where(button, …):where(:hover)` |
| Part | any of the above + a space + `:where(<selector>)` | same | `:where(table) :where(th, td)`, `.slider :where([data-slider-thumb])` |
| Pseudo-element | any of the above + `:where(<on>)`, if given, + `::<pseudo>` | same | `:where(button, …):where([aria-expanded="true"], …):where([aria-expanded])::after` |

The default variant, `tertiary`, uses the base selector, and `static` has no
state selector. State rules select the base, not a variant: one hover rule
covers every variant. Element rules therefore have zero specificity and act
only as defaults; class rules have the specificity of one or two classes.

## Rules
<!--raw-typst <stylesheet:rules> -->
For each target of a component, rules are written in this order:

1. **Base rule.** Select the component (plus the pseudo-element or the
   part's elements, if the target is one). Declare the `static` structural
   literals, then each themable property as `var(` its L3 token `)`.
1. **Variant rules.** For each non-default variant in schema order, select
   the variant (plus the pseudo-element or part, so a part changes with it)
   and redeclare the target's L3 slot for each channel property it owns as
   `var(--<variant>-<property>)`. With the shipped channels those are the
   `background-color` and `background-image` slots; a user who adds a channel to the variant gets a
   further slot declaration. A variant with no applicable channel writes no
   rule.
1. **State rules.** For each state the component declares in vocabulary
   order, skipping `static`: select the base with the state selector (plus
   the pseudo-element or part, so a part changes with the component's
   state). Declare the structural literals listed under that state, then
   redeclare the target's L3 slot for each channel property it owns as
   `var(--<state>-<property>)`. The shipped channels give one slot per
   state: `box-shadow`, `outline`, `transform`, `rotate`, `font-weight`,
   `opacity` or `filter`.

A rule with no declarations is not written. Structural literals are
written once, on the default variant's base rule, because every other
variant's selector also matches those rules and structure does not vary by
variant. Within one specificity, later rules win: state rules follow
variant rules, so a state overrides the slot it owns on every variant.
Channels that can be true together own different properties, so the other
slots survive.

The result for Button's background and rings (`B` stands for
`:where(button:not(.chip, [class^="lc-"]), a[data-button-root])`):

```css
B { appearance: none; …; background-color: var(--button-background-color);
    box-shadow: var(--button-box-shadow); outline: var(--button-outline); … }
B:where(.secondary) { --button-background-color: var(--secondary-background-color);
                      --button-background-image: var(--secondary-background-image);
                      --button-color: oklch(from var(--button-background-color) …);
                      --button-border-color: oklch(from var(--button-background-color) …); }
B:where(.primary)   { --button-background-color: var(--primary-background-color);
                      --button-background-image: var(--primary-background-image);
                      --button-color: oklch(from var(--button-background-color) …);
                      --button-border-color: oklch(from var(--button-background-color) …); }
B:where(:is(a[href], button, …):hover) { --button-box-shadow: var(--hover-box-shadow); }
B:where(:focus-visible) { --button-outline: var(--focus-outline); }
```

The variant and state rules redeclare the L3 slots on the matched element;
the base rule reads those slots, so the computed properties follow. There
is no `.secondary:hover` rule: hover changes the `box-shadow` slot on the
base, and the secondary variant changes the `background-color` and
`background-image` slots. Both
rules set different slots in the same rule set, so a hovered, focused
secondary button shows its accent fill, its hover ring and its focus
outline at once. The variant rules also redeclare the derived text and border
colors, so they are computed from the variant's fill
([rules](#generation:l4)).

## Cascade layers
<!--raw-typst <stylesheet:layers> -->
```css
@layer wacss.tokens, wacss.reset, wacss.elements, wacss.components, wacss.layout;
```

| Layer | Contents |
| --- | --- |
| `wacss.tokens` | Every token, L1 to L4, on `:root` |
| `wacss.reset` | The reset and the reduced-motion rule ([helpers](#helpers)) |
| `wacss.elements` | The rules of every element component |
| `wacss.components` | The rules of every class component |
| `wacss.layout` | The layout helpers |

Tokens sit in the first layer, so the more specific mode and palette
rules stay inside wacss. A class component outranks an element component
regardless of specificity; a layout helper outranks both; and any CSS a
product writes outside a layer outranks all of wacss, including its
tokens. A plain `:root { --color-accent: … }` therefore wins in every
mode ([runtime](#customising:runtime)).

## The assembled file
<!--raw-typst <stylesheet:assembly> -->
`dist/wacss.css` contains, in order: the layer statement above; one
`@font-face` rule for each font file the themes bundle; a
`wacss.tokens` layer holding the compiled primitives, the compiled semantic
tokens, one rule per theme ([choosing a theme](#foundations:theme)), the
compiled channel tokens (L4) and one `:root` block of every generated L3
token; the compiled helpers, which register the helper options with
`@property` outside any layer, opt into view transitions between pages
with `@view-transition` outside any layer ([reset](#helpers:reset)), and
hold the `wacss.reset` and `wacss.layout` layers; the `wacss.elements` layer; and
the `wacss.components` layer. `dist/tokens.css` holds only the token layer.
There is no block of generated L4 tokens: L4 tokens are written by hand in
`channel.scss`. Within each layer, components appear in alphabetical order
of folder name.
