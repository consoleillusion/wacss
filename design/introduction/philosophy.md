# Philosophy and principles
<!--raw-typst <philosophy> -->
wacss holds that an interface should earn attention rather than demand
it. The Aesthetics part describes how that looks and moves. This chapter
sets out the rules of construction that make the result dependable; each
is enforced by the architecture rather than left to discipline.

## The schema is the contract
<!--raw-typst <philosophy:schema> -->
A component's tokens and CSS come only from its schema. If the schema does
not declare something, the component cannot do it; if it does, the
generator styles it in every combination.

## Values are derived, not repeated
<!--raw-typst <philosophy:derived> -->
Only foundations are written by hand: primitive tokens, semantic tokens
and channel tokens. Every other token is generated as an expression over
the level below it. A value therefore has exactly one source.

## Foundations hold bases, not scales
<!--raw-typst <philosophy:bases> -->
A primitive records a base and a step or ratio, never a pre-computed
series. There is one spacing step, not a list of spacing sizes; each size
is calculated where it is needed.

## Behaviour is defined once
<!--raw-typst <philosophy:behaviour> -->
What a variant or a state does — which CSS property it owns, and what it
sets that property to — is defined once for the whole library, by the
channel tokens in `src/styles/channel.scss`. A component chooses which of
its properties it declares as themable; it cannot define a hover of its
own. The shipped map, two channels for each variant and one for each state,
is a default, not a fixed rule: a library user can remap a channel or give a condition more
than one, so long as conditions that can be true together stay
orthogonal ([choosing your own channels](#channels:choosing)).

## One selector per component
<!--raw-typst <philosophy:selector> -->
A component is selected by its native element wherever one exists, so
plain HTML is styled without any class: a `<button>`, a `<form>` or a
`<table>` looks like a wacss component however it was written. A class
selects a component only when no native element expresses it, and classes
are otherwise used as little as possible: one for each non-default
variant, and the layout helpers. State selectors add no
specificity, and there are no descendant selectors. A component shows
another component only by receiving it as data
([children](#schema:children)).

## A designed cascade
<!--raw-typst <philosophy:cascade> -->
Every rule wacss writes sits in a named cascade layer, in a fixed order,
beneath anything a product writes. Precedence is decided by layer, not by
specificity contests.

## Native first, data in
<!--raw-typst <philosophy:native> -->
Components use native HTML wherever it does the job, and bits-ui where
behaviour is needed that HTML lacks. Each is wrapped so that it needs only
data. JavaScript is used only where the platform cannot provide the
behaviour.

## Theming happens at the root
<!--raw-typst <philosophy:root> -->
Four things are kept apart. A *theme* is every style together — the
palette, the fonts, spacing, border radius, shadows and motion — and is
the values of the hand-written tokens. A *palette* is the theme's colors,
made from its accent. A *mode*, light or dark, is how a palette is shown;
every palette has both. A *layout* is how a page is structured, and is
not part of the theme.

The theme, the palette and the mode are chosen on the `html` element with
`data-theme`, `data-palette` and `data-mode`, and a theme's own tokens
can also be redeclared on `:root`; none of them is set anywhere else. A
theme brings a default palette, which `data-palette` overrides. Every generated token resolves on the
root, so a change there reaches the whole page. A layout is the one
exception: it is written into each page with layout helpers, so changing
the theme, palette or mode never moves anything.

## Mechanism and taste are separate
<!--raw-typst <philosophy:separation> -->
The architecture fixes how values flow; the aesthetics choose what the
values are. Anyone who disagrees with a default changes a token — at
runtime for its value, or in `channel.scss` followed by a rebuild for the
property a condition owns. Nobody has to change the generator, a schema
or a component to restyle wacss.

## When principles conflict
<!--raw-typst <philosophy:conflict> -->
Usability and accessibility take precedence over every aesthetic
preference. Beyond that: clarity before decoration, consistency before
novelty, predictability before cleverness, and observed behaviour before
assumption.
