# Tasks

## Working rules

- The book (`design/index.typ` and its Markdown chapters, one folder per part) is the specification. Build only what it states; when something it needs is not stated, ask before adding it.
- A component shows another component only by receiving it as data, `{ component, data }`. Inner elements that are not components are plain HTML, styled by element components and inheritance and arranged with layout helpers. There are no part components and no descendant rules.
- The build stops only where the CSS it writes would be broken. Add no other checks, rules or tests.
- Verify work by looking at it: the demo site in a browser, the book as rendered pages.

## Done

- [x] schema.dhall for Button, Card, Accordion (and their parts: AccordionTrigger, AccordionContent, CardFigure, CardBody)
- [x] Create primitive tokens (`src/styles/primitives.scss`)
- [x] Create semantic tokens (`src/styles/semantic.scss`)
- [x] Create channel tokens (`src/styles/channel.scss`)
- [x] Create generator for component tokens (L3: component × variant)
- [x] Create generator for state tokens (L4: from channels)
- [x] Create generator for CSS that consumes the tokens
- [x] Generate tokens for Button, Card, Accordion (`bun run generate:tokens`)
- [x] Button wraps bits-ui Button; Accordion wraps bits-ui Accordion; Card is Astro structure
- [x] Demo site as data: one generated JSON document, `dist/site.json`, drawn by one route with wacss components only
- [x] Token graph per component page, live editing, copy and reset
- [x] Palettes chapter: one page per palette, drawn in that palette from rendered colors (`bun run palette-swatches`); square corners
- [x] Spec rewritten in four parts — Introduction, Architecture, Aesthetics, Components — describing the intended library, with unbuilt parts marked Planned
- [x] Four palettes (kinari, matcha, aizome, shu), each with a light and a dark mode: base, surface, accent, pop, plus four status colors per mode; text derived from base; every pair ≥ 4.5:1
- [x] Palettes moved into the primitive tokens; the book is typeset in its own Sage palette
- [x] Architecture specifies generation step by step, the stylesheet's rule order and layers, and every supported customisation
- [x] Palettes chapter states the rules for making a palette: anatomy, the four colors, origin, character, derivation, legibility
- [x] Shu (vermilion) replaces Sage as a palette; the book keeps its own Sage palette
- [x] Palette pages show two tints, two tones and two shades beside every color
- [x] Aesthetics part describes the design only; commands and source listings live in Architecture
- [x] Children are passed as data (`{ component, data }`); the part components are gone. Accordion triggers are tertiary Buttons; Button draws a chevron when it has `aria-expanded` and turns it in the `open` state
- [x] Layout helpers `.box` (padding) and `.frame` (centred, clipped cell)
- [x] Card has one variant, on the surface color
- [x] Build checks reduced to conditions that would break the generated CSS
- [x] Component page graph: laid out by inheritance, top to bottom, in the palette's colors; lines for every reference at any zoom; selecting a token highlights what it affects in the accent and what affects it in the pop
- [x] Corner radius comes from one L2 token, `--border-radius`
- [x] Accordion slides open and closed in CSS (grid row transition on the item; closed bodies stay mounted and inert)
- [x] `/component`: a grid of cards, one per component in its default variant, each linking to `/component/<name>`
- [x] `/component/<name>`: every variant in a card, the state selector, and the component's arguments
- [x] Component pages: variants side by side without cards
- [x] One spec chapter per demo page in `design/demo/`; spec chapters in one folder per part
- [x] Default animation base duration 250 ms
- [x] Each palette's base and surface are derived from its accent (the prima) with CSS relative color
- [x] Every property of every variant has a `static` state token; the CSS reads only state tokens
- [x] Color roles: each schema maps its variants to a role; color properties read `--<property>-<role>` (secondary Button = accent fill, Card and Accordion = surface); palette colors are `--palette-<role>`
- [x] Full L4 matrix: every property has a token in every declared state
- [x] "Palette" names a color scheme and "mode" light or dark, everywhere: `data-mode`, `--palette-<role>`, `palette-swatches`, the Palettes chapter
- [x] Component graph highlights indirect relations in the muted text color
- [x] Select component (native select, element component); the demo's palette, state and component selectors use it
- [x] Link, NavBar and Table components; the demo's bar is a NavBar and its arguments table a Table
- [x] Inputs: TextInput, NumberInput, DateInput, ColorInput, Checkbox, TextArea
- [x] Form: renders a form from a JSON Schema, with the form's standard attributes
- [x] Padding set in L2: controls 1ch by 1.5ch, blocks of content 2rem (`--padding`, read by `.box`)
- [x] Hover ring on every interactive component: the hover channel's box-shadow moves out to `--ring-gap` (0.125rem) as it fades in; Card has no ring
- [x] Selected text takes the pop everywhere (`::selection` in the reset)
- [x] Every palette's accent and pop share one lightness and chroma per mode (L1); palettes differ only in hue
- [x] Palette pages print each color's exact oklch value (palettes-exact.json), not one measured back from 8-bit hex
- [x] Base and surface: light nearly neutral (0.985 / 0.995), dark a tinted grey (0.18 / 0.2, chroma 0.003 / 0.006), surface lighter in both; Shu a Japanese red (hue 22); StreetMap says when its tiles cannot load
- [x] TableCell element component (th, td): every table is ruled into rows; Table collapses its borders
- [x] StreetMap component: OpenStreetMap through Leaflet, with a centre, a zoom and markers
- [x] Hairline (`--color-border`) is a translucent neutral grey (`--hairline`) in every palette; Globe glows with its atmosphere on hover (oklab resting shadow, so it fades in without a dark flash; smaller in dark mode); its texture is requested when its script loads, shared by every globe
- [x] Card has no hover state (it is not interactive); Globe has no hover ring, and turns while its animation-play-state is running, which the hover channel sets
- [x] Globe hover colors from the palette: `--map-tone` (accent to pop) hue only, mixed in oklch with blue (sea) and green (land) at a 25% share, with chroma from L1 and lightness from L1 per mode (lighter in light, darker in dark) — trial
- [x] Globe timing from CSS: a turn takes its animation-duration (`--duration-turn`, 100 × base); speed changes follow the transition duration and easing
- [x] CodeBlock component (Shiki, palette syntax tokens, copy button) for every example on the component pages; Card hover is an accent border thickened by a box-shadow ring (no layout shift), through `stateValues`
- [x] Smoother `--easing`; card footers pushed to the foot (`.push` helper); Globe tilted right, with a texture of relief and sea depth
- [x] Component pages present a component as its book chapter does, live and unframed; shared vocabulary.dhall (variants, roles and their looks, categories)
- [x] Accents desaturated by 15% chroma, written in oklch; light surfaces lightened
- [x] Globe component: orthographic SVG, turned by dragging, by hover and by the arrow keys; `map` color role; a role's own color for a state (`--<property>-<role>-<state>`)
- [x] Badge component and `pressed` state; category filter of Badges above the component grid; `categories` in every schema
- [x] Component chapters laid out from each schema.dhall as the book compiles, from the schemas the generator evaluated into dist/tokens.json; descriptive text moved into the schemas
- [x] `current` state (aria-current), `.spread` helper, `--accent-color-<role>` and `--text-decoration-color-<role>` role tokens
- [x] Demo pieces as library components: Prose, ThemeSwitcher, FilterGrid, Specimen and TokenGraph; the demo has no stylesheet or components of its own
- [x] The name is written "wacss", in lowercase, everywhere (What wacss is)
- [x] Introduction: prototyping with AI agents (fewer _AI tokens_, accuracy, assurance of coverage), distinguished from _design tokens_
- [x] No block capitals anywhere (Space, type and form); the book's fonts, labels and footer come from one file, `design/style.typ`, used by every page
- [x] Book footer on every page: "wacss specification · <part> · <chapter>", lowercase, from `design/style.typ`
- [ ] Design Tokens Format (2025.10) export: resolve every token in each palette and mode with colorjs.io and write `dist/dtcg/` (tokens, per palette-and-mode overrides, resolver). The script was removed for now; it may be a feature later.
- [x] Components part: full argument, state and property reference for Accordion, Button and Card
- [x] LineChart, BarChart and PieChart components, drawn by LayerChart in the palette's chart colors (`--chart-1` to `--chart-6`); a button no component styles is plain
- [x] Dark base and surface lightness 0.19 and 0.21, dark surface chroma 0.004; accent and pop chroma 0.005 lower; text selection in the pop
- [x] Palettes are data: `src/styles/palettes.dhall` lists each palette's name, kanji, hue and description; the generator writes the hues (`--hue-<palette>`), L2 chooses the prima `--hue-accent` and derives every color from it; the pop is the hue turned `--pop-hue-offset`; status colors are shared by every palette; Sakura replaces Shu
- [x] Color hierarchy configured in `palettes.dhall`: palettes (name, kanji, hue, description), the four colors (use, turn, lightness and chroma per mode) and the semantic colors (hue, use, one tone per mode); L1 hues, L2 `--hue-accent`, `--color-<color>-<mode>` and `--color-<color>`; no `--palette-*` or role tokens; roles' color values in `vocabulary.dhall`; a component's text the inverse of its background; Sakura at hue 0, danger at 30; the Palettes chapter written from the configuration
- [x] No text or border tokens above components: text, underline and border are derived by each component from its own background (`derived` in `vocabulary.dhall`); the webpage is a component, Page (`body`, role base); L2 tokens that stand for text use `currentColor`
- [x] The webpage's fill is an L2 meaning, `--webpage-background: var(--color-base)`, read by Page's `--page-background-color`
- [x] Semantic colors renamed intent colors; intent tints `--color-<intent>-tint` and tint roles (`positive-tint`, …); syntax colors mix intent colors into the component's text
- [x] Schema `parts` (descendant elements with their own tokens and optional role) and `values` (which semantic token a component token refers to); TableCell removed: Table styles its cells as a part and renders components given as data in them; Badge intent-tint variants
- [x] Components for quizz-app, generally useful: Notice, Progress, Radio, Fieldset, Slider (bits-ui, one value or a range), Pagination, SortableList (own pointer and keyboard dragging), Stat, Toolbar (roving focus), ModeToggle; `.visually-hidden` helper
- [x] A palette is every semantic-level color, named after its accent: decor colors (base, surface, accent, pop; `decor` in `palettes.dhall`) and intent colors; glossary grouped by group and subgroup
- [x] American spelling, color, throughout; the overview's sources table has a Maintenance column and lists every source
- [x] Pointer states (hover, active) apply only to interactive elements, so a Badge that is a label has no hover
- [x] SortableList: the dragged item follows the pointer, the others glide aside, and every move settles over the item's transition tokens
- [x] Badge and Chip: a Badge is a label and has no state but static; a Chip is a toggle button (aria-pressed); the demo's filter is a SegmentedControl of Chips; Button's rules exclude chips
- [x] Component categories defined in `vocabulary.dhall` with what makes a component one, and listed in the book; Content renamed Display; Chip and ModeToggle are inputs, Link navigation, Toolbar action
- [x] The spec reads what the code holds: the component list from the generator, states (with selectors, pointer flag and meaning), variants (with meaning), the interactive elements and the color properties from `vocabulary.dhall`, the channel table from the channel tokens, the build commands from `package.json`, glossary names from the data; a generated token reference holds every L1 and L2 value, and the prose quotes values from it
- [x] Charts: the accent, then the pop, then the intent colors
- [x] Channel migration: L3 is one slot per themable property (`--<component>-<property>`), with no variant or state in its name; L4 channel tokens (`--<condition>-<property>`) in `channel.scss` hold each variant's and state's effect (variant `background-color`, hover `box-shadow`, focus `outline`, active `transform`, open `rotate`, current `font-weight`, disabled `opacity`, buffering `filter`). Removed color roles and per-component role maps, `stateValues`, the L4 matrix, state-specific L4 tokens, role-specific state colors, `pressed` and `loading` (now `buffering`). Default variant `tertiary` is surface, `secondary` accent, `primary` pop and the intent variants their colors; text is derived from each component's own background, so `inverse` is not a condition. Hover and focus own different properties so both rings show together; the one-channel-per-condition map is a user-selectable default, remappable in `channel.scss`, and conditions true at the same time must stay orthogonal.
- [x] Component tokens use CSS property names: a part named `text` uses `--<component>-color`, not a made-up `text-color`, and Footer links are Links styled by `--link-color` rather than Footer-owned link tokens.
- [x] Every schema declares a level (primitive, composite or block) and a function (display, input or action); the vocabulary defines both, the generator validates them, and the book lists them. A card is a composite display, a form a composite action, and NavBar, Footer, Hero, Section and Page are blocks.
- [x] SegmentedControl: one bordered control holding groups of Chips, one choice per group; arrow keys, Home and End choose within a group, and `segmentedchange` reports `{ name, value }`.
- [x] The demo component grid is figures without cards; two separated SegmentedControls filter by level and function, each single-choice with All, combining with AND, and the pressed chip is filled with the accent.
- [x] The book's Components part groups chapters under display, input and action, each with primitive, composite and block subsections, read from the vocabulary and the schemas.
- [x] Text is near-black or near-white at 0.9 opacity, whichever contrasts more with the component's background; accent tones were moved to lightness 0.72 light and 0.4 dark so every fill meets WCAG AAA, and `palette-swatches` fails below 7:1.
- [x] Intent colors keep fixed hues, mixed in oklch with `intent.mix` percent of the prima's complement; all tokens now sit in a `wacss.tokens` layer, so a plain `:root` override of a decor or intent color wins in every mode.
- [x] The token graph sits on each component's page before its arguments; the graph's component Select navigates to the chosen component's page.
- [x] The demo uses Astro's `ClientRouter` for smooth navigation; its page controls are bound again on `astro:page-load`.
- [x] `/design` is gone: its variants and token graph live on each component's page, and the navigation bar links only to `/component`.
- [x] The component grid has a 144 rem centred measure, twice the demo's usual width, and a 16 rem gap between figures; the level and function filters are separate, centred, content-sized controls.
- [x] Demo sample data is stored as JSON in `src/site/samples.json`, read by the site generator.
- [x] Source comments use TypeDoc-style `/** ... */` blocks instead of `// Purpose:` prefixes.
- [x] The book bundles subset Noto Serif and Noto Sans CJK JP fonts; every Typst build passes `--font-path design/fonts`, so Japanese glyphs do not need installed fonts.
- [x] The title page shows only a large, top-right 和 and `wacss`; the inside cover carries the eyebrow, subtitle, summary, status, version and date.

