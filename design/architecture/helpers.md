# Reset and layout helpers
<!--raw-typst <helpers> -->
`helpers.scss` is written by hand. It is not generated, and it styles no
component.

## Reset
<!--raw-typst <helpers:reset> -->
The `wacss.reset` layer sets `box-sizing: border-box` on everything,
removes default margins from the body, headings, paragraphs, figures,
quotations and definition lists, aligns
table headings to the start and cells to the top, makes links take the
color of the text around them, sets code in `--font-family-code` and lets
a `pre` scroll sideways, removes the default
frame of a fieldset, keeps `hidden` content hidden whatever display a component gives it,
gives an island's wrapper, `wacss-island`, `display: contents`, so that it takes no part in
layout ([islands](#site:browser)),
colors selected text with `--selection` and `--selection-ink` (the pop,
with near-black or near-white text), leaves a button that no component styles plain,
makes media
block-level and no wider than its container, lets form controls inherit
the document font, sets the root's font family and line height, and sets headings in the heading font, `--font-family-heading`, with the heading weight, line height and tracking, `--letter-spacing-heading`. The
body's background, text, font size and line height are not set here: the
body is the Page component, which makes its text from its background as
every component does ([the color hierarchy](#foundations:color)). One rule, inside
`@media (prefers-reduced-motion: reduce)`, shortens every transition and
animation to an instant. It and the rule that keeps `hidden` content
hidden are the only rules in wacss that use `!important`.

Outside the layers, one rule, inside
`@media (prefers-reduced-motion: no-preference)`, opts every page into
view transitions between documents, `@view-transition { navigation: auto; }`:
moving from one page of a site to another fades between them where the
browser supports it, and changes at once where it does not or where motion
is reduced.

## Layout helpers
<!--raw-typst <helpers:layout> -->
A layout is the way a page is structured. It is written into the page
with layout helpers and belongs to the page, not to the theme: changing
the theme, the palette or the mode never changes a layout.

A layout helper arranges a page, not a component. It sets only layout
properties — `display`, position, flex and grid structure, gaps, margins, padding,
sizes, overflow and clipping, and `white-space` — never color or type. Each helper is one class.
Options are custom properties set on the element, such as
`--stack-space: 2`; they are local to that element and are neither tokens
nor channels. Each is registered with `@property` as not inheriting, so a
helper nested in another, such as the stacks inside a band's items, keeps
its own default. The switcher's `--switcher-threshold` is the exception:
the switcher's children read it from the switcher. Helpers read only L1 and L2 tokens; they do not declare a
variant or state channel. Spacing is a multiple of `--space-page`, so it is
measured in `rem`.

| Helper | Arranges | Options |
| --- | --- | --- |
| `.visually-hidden` | Nothing on screen: the element is read by assistive technology but not shown, such as a live announcement or a label beside an icon | none |
| `.stack` | Children in a column with even spacing | `--stack-space` |
| `.push` | In a stack, the element and those after it at the far end | none |
| `.cluster` | Children in a wrapping row | `--cluster-space`, `--cluster-justify`, `--cluster-align` |
| `.box` | Padding on every side: the L2 `--padding-content` | `--box-padding` |
| `.spread` | Two groups at either end of a row, wrapping when space runs out | `--spread-space` |
| `.frame` | A cell that centres its content and clips what overflows | none |
| `.switcher` | Children side by side in equal shares, all stacked at once when the container is narrower than the threshold, so none sits beside and some below | `--switcher-threshold`, `--switcher-space` |
| `.center` | A centred column with a maximum width | `--center-measure`, `--center-gutter` |
| `.wide-only` | Shown, as a flex row, only when the viewport is at least 48rem wide | none |
| `.narrow-only` | Shown only when the viewport is narrower than 48rem | none |

Helper class names never coincide with a component or variant name.
Equal cells that fit as many to a row as the space allows are not a
helper but a block component, Grid, which lays out the components it is
given as data; any element with the class `grid` is laid out as a Grid
([Grid](#grid)).
