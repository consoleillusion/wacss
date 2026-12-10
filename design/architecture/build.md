# Build and outputs
<!--raw-typst <build> -->
## Commands
<!--raw-typst <build:commands> -->

<!-- What each script in package.json does. The table is written from package.json: a script -->
<!-- without a description here has an empty cell, and a description without a script is not shown. -->
<!--raw-typst
#let does = (
  "generate:tokens": [Write `palettes.dhall` to `src/styles/_palettes.scss`, compile the styles, generate L3 tokens and CSS, and write `dist/`. `_palettes.scss` is generated and not kept in the repository.],
  "build:site": [Generate the tokens, then compile every component for the wacss binary into `dist/site/` (#link(<site:binary>)[how the binary is built])],
  "build:cli": [Run `build:site`, then compile the wacss binary, `cli/target/release/wacss`, which embeds `dist/`],
  "build": [Run `build:cli`, then build the demo site from `src/site/site.json` into `demo-dist/` with the binary (#link(<demo:data>)[the site as data])],
  "dev": [Run `build:cli`, then serve the demo site with the binary, building it again whenever `src/site/site.json` changes],
  "palette-swatches": [Compute every palette and mode with colorjs.io from `dist/tokens.json`, then write `design/palettes.json`, each color as the opaque hex it would be drawn with in the Palettes chapter, and `design/palettes-exact.json`, each color as its oklch value before rounding, from which the chapter prints it. No browser is needed],
  "build:book": [Compile this book, in a dark and a light edition. It first runs `generate:tokens` and `palette-swatches`, because the Palettes chapter reads its colors from `dist/tokens.json` and the files `palette-swatches` writes, so a change to `palettes.dhall` reaches the book in one step. Typst is given `--font-path design/fonts`, so the bundled Noto CJK subsets render Japanese glyphs without installed fonts. Each component chapter is laid out from the component's `schema.dhall` as the book compiles (#link(<schema:chapters>)[component chapters])],
  "globe-relief": [Write `src/components/Globe/relief.webp`, Globe's texture of relief and sea depth, from the Blue Marble image `planet.jpeg` in the npm package `@freetiler/nasa-bluemarble`, which is too large to be a dependency. Run only to change the texture; the file is committed],
)
-->
<!--raw-typst
#table(
  columns: 2,
  [Command], [Does],
  ..scripts.keys().map(k => (raw("bun run " + k + if k == "globe-relief" { " <planet.jpeg>" } else { "" }), does.at(k, default: []))).flatten(),
)
-->

The build has no checks, and wacss has no tests; the binary's check of a
site file applies the schemas to the site's data ([checks](#site:checks)).
The token hierarchy is verified by
inspecting it in the token graph on each component's page of the demo site
([the token graph](#page-component-single:graph)).

## Outputs
<!--raw-typst <build:outputs> -->
| File | Contents |
| --- | --- |
| `dist/wacss.css` | The complete stylesheet ([assembly](#stylesheet:assembly)) |
| `dist/tokens.css` | Every token, L1 to L4, in the `wacss.tokens` layer, without the helpers or component rules |
| `dist/tokens.json` | See below |
| `dist/site/server.js` | Every component compiled for the server, in one ES module, which the binary runs in QuickJS ([drawing a page](#site:drawing)) |
| `dist/site/client/` | The code the browser runs: the loader, and each component's module, script and stylesheet ([in the browser](#site:browser)) |

The components are compiled by the Svelte compiler and bundled by Bun
(`scripts/build-site.ts`). For the server, the bundle is built for a server
target with the `svelte` export condition, so Svelte and the libraries that
use it resolve to their server builds; for the browser, they resolve to
their browser builds.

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
channel tokens, and every other field of its schema. `scripts/build-site.ts` reads from it the components to compile and what
each runs in the browser; the binary embeds it, checks a site's data against
the components' arguments in it, and writes it beside every site it builds,
where the TokenGraph reads it to draw the token graph; this book reads it to list the components and to quote token
values.

`dist/` is rebuilt on every run and is not committed.

## Planned
<!--raw-typst <build:planned> -->
| Addition | Purpose |
| --- | --- |
| Design Tokens Format export | Resolve every token in each palette and mode with colorjs.io and write a DTCG document to `dist/dtcg/`, so design tools and agents can read the tokens in a published standard. Removed for now; it may be a feature later. |
| `dist/wacss.min.css` | A minified stylesheet in which generated L3 names are shortened. L1, L2 and L4 channel names stay readable, so products can still customise them at runtime. |
| Package exports | Publish the stylesheet, tokens, schemas and components, with the `wacss:components` and `wacss:render` modules the components that show others need, so wacss can be installed and restyled from another project. |
