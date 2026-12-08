# Variants
<!--raw-typst <variants> -->
A variant is a named emphasis a component can take, such as `primary`. All
variants are global: they are defined once, in `src/components/vocabulary.dhall`,
and a component lists the ones that make sense for it. A variant does not
have its own component tokens: it changes the values of one shared set of
slots through its channel.

## The vocabulary
<!--raw-typst <variants:vocabulary> -->
<!--raw-typst
#table(
  columns: 3,
  [Variant], [Default channel token], [For],
  ..vocabulary.variants.map(v => {
    let token-name = "--" + v.name + "-background-color"
    let t = tokens.find(t => t.name == token-name)
    (raw(v.name), if t == none { none } else { raw(token-name) }, v.meaning)
  }).flatten(),
)
-->

The variants are defined, in this order, in `src/components/vocabulary.dhall`;
the first is the default. The default channel tokens are hand-authored in
`src/styles/channel.scss`: `tertiary` is `--color-surface`, `secondary` is
`--color-accent`, `primary` is `--color-pop`, and `positive`, `warning`,
`danger` and `informational` are their intent colors. Every variant's
`--<variant>-background-image` is `none`: an image over the fill, such as a
gradient, is given by a theme. Text is derived from
the background, so no dark-surface variant is needed. That mapping is a default: a library user can give a variant a different
channel, or more than one, in `channel.scss`
([choosing your own channels](#channels:choosing)).

A component lists a subset of the vocabulary. Variants express emphasis;
visual treatments such as "outline" or "ghost" are not variants. There are
no per-component color roles: the same variant name means the same emphasis
in every component.

## In markup
<!--raw-typst <variants:markup> -->
The default variant, `tertiary`, has no class. Every other variant is a
class on the component's root element, and is only ever styled together with
the component:

```html
<button>Save</button>
<button class="secondary">Publish</button>
<button class="primary">Publish now</button>
<article class="card secondary">…</article>
```

## How a variant styles a component
<!--raw-typst <variants:recipes> -->
The component has one L3 token per themable property, named
`--<component>-<property>`; a non-default variant rule sets the properties it
owns from its channel tokens. With the shipped defaults, a variant owns
`background-color` and `background-image`, so the rule is:

| Rule | Effect |
| --- | --- |
| Base | Each slot takes its L3 value; on the default variant those are `var(--tertiary-background-color)` and `var(--tertiary-background-image)` |
| `.secondary` | `--<component>-background-color: var(--secondary-background-color)` and `--<component>-background-image: var(--secondary-background-image)` |
| `.primary` | `--<component>-background-color: var(--primary-background-color)` and `--<component>-background-image: var(--primary-background-image)` |

The variant rule redeclares the slot on the matched element; the base rule
reads that slot, so the computed property follows. A user who declares another channel for a variant gets another declaration
in that variant's rule, provided the component declares the property as
themable. The generator applies every channel token declared for the
variant; it does not treat `background-color` as the only possibility.
There is no variant name in an L3 token, no per-variant L3 recipe and no
state token: the variant rule changes the shared slot in place.

Because text, underline and border are derived from the component's own
background slot, changing the background with a variant changes them too,
without further tokens ([the color hierarchy](#foundations:color)). A
component's tokens are its own, so a button inside a card keeps its own
colors whatever the card's are.
