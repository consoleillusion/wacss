# Build and outputs
<!--raw-typst <build> -->
## Commands
<!--raw-typst <build:commands> -->

<!-- What each script in package.json does. The table is written from package.json, so a script -->
<!-- without a description here, or a description without a script, stops the book. -->
<!--raw-typst
#let does = (
  "generate:tokens": [Check `palettes.dhall` and write it to `src/styles/_palettes.scss`, compile the styles, check every schema against the vocabulary, generate L3 tokens and CSS, and write `dist/`. `_palettes.scss` is generated and not kept in the repository.],
  "dev": [Generate, then serve the demo site],
  "build": [Generate, then build the demo site into `demo-dist/`],
  "preview": [Serve the demo site as built in `demo-dist/`, to check it before publishing],
  "palette-swatches": [Render every palette and mode in Chrome and write `design/palettes.json`, each color as the hex it is drawn with in the Palettes chapter, and `design/palettes-exact.json`, each color as the browser computes it before rounding, from which the chapter prints its oklch value. It uses a browser so that every value is the one the stylesheet renders, resolved by a real CSS engine through its references, relative colors and mixes, rather than recomputed],
  "export:tokens": [After generation, resolve every token in a browser in every palette and mode, and write the Design Tokens Format files to `dist/dtcg/` (#link(<build:dtcg>)[below])],
  "build:book": [Compile this book, in a dark and a light edition. It first runs `generate:tokens` and `palette-swatches`, because the Palettes chapter reads its colors from `dist/tokens.json` and the files `palette-swatches` writes, so a change to `palettes.dhall` reaches the book in one step. Each component chapter is laid out from the component's `schema.dhall` as the book compiles (#link(<schema:chapters>)[component chapters])],
  "globe-relief": [Write `src/components/Globe/relief.webp`, Globe's texture of relief and sea depth, from the Blue Marble image `planet.jpeg` in the npm package `@freetiler/nasa-bluemarble`, which is too large to be a dependency. Run only to change the texture; the file is committed],
  "build:dhall-plugin": [Build the Typst plugin that evaluates Dhall, `design/dhall.wasm`, from `design/dhall-plugin/`. It needs Rust with the `wasm32-unknown-unknown` target, and is run only when the plugin changes],
)
-->
<!--raw-typst
#let missing = scripts.keys().filter(k => k not in does)
-->
<!--raw-typst
#let extra = does.keys().filter(k => k not in scripts)
-->
<!--raw-typst
#if missing.len() > 0 { panic("package.json scripts without a description: " + missing.join(", ")) }
-->
<!--raw-typst
#if extra.len() > 0 { panic("descriptions of scripts not in package.json: " + extra.join(", ")) }
-->
<!--raw-typst
#table(
  columns: 2,
  [Command], [Does],
  ..scripts.keys().map(k => (raw("bun run " + k + if k == "globe-relief" { " <planet.jpeg>" } else { "" }), does.at(k))).flatten(),
)
-->

There is no separate verification step and there are no tests: the
schema checks run as part of generation, and the token hierarchy is
verified by inspecting it on the demo site's design page.

## Outputs
<!--raw-typst <build:outputs> -->
| File | Contents |
| --- | --- |
| `dist/wacss.css` | The complete stylesheet ([assembly](#stylesheet:assembly)) |
| `dist/tokens.css` | Every token, L1 to L4, without the helpers or component rules |
| `dist/tokens.json` | See below |
| `dist/dtcg/` | Every token in the Design Tokens Format ([below](#build:dtcg)) |

The demo site is built by Astro with Vite. Two of its dependencies
need telling apart: bits-ui, @xyflow/svelte and LayerChart are left out
of Vite's dependency pre-bundling, and LayerChart and its
@layerstack helpers are bundled into the server build
(`resolve.noExternal`), because they ship Svelte source that Node
cannot load on its own.

`tokens.json` has four members. `vocabulary` is the shared vocabulary and
`colors` the color configuration, each as the generator read it, so the
demo and this book need not evaluate Dhall to know them. `tokens` is a list
of every token as recorded during generation: `name`, `level`, `group`, `value` and
`refs`. L4 tokens have the group `channel`, and generated L3 tokens have the
component's name; there are no generated L4 tokens. `components` maps each
component's title to its `name`,
`description`, `element`, `variants` (an array, in vocabulary order),
`states`, `arguments`, `required`, and `channels`: for each variant and
state that uses one, the names of the CSS properties it takes from its
channel tokens, and every other field of its schema. The demo site reads
this file to list its components, draw the token graph and force states on its
samples; this book reads it to list the components and to quote token
values.

`dist/` is rebuilt on every run and is not committed.

## The Design Tokens Format
<!--raw-typst <build:dtcg> -->
`bun run export:tokens` writes every token in the Design Tokens Community
Group's format, version 2025.10 (designtokens.org/tr/2025.10), so that
design tools and AI agents can read wacss's tokens in a published
standard. It writes three kinds of file to `dist/dtcg/`:

| File | Contents |
| --- | --- |
| `wacss.tokens.json` | Every token, as it resolves in the default palette, Kinari, and mode, dark |
| `<palette>-<mode>.tokens.json` | For each palette and mode, the tokens whose value differs from the default |
| `wacss.resolver.json` | A resolver with one set, the default tokens, and one modifier, `palette-mode`, whose contexts are each palette and mode, the first palette, dark, by default |

Tokens are grouped as `generateTokens` groups them: `primitives`,
`semantic`, `channel` (the L4 channels), and one group per component (L3).
A token keeps its
name without the leading dashes, so `--button-background-color`
becomes `button.button-background-color`, and its description names
its level, such as `L3`.

The format has types for colors, dimensions, durations, cubic Béziers,
numbers, font families and weights, and shadows, but it has no
calculations: a value is a literal or a reference. Each token is
therefore exported in one of three ways:

1. A token whose CSS value is a single reference, `var(--x)`, becomes an
   alias, `{group.x}`, so the hierarchy is kept.
1. Any other token is exported resolved, as the browser computes it in
   that palette and mode, with its CSS kept under
   `$extensions["org.wacss"].css`. Colors are written in oklch.
   Dimensions are resolved to pixels at a root font size of 16 px, since
   the format allows only `px` and `rem`.
1. A token the format has no type for, such as a percentage, a transform,
   a filter or a keyword, is listed with its CSS under the root's
   `$extensions["org.wacss"].unsupported`.

The CSS remains the source of every value; these files are generated
from it and never edited.

## Planned
<!--raw-typst <build:planned> -->
| Addition | Purpose |
| --- | --- |
| Contrast check | Fail the build if any text color on any fill, in any mode of any palette, falls below WCAG 2.2 AA. Today this is checked by hand from `design/palettes.json`. |
| `dist/wacss.min.css` | A minified stylesheet in which generated L3 names are shortened. L1, L2 and L4 channel names stay readable, so products can still customise them at runtime. |
| Package exports | Publish the stylesheet, tokens, schemas and components so wacss can be installed and restyled from another project. |
