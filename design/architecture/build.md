# Build and outputs
<!--raw-typst <build> -->
## Commands
<!--raw-typst <build:commands> -->

<!-- What each script in package.json does. The table is written from package.json, so a script -->
<!-- without a description here, or a description without a script, stops the book. -->
<!--raw-typst
#let does = (
  "generate:tokens": [Check `palettes.dhall` and write it to `src/styles/_palettes.scss`, compile the styles, check every schema against the vocabulary, generate L3 tokens and CSS, and write `dist/`. `_palettes.scss` is generated and not kept in the repository.],
  "generate:site": [Write the demo site as one JSON document, `dist/site.json`, from `dist/tokens.json` and `src/site/samples.json`, and copy `dist/tokens.json` to `public/tokens.json` for the TokenGraph (#link(<demo:data>)[the site as data]). Neither file is kept in the repository],
  "dev": [Generate the tokens and the site, then serve the demo site],
  "build": [Generate the tokens and the site, then build the demo site into `demo-dist/`],
  "preview": [Serve the demo site as built in `demo-dist/`, to check it before publishing],
  "palette-swatches": [Compute every palette and mode with colorjs.io from `dist/tokens.json`, fail if any derived text falls below WCAG AAA on its fill, then write `design/palettes.json`, each color as the opaque hex it would be drawn with in the Palettes chapter, and `design/palettes-exact.json`, each color as its oklch value before rounding, from which the chapter prints it. No browser is needed],
  "build:book": [Compile this book, in a dark and a light edition. It first runs `generate:tokens` and `palette-swatches`, because the Palettes chapter reads its colors from `dist/tokens.json` and the files `palette-swatches` writes, so a change to `palettes.dhall` reaches the book in one step. Typst is given `--font-path design/fonts`, so the bundled Noto CJK subsets render Japanese glyphs without installed fonts. Each component chapter is laid out from the component's `schema.dhall` as the book compiles (#link(<schema:chapters>)[component chapters])],
  "globe-relief": [Write `src/components/Globe/relief.webp`, Globe's texture of relief and sea depth, from the Blue Marble image `planet.jpeg` in the npm package `@freetiler/nasa-bluemarble`, which is too large to be a dependency. Run only to change the texture; the file is committed],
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
schema checks run as part of generation, `palette-swatches` checks every
text-and-fill pair against WCAG AAA, and the token hierarchy is verified
by inspecting it on the demo site's design page.

## Outputs
<!--raw-typst <build:outputs> -->
| File | Contents |
| --- | --- |
| `dist/wacss.css` | The complete stylesheet ([assembly](#stylesheet:assembly)) |
| `dist/tokens.css` | Every token, L1 to L4, in the `wacss.tokens` layer, without the helpers or component rules |
| `dist/tokens.json` | See below |
| `dist/site.json` | The demo site as one JSON document ([the site as data](#demo:data)) |
| `public/tokens.json` | A copy of `dist/tokens.json`, served beside the demo site for the TokenGraph |

The demo site is built by Astro with Vite. Three of its dependencies
need telling apart: bits-ui, @xyflow/svelte and LayerChart are left out
of Vite's dependency pre-bundling, and LayerChart and its
@layerstack helpers are bundled into the server build
(`resolve.noExternal`), because they ship Svelte source that Node
cannot load on its own.

`tokens.json` has five members. `vocabulary` is the shared vocabulary,
`colors` the color configuration and `themes` the theme configuration,
each as the generator read it, so the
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

## Planned
<!--raw-typst <build:planned> -->
| Addition | Purpose |
| --- | --- |
| Design Tokens Format export | Resolve every token in each palette and mode with colorjs.io and write a DTCG document to `dist/dtcg/`, so design tools and agents can read the tokens in a published standard. Removed for now; it may be a feature later. |
| `dist/wacss.min.css` | A minified stylesheet in which generated L3 names are shortened. L1, L2 and L4 channel names stay readable, so products can still customise them at runtime. |
| Package exports | Publish the stylesheet, tokens, schemas and components so wacss can be installed and restyled from another project. |
