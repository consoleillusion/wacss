# wacss

`wacss` is a semantic, token-driven, class-light CSS system and Svelte
component library inspired by wabi-sabi and Western editorial minimalism. The
name comes from 和 (*wa*) — harmony, balance and belonging: harmony between
users, developers and web standards.

The idea is simple: hand-author a small set of foundational tokens, the
channel tokens that say what variants and states do, and one `schema.dhall`
per component. Everything else — component tokens and the CSS that applies
them — is generated. Components take data and render accessible UI, relying on
native HTML and CSS wherever possible and using JavaScript only where the
platform needs it.

A whole website is one JSON file of components given as data. The `wacss`
binary checks it against the component schemas and builds it into a static
site, with the stylesheet, fonts and browser code built in:

```sh
wacss check site.json         # report every problem
wacss build site.json out/    # write the site to out/
wacss serve site.json         # serve it at http://127.0.0.1:4321/, rebuilt on change
```

## Status

The token pipeline, the component library and the demo site work. The book in
`design/` is the specification; see `design/TASKS.md` for what is done and
what is planned.

## How it works

Four levels of CSS custom property carry every value:

| Level | Pattern | Example | Held in |
| --- | --- | --- | --- |
| L1 primitive | `--<name>` | `--space-step`, `--hue-sakura` | `src/styles/primitives.scss` |
| L2 semantic | `--<name>` | `--color-accent`, `--padding-control-inline` | `src/styles/semantic.scss` |
| L3 component-property | `--<component>-<property>` | `--button-background-color` | generated from each schema |
| L4 channel | `--<condition>-<property>` | `--hover-box-shadow`, `--secondary-background-color` | `src/styles/channel.scss` |

L3 holds one slot per themable property, with no variant or state in its name.
A variant or state rule sets that slot from its L4 channel token. There are no
per-variant component tokens, no state tokens and no variant × state matrix.

The shipped channels give every variant one property, `background-color`, and
each state one CSS property: hover `box-shadow`, focus `outline`, active
`transform`, open `rotate`, current `font-weight`, disabled `opacity` and
buffering `filter`. Focus and hover own different properties, so a control
that is both hovered and focused shows both rings. These defaults are not
fixed limitations: edit `src/styles/channel.scss` to remap a channel or give a
condition more than one, then rebuild with `bun run generate:tokens`. Keep
channels orthogonal — conditions that can be true together must not claim the
same property.

The default variant is `tertiary` (the surface fill); the others are
`secondary` (accent), `primary` (pop) and the intent variants. Text is
derived from the component's own background. `static` is the default state.
The generator writes one stylesheet
with cascade layers, and palette and mode are chosen on `<html>` with
`data-palette` and `data-mode`.

## Repository layout

```text
design/                 Specification (Markdown chapters compiled to PDF by Typst)
src/styles/             L1, L2, channel and helper SCSS
src/components/<Name>/  schema.dhall and <Name>.svelte, plus <Name>.client.ts for an enhanced component
src/lib/                The token generator, the shared renderer and the server and browser halves of drawing a page
scripts/                Build scripts
cli/                    The wacss binary (Rust, with QuickJS)
src/site/site.json      The demo site, as a site file
dist/                   Built CSS, tokens and component bundles (generated, not committed)
```

## Working on it

You need [Bun](https://bun.sh/) and [Rust](https://rustup.rs/). Typst is needed only to rebuild the book; the book uses the
bundled Noto CJK font subsets in `design/fonts`, so Japanese glyphs do not depend on installed
fonts.

```sh
bun install
bun run generate:tokens   # dist/wacss.css, dist/tokens.css, dist/tokens.json
bun run build:site        # dist/site/: the components compiled for the binary
bun run build:cli         # cli/target/release/wacss
bun run dev               # serve the demo site: /component and /component/<name>
bun run build             # demo site to demo-dist/
bun run build:book        # design/wacss-spec.pdf and design/wacss-spec-light.pdf
```

## Deploying the demo to Vercel

The demo is built by the binary in a GitHub Action (`.github/workflows/deploy-demo.yml`) on
every push to `main`, and uploaded to Vercel prebuilt; Vercel builds nothing itself, and
`vercel.json` turns off its builds from Git. The action needs three repository secrets:
`VERCEL_TOKEN`, `VERCEL_ORG_ID` and `VERCEL_PROJECT_ID`.

`/` redirects to `/component`. The site needs no environment variables or server functions.

## Releases

Pushing a version tag attaches the binary for Linux (x86-64), macOS (Apple silicon) and
Windows (x86-64) to the release (`.github/workflows/release-binaries.yml`).

## License

MIT — see [LICENSE](LICENSE).
