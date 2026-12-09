# Space, type and form
<!--raw-typst <aesthetics:form> -->
## Space
<!--raw-typst <form:space> -->
Whitespace carries structure. Related things sit close together and
unrelated things further apart, so grouping is clear before color or
type have said anything. Every distance comes from one step, a quarter of
the font size (`--space-step: 0.25`), giving 4, 8, 12 and 16 pixels at a
16-pixel font size. Only a few multiples are used; when a gap seems to
need a new value, the arrangement usually needs rethinking instead.
Padding is set once, in L2, and shared: a control's is `--padding-control-block`
by `--padding-control-inline`, <!--raw-typst #resolved("--padding-control-block") --> by <!--raw-typst #resolved("--padding-control-inline") -->, so it follows the width of the
control's own text; a block of content, such as a card's body or an
accordion's, has `--padding-content`, <!--raw-typst #resolved("--padding-content") -->, through the box layout helper.
Components measure space in `em` and pages in `rem`
([units](#tokens:units)).

## Type
<!--raw-typst <form:type> -->
Type sizes come from one base and a ratio of 1.2, a minor third, which
separates headings from body text without shouting. Headings are two steps
above body text, and a page's one main heading, such as a Hero's, is set at
the display size, two steps above a heading. Three weights come
from one base and a step of 100: body, interface and heading. Body text
is held to about 68 characters per line, with a line height of 1.65. The
fonts are L1 primitives, the system font stacks `--font-family-sans`,
`--font-family-serif` and `--font-family-mono`; the semantic tokens choose
among them, `--font-family-body` for text and `--font-family-heading` for
headings, by default the sans and the serif stack;
other themes change the font, the ratio and the weights
([themes](#themes)).

Text is never set in block capitals: no label, heading, button, footer or
table head is written or transformed into upper case, in components, in
the demo or in this book. Headings and labels use title case or sentence
case; emphasis comes from size, weight and spacing instead.

## Shape and depth
<!--raw-typst <form:shape> -->
A surface can be any color. The palettes wacss ships give the base and
the surface near-neutral tones, so with them a block or a composite — a
band, a hero, a card, a media block, a footer — sits on a near-neutral
fill and a page stays close to neutral however strong its palette. Color
is then spent on small things that can be acted on or that mark a state:
buttons, links, focus and hover rings, badges, chips and the intent of a
notice ([a quiet interface](#intent:quiet)). A Section can also take the
primary emphasis, the pop, for a call to action.

Corners are square: the radius step is zero, so the border radius derived
from it is zero too. Blocks and composites are borderless by default: a
section, a card, a media block or a testimonial is set apart by space and
by a small change of tone, never by a line around it. Their border width is
the L2 token `--border-width-container`, zero, so one redeclaration
draws every one of them again. Primitives and controls, such as a button
or a text input, keep the hairline border of `--border-width-hairline`. In the default theme nothing is
told apart by shadow (a theme may raise cards and testimonials with
`--box-shadow-container`, and set their content in by `--container-inset`); a shadow appears as a ring around an interactive
control in reply to the pointer.

## Bands
<!--raw-typst <form:bands> -->
A marketing page is a column of bands: a Hero, Sections and a Footer.
Each band spans the page and holds its content to one width,
`--measure-band`, so every band's content starts on the same left edge.
Bands are separated by generous space above and below,
`--padding-band-block`, nine times the page's base space, not by lines or
fills. Within a band, the space between a heading and its introduction is
`--gap-intro`, and the space between the introduction and the items that
follow it is wider still, sixteen steps of the page's space, set by the
band's stack; items in a grid stand well apart.

Headings step down clearly: a page's main heading at `--font-size-display`
on tight leading, `--line-height-display`; a band's heading at
`--font-size-title`; an item's at `--font-size-heading`. Supporting text,
such as an introduction, an item's description or a quotation, is softer
than its heading: it keeps `--ink-soft` of the text color. Body text is set
on generous leading, a line height of 1.65. Controls have room around their
label, so a button reads as a calm, deliberate target. A container with a
surface of its own, such as a card or a quotation, is flat and unpadded
unless a theme raises it, so its text lines up with the band's edge;
`--container-inset` gives raised containers their room.

Nothing that labels is drawn as a box. An eyebrow above a heading is small
text in the accent, `--font-size-eyebrow` at `--font-weight-eyebrow`,
tracked by `--letter-spacing-eyebrow` and cased by `--text-transform-eyebrow`,
which leave it as written unless a theme sets them. An
introduction beneath a page's main heading is one step larger than body
text, `--font-size-lede`. A media block's icon sits on the surface color,
`--color-surface`, without a border, and its heading is set at the
lede size, a step below the heading of the band it is in. Links in a
navigation bar are not underlined; links in running text are.

## Arrangement
<!--raw-typst <form:arrangement> -->
Pages are arranged with the layout helpers ([layout
helpers](#helpers:layout)), never with component styles. Layouts take their shape from
their content: they reflow when content needs room rather than at fixed
breakpoints, and content is never cropped to keep a grid intact. A view
has a single focal point and a clear path through it. Empty space marks
the pauses between sections. Balance comes from unequal weights — an
offset heading, columns of different widths — while baselines, gutters
and reading order stay consistent, so the asymmetry reads as composition
rather than accident. The visual order always matches the source order.
