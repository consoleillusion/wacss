# Customising wacss
<!--raw-typst <customising> -->
wacss is customised by changing hand-written tokens and schemas. Nothing
generated is ever edited, and no page adds selectors of its own. This
chapter lists every supported change, from the smallest to the largest.

## Which tokens to change
<!--raw-typst <customising:which> -->
L1 primitives, L2 semantic tokens and L4 channels are meant to be changed
from outside the library. L3 names are generated, and the planned minified
stylesheet will shorten them ([planned](#build:planned)). A product
therefore never refers to a component slot to restyle it; it changes what
the slot is made from. A channel's *value* can be redeclared at runtime;
changing which property a condition owns means editing `channel.scss` and
rebuilding.

## Changing a value at runtime
<!--raw-typst <customising:runtime> -->
Any L1, L2 or L4 token can be redeclared in a product's own CSS. wacss
writes its tokens into the first cascade layer, so an unlayered `:root`
block wins over wacss's mode and palette rules without `!important`,
whatever the mode:

```css
:root {
  --hue-sakura: 355;                     /* one palette's hue, at runtime */
  --color-accent: oklch(0.68 0.08 355);  /* override a decor color */
  --color-positive: oklch(0.42 0.09 150); /* override an intent color */
  --border-radius-corner: 0.25em;        /* round every corner */
  --ring-gap: 0.25rem;                   /* a wider gap before the hover ring */
  --secondary-background-color: var(--color-pop); /* a louder secondary */
  --duration-interaction: 120ms;         /* quicker feedback */
}
```

A theme is made this way: a `:root` block that redeclares the tokens
whose values it changes, palette and mode included or left to
`data-palette` and `data-mode`. Layouts are not part of it.

A decor or intent color set here is the color in use in both modes. The
shipped `--color-<color>-dark` and `--color-<color>-light` values still
exist: a mode-specific override can be made in a `[data-mode="…"]` block,
and a palette-specific one in a `[data-palette="…"]` block.

| To change | Redeclare or edit |
| --- | --- |
| One palette's hue, or an intent color's fixed hue | Its primitive, `--hue-<palette>` or `--hue-<intent>`; for good, its entry in `palettes.dhall` |
| A decor or intent color in use, in either mode | Its L2 meaning, `--color-<color>`, in an unlayered `:root` block |
| The webpage's fill, and Page's text with it | The L2 meaning `--webpage-background`, in an unlayered `:root` block |
| The lightness or chroma of one color in one mode, in every palette | For good, its entry in `palettes.dhall`; at runtime, `--color-<color>-<mode>` |
| How far each intent color is pushed from a prima near it | `intent.mix` in `palettes.dhall`, then regenerate |
| How a color is derived, in every palette | The L2 meaning, such as `--color-ring`; for text, underlines and borders, the `derived` templates in `vocabulary.dhall` |
| The border of every block and composite, none by default | The L2 token `--border-width-container` |
| Spacing, type, radii, shadows or timing everywhere | The L1 step or base, or the L2 meaning built from it |
| The value one kind of component shares, such as every control's padding | The L2 default its schemas reference |
| The fill of one variant everywhere | Its L4 channel, `--<variant>-background-color` |
| An image over one variant's fill everywhere, such as a gradient | Its L4 channel, `--<variant>-background-image` |
| What a state does everywhere | Its L4 channel, `--<state>-<property>` |
| How a component's text is made from its background | The `color` template in `vocabulary.dhall`, then regenerate |

## Choosing your own channels
<!--raw-typst <customising:channels> -->
A library user can choose the channels for variants and states. The shipped
defaults give each variant two channels, `background-color` and
`background-image`, and each state one — the CSS properties they own — but
that is a default, not a hard-coded limitation. To remap or add a
channel, edit `src/styles/channel.scss`: rename a token to give a condition
a different property, or add another `--<condition>-<property>` token to
give it more than one. Then rebuild with `bun run generate:tokens`.

The generator emits a rule for whatever channels are declared, provided
the component declares the property as themable. Every non-default variant
rule applies every channel declared for that variant, not only
`background-color`, and the default variant's base value comes from its
declared channels where present. For example, adding `--focus-font-weight`
makes focus change `font-weight` on every component that declares it, with
no change to the generator or to any schema. Adding a variant or a state
means adding its channel token there too.

Channels must stay orthogonal: two conditions that can be true at the same
time must not own the same property. That is why the shipped channels put
focus on `outline` and hover on `box-shadow` — a focused control can also be
hovered, and both rings then show instead of one replacing the other. Do not
add `--hover-outline`, for instance: hover and focus would cancel each
other. Choose a property no simultaneous condition owns, and check that the
components you want to affect declare it as themable.

## Adding a theme
<!--raw-typst <customising:theme> -->
1. Add an entry to `src/styles/themes.dhall`: its name, its name in
   Japanese, a description, its default palette, the levers it sets and
   the fonts it bundles ([levers](#themes:levers)). A theme sets only the
   levers: quantized L1 values and library-wide L2 defaults, never a token
   named for or used by one component.
1. Put each font file it bundles, a `woff2` under an open-source license,
   in `src/fonts/<family>/` with its license, and list it in the theme's
   `fonts` with its family, weight range and style.
1. Run `bun run generate:tokens`, which writes the theme's rule and font
   faces and copies its fonts to `dist/fonts`. The Themes chapter reads
   the list, so the theme appears there. To offer it on the demo site, add
   it to the ThemeSwitcher's `themes` in `src/site/site.json`.

The theme is then selected with `data-theme="<theme>"`.

## Adding a palette
<!--raw-typst <customising:palette> -->
1. Add an entry to `src/styles/palettes.dhall`: its name, its name in
   Japanese, its hue and a description. The first entry is the default.
1. Run `bun run generate:tokens`, which declares its hue and its
   `data-palette` rule, and `bun run palette-swatches`. The book's palette
   pages read the list, so the palette appears there. To offer it on the
   demo site, add it to the ThemeSwitcher's `palettes` in
   `src/site/site.json`.
1. Read its contrast in the Palettes chapter's legibility table, and confirm that
   its accent and pop stand clear of the intent colors.

The palette is then selected with `data-palette="<palette>"`.

## Changing the colors every palette shares
<!--raw-typst <customising:colors> -->
The lightness and chroma of each color in each mode, the pop's turn, the
intent colors' fixed hues and their lightness, chroma and `mix` with the
prima's complement are entries in `src/styles/palettes.dhall`. Change
them there and run `bun run generate:tokens` and `bun run palette-swatches`;
the tokens, the demo and the Palettes chapter follow.

## Adding a component
<!--raw-typst <customising:component> -->
1. Create `src/components/<Name>/` and write `schema.dhall`
   ([fields](#schema:fields)). Choose its variants and states from
   the vocabulary, list its themable and structural properties, and
   describe its arguments.
1. Give every themable property a value in `values`, referencing the L2
   default chosen for that use or a shared set from `prelude.dhall`,
   unless the default variant's channel or a derived color gives it. If no
   L2 default fits a new kind of use, add one to `semantic.scss`, named for
   its meaning, not for the property.
1. Write the component in Svelte, `<Name>.svelte`, wrapping a bits-ui
   component if it needs behaviour that HTML lacks. Put the variant
   class on its root element, omitting it for the default variant,
   `tertiary`. Any other component it shows is passed to it as data,
   `{ component, data }`, and drawn by Child ([children](#schema:children));
   one that runs in the browser is drawn by Render, so that it becomes an
   island. Inner elements that are not components are plain HTML, arranged
   with layout helpers.
1. If it runs in the browser, declare `browser` in its schema: `hydrate`
   if Svelte should make it live, `render` if it can only be drawn in the
   browser, or `enhance` with a script, `<Name>.client.ts`, that binds
   behaviour to its markup ([in the browser](#site:browser)).
1. Run `bun run generate:tokens`. The component then appears in the book
   and in every list of components the generator writes; `bun run
   build:cli` builds it into the binary. To show it on the demo site, add
   it to `src/site/site.json`: an item in the component grid and a page of
   its own ([the site as data](#demo:data)).

## Adding a state
<!--raw-typst <customising:state> -->
States are a closed vocabulary, because each needs a selector. To add
one, add it to `states` in `src/components/vocabulary.dhall`, with its
selector, whether it is a pointer state, and its meaning (its position
there is its rule order); add a channel token for it to `channel.scss`,
choosing a property no simultaneous state owns; and list it in the schemas
of the components that support it.

## Adding a variant
<!--raw-typst <customising:variant> -->
A component gains one of the variants by listing it in its schema. A new
variant is added, with its meaning, to `variants` in
`src/components/vocabulary.dhall`; give it a channel token in
`channel.scss` (the defaults use `--<variant>-background-color`), and list
it in the schemas that should offer it. There are no color roles to add.
