# Overview
<!--raw-typst <overview> -->
This part specifies wacss precisely enough to implement, extend or
customise it. It covers the maintained sources, the rules the generator
follows, the stylesheet it writes and the supported ways to change the
result.

## Sources and outputs
<!--raw-typst <overview:sources> -->
| File | Holds | Maintenance |
| --- | --- | --- |
| `src/styles/palettes.dhall` | The color configuration: the palettes, the decor colors and the intent colors | maintained |
| `src/styles/themes.dhall` | The theme configuration: the themes, their default palettes, the levers they set and the fonts they bundle | maintained |
| `src/fonts/<family>/` | The open-source fonts the packaged themes bundle, each with its license | maintained |
| `src/styles/_palettes.scss` | The color configuration as Sass maps, for the primitives and the semantic tokens | generated |
| `src/styles/primitives.scss` | L1 primitive tokens, including the hue of every palette and every intent color | maintained |
| `src/styles/semantic.scss` | L2 semantic tokens and the palette and mode switching | maintained |
| `src/styles/channel.scss` | L4 channel tokens: the single property each variant and state owns | maintained |
| `src/styles/helpers.scss` | The reset, layout helpers and the reduced-motion rule | maintained |
| `src/components/vocabulary.dhall` | The shared vocabulary: variants, states, derived color templates, color properties, interactive elements, component levels, functions and categories | maintained |
| `src/components/prelude.dhall` | Definitions the schemas share | maintained |
| `src/components/<Name>/schema.dhall` | One component's contract | maintained |
| `src/components/<Name>/<Name>.svelte` or `.astro` | The component itself | maintained |
| `src/lib/generateTokens.ts` | The generator | maintained |
| `src/lib/Render.astro` | The shared renderer: draws components given as data, hydrating those that respond to input | maintained |
| `src/site/samples.json` | The sample data each component's demo instance shows | maintained |
| `scripts/generate-site.ts` | Writes the demo site as JSON | maintained |
| `dist/site.json` | The demo site: every page as wacss components given as data | generated |
| `scripts/generate-tokens.ts` | The build that runs it | maintained |
| `dist/wacss.css` | The complete stylesheet | generated |
| `dist/fonts/` | The bundled fonts, beside the stylesheet that points to them | generated |
| `dist/tokens.css` | Every token on `:root` | generated |
| `dist/tokens.json` | Every token with its references, the color configuration, the vocabulary, and each component's metadata | generated |

The maintained styles are SCSS; what is built and distributed is CSS.
Generated files begin with a comment saying so and are never edited.

## From a decision to a pixel
<!--raw-typst <overview:flow> -->
A value passes through four levels. A primitive (L1) records a raw
choice, such as a palette's accent color. A semantic token (L2) gives it a
meaning, such as "the accent fill". A component token (L3) applies a
meaning to one property of one component, in a slot named
`--<component>-<property>`. A channel token (L4) is an alternative, orthogonal
way to style that component: one variant or state and the single CSS
property it owns, such as `--focus-outline`. The generated CSS reads the
component's L3 slots; a variant or state rule sets a slot from its channel
token. There are no per-variant component tokens, no state tokens and no
variant × state matrix. The next chapter defines the levels; the chapters
after it define how tokens and rules are generated.

## The build
<!--raw-typst <overview:build> -->
`bun run generate:tokens` compiles the four SCSS sources, reads their
tokens, loads every component schema, generates every component's L3 tokens
and CSS, and writes `dist/`. It stops, naming the component and the
problem, only where the CSS it would write would be broken
([checks](#schema:checks)). It enforces no other rule, and wacss has
no test suite: what the library should do is stated in this book, and is
verified by looking at the demo site. The complete
procedure is specified in [generation](#generation) and
[the stylesheet](#stylesheet).