## Next

- [x] Compute the book's colors with colorjs.io instead of a browser; `palette-swatches` resolves the same configuration and token values without Chromium

- [ ] Bring back a Design Tokens Format export of the resolved tokens, if there is a use for it ([planned](#build:planned))
- [ ] Decide whether variants need more than their `background-color` channel by default (today: one channel each, remappable in `channel.scss`)
- [ ] Package exports for stylesheet, tokens, schemas and components
- [ ] Card figure: hydrate interactive figure components (figures are server-rendered only)
- [ ] Contrast check in `bun run build` (today `palette-swatches` checks it, and only `build:book` runs it)
- [ ] Minified stylesheet with mangled L3 names (L4 channel names stay readable)
- [ ] Remaining layout helpers if needed (sidebar, cover, reel)
- [ ] Next components, each with a schema.dhall and a bits-ui wrapper
- [ ] Form: fields for `object` and `array` properties (today they have none)
- [ ] `load-object` and `dhall-wasm` are GitHub dependencies; pin them to commits or publish them

## Marketing and small-business components

- [x] MediaBlock: a figure (Image, Icon, Stat or map) with an eyebrow, heading, text, an optional list and actions; the figure placed on top, at the start or at the end. It replaces Feature.
- [x] `.switcher` layout helper, which places a MediaBlock's figure beside its text
- [ ] Section: an eyebrow, `items` (an array of children) and an `arrangement` (stack, grid, switcher or cluster), so every marketing band is described as data
- [ ] One heading group (eyebrow, title, text) shared through `prelude.dhall` by Hero, Section and MediaBlock
- [ ] PricingPlan: name, price, period, a CheckList of what is included, an action, and a highlighted option
- [ ] ContactDetails: address, phone, email and opening hours
- [ ] SocialLinks, Breadcrumbs, Video
- [x] An L2 display size for Hero's heading (`--font-size-display`) and a heading letter-spacing token (`--letter-spacing-heading`)
- [ ] A display font token
- [ ] A quieter band than the surface, so neighbouring Sections can alternate base and surface, and one shared band padding
- [ ] Card: make its 3 : 4 shape optional, so longer text is never cropped
- [ ] One shared child loader instead of a copy of `load` in each Astro component
- [x] Blocks and composites are borderless by default, through the L2 token `--border-width-container`
- [ ] `palettes.dhall`: optional `decor` and `intent` colors in a palette's entry, per mode, replacing the colors derived from its hue; written into its `data-palette` rule and checked by `palette-swatches` like any other color
- [x] Themes: `themes.dhall` with a default palette, levers and bundled fonts per theme, chosen with `data-theme`; the default theme, Wa, uses system fonts, and Maru, Hon and Kaku bundle OFL fonts (Nunito, Fraunces, Source Serif 4, Space Grotesk)
- [x] Theme levers: `--font-heading`, `--letter-spacing-heading`, `--box-shadow-container` and `--font-size-display`; Hero's title at the display size and Section's heading at the heading size
- [x] The demo has a theme selector; choosing a theme resets the palette to the theme's own
- [x] Hero and Section bands span the page while their content keeps the measure
- [x] A variant rule redeclares the derived colors made from its fill, so text follows a dark fill as well as a light one

## Token levels: L1 quantized values, L2 defaults by use, L3 component defaults

- [x] Spec: each level's job stated in the token hierarchy; no L2 token is named after a CSS property or named for or specific to one component; no fallback to `--<property>`
- [x] Remove the property-named L2 defaults and the generator's fallback to them; a property without a schema value stops the build
- [x] Add the L2 defaults by use that replace them (`--padding-control-*`, `--padding-content`, `--gap-content`, `--border-width-hairline`, `--border-radius-corner`, `--outline-*-focus`, `--box-shadow-rest`, `--transform-rest`, `--filter-rest`, `--opacity-rest`, `--min-block-size-target`, `--aspect-ratio-media`, `--underline-thickness`)
- [x] Give every schema explicit `values` that reference them
- [x] Set Shiki's syntax variables on CodeBlock's root and the chart and LayerChart variables on each chart's root; delete the map colors, map primitives and intent tints, which nothing used
- [ ] Decide whether L1 records each scale as a base and a step or as its steps (`--space-1` …)
- [x] Large surfaces are never saturated: Hero, Section and Footer offer only the tertiary variant; a call to action is colored by its Button alone
- [x] Palette tones: near-neutral base and surface with a clear step between them; the accent deep in light mode and light in dark; the pop the accent's hue, deeper and stronger; the secondary variant a soft wash of the accent (`--wash`); every fill still passes WCAG AAA
- [x] Decluttered marketing pages: Hero, Section and Footer span the page with content on `--measure-band` and band spacing `--padding-band-block`; eyebrows are accent text, not boxes; Hero's introduction at `--font-size-lede`; MediaBlock icons on `--color-wash` without a border; NavBar links without underlines; Kaku keeps two-pixel borders on controls only; Section's link part no longer selects Buttons
- [x] Dark base and surface at chroma 0.0012 and 0.0015, so dark backgrounds read as neutral grey in every palette
- [x] Spacious defaults: band spacing `--padding-band-block` at 9rem, a wide stack space before a band's items, a wider grid gap, roomier control padding, body leading 1.65; a clear heading scale (`--font-size-display` with `--line-height-display`, `--font-size-title`, `--font-size-heading`); supporting text at `--ink-soft`; containers flat and unpadded unless a theme sets the L1 `--container-inset`
- [x] A theme sets only levers that apply across the library; no lever is named for or used by one component
- [x] Font primitives: the systemfontstack.com stacks as `--font-family-serif`, `--font-family-sans` and `--font-family-mono`; semantic `--font-family-body` (sans), `--font-family-heading` (serif) and `--font-family-code` (mono)
- [x] Helper options are registered as not inheriting, so nested helpers keep their own defaults
- [x] Chart series take the accent first, the intent colors next and the pop last, so neighbouring series differ in hue
- [x] Grid is a block component that lays out the components given to it as data; it owns the class `grid`, so the grid layout helper is retired
