# Channels
<!--raw-typst <channels> -->
A channel is an alternative, orthogonal way to style a component: one
condition — a variant or a state — and the single CSS property it owns.
Channels are defined once, for the whole library, by the tokens in
`src/styles/channel.scss`. They are the only place the effect of a
condition is decided.

The shipped defaults give each variant two channels, `background-color`
and `background-image`, and each state exactly one.
That is a default, not a hard-coded limitation of the generator: a library
user can choose different channels by adding or renaming tokens in
`channel.scss` and rebuilding
([choosing your own channels](#channels:choosing)). Because two conditions
that can be true at the same time must not own the same property, the
defaults put focus on `outline` and hover on `box-shadow`: both rings can
then be seen together.

## The channel map
<!--raw-typst <channels:map> -->
A channel token is named `--<condition>-<property>`, where `<condition>` is
a variant or a state and `<property>` is the CSS property it owns, written
as the property appears in a component's themable properties. It is applied
to every target of a component that declares that property, including a
pseudo-element or a part. The table is generated from the L4 tokens whose
group is `channel`:

<!--raw-typst
#let channel-tokens = tokens.filter(t => t.group == "channel" and t.level == 4)
#let variant-names = vocabulary.variants.map(v => v.name)
#let state-names = vocabulary.states.map(s => s.name)
#let channel-rows = channel-tokens.map(t => {
  let name = t.name.slice(2)
  let condition = name.split("-").first()
  let property = name.slice(condition.len() + 1)
  let kind = if condition in variant-names { [variant] } else if condition in state-names { [state] } else { [other] }
  (raw(condition), kind, raw(property), raw(t.value.replace(regex("\\s+"), " ")))
})
#table(
  columns: 4,
  [Condition], [Kind], [Property owned], [Default value, as `channel.scss` writes it],
  ..channel-rows.flatten(),
)
-->

The defaults are: every variant owns `background-color` and
`background-image`, an image laid over the fill that is `none` unless a
theme gives one; hover owns
`box-shadow`; focus owns `outline`; active owns `transform`; open owns
`rotate`; current owns `font-weight`; disabled owns `opacity`; and
buffering owns `filter`. `static` has no channel — it is the base value in
the component's L3 token. The variant values are surface, accent, pop and the
intent colors ([variants](#variants)); the state values are the
ring, the press, the turn, the heavier text, the fade and the desaturation
([states](#states)).

## From a channel token to a rule
<!--raw-typst <channels:recipes> -->
There is no L4 token per component, variant and state. A rule sets one of
the component's L3 slots to `var(` the condition's channel token `)`:

| Condition | Rule |
| --- | --- |
| Default variant, `tertiary` | Its channels give the base value of the L3 slots where it has one |
| A non-default variant | For each channel the variant declares, set that property's slot to `var(--<variant>-<property>)` |
| A state other than `static` | For each channel the state declares, set that property's slot to `var(--<state>-<property>)` |

A rule is written only for properties the target declares as themable. A
derived color token — text, underline, border — points at the component's
own background slot, so a variant that changes the background changes them
without a token of their own. State rules are written once, on the base
selector with the state selector; there is no rule for a variant × state
pair ([rules](#stylesheet:rules)).

## Focus and hover: two rings at once
<!--raw-typst <channels:ring> -->
Every component that can be interacted with declares `box-shadow`, and the
hover channel draws a ring with it. A component that is not itself
interacted with, such as a Card or a Badge, has no hover state at all: only
the components inside it respond. At rest, `--box-shadow-rest` is two
transparent shadows at the element's edge; on hover they become a gap of
`--ring-gap` (<!--raw-typst #resolved("--ring-gap") -->) in the page's color and, outside it, a ring of
`--ring` as wide as the focus outline. The transition moves the ring out
from the edge to its place as it fades in from nothing. It is a shadow, not
an outline, so the outline stays free for the focus ring; and a shadow
takes no space, so nothing around it moves. A state never changes the size
of anything.

Focus draws its ring with `--focus-outline` on `outline`, a different
property. Hover and focus are both true when a pointer rests on a control
that has keyboard focus; because they own different properties, the two
rings coexist instead of one cancelling the other. This is what
orthogonality means here: conditions that can occur together must not
claim the same CSS property.

## Choosing your own channels
<!--raw-typst <channels:choosing> -->
A library user can remap or add channels. Edit `src/styles/channel.scss`:
rename a token to change which property a condition owns, or add another
`--<condition>-<property>` token to give it more than one property. Then
rebuild with `bun run generate:tokens`. The generator reads whatever
channels are declared and emits a rule for each one on every component and
target that declares that property. It does not hard-code `background-color`
as a variant's only property: the shipped variant channels are simply the
defaults. The base value of a slot likewise comes from the default
variant's declared channels where present.

The responsibility for keeping channels orthogonal belongs to the person
changing them. Do not give two conditions that can be true at the same time
the same property: adding `--hover-outline` would make hover and focus
fight over `outline`, with the later rule winning and one ring disappearing.
Choose a property no other simultaneous condition owns, and make sure the
components you style declare it as themable. Changing a channel's *value*
can also be done at runtime by redeclaring its token on `:root`
([runtime](#customising:runtime)); changing which property it owns needs a
source edit and a rebuild.

## Rules
<!--raw-typst <channels:rules> -->
A rule sets only the properties in its channel, and a rule with nothing to
declare is not written. Variant rules come before state rules, which come
in vocabulary order, so if two conditions that are true together were given
the same property, the later one would win. The defaults avoid that by
giving each condition a different property.
