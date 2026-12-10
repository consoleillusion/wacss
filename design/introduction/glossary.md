# Glossary
<!--raw-typst <glossary> -->
Terms are grouped: a group names a family of terms, and a subgroup a
family within it. A row whose subgroup is empty defines a term of the
group as a whole.

<!-- Each entry is (group, subgroup, term, meaning). Entries of one group, and of one subgroup within -->
<!-- it, are adjacent; their group and subgroup cells are merged down the rows they share. -->
<!--raw-typst
#let entries = (
  ("Theme", "", "Theme", [Every style of wacss together: the palette in effect, the fonts, type sizes and weights, spacing, border radius, shadows, motion and what each variant and state does. A theme is the values of the hand-written tokens, L1, L2 and L4, and is changed by redeclaring them (#link(<customising:runtime>)[changing a value at runtime]). It contains a palette, and the palette its modes; it does not contain layouts. The themes wacss ships are #listed(generated.themes.themes.map(t => title-case(t.name))), listed in `themes.dhall` and chosen with `data-theme`; each names a default palette (#link(<themes>)[themes]).]),
  ("Theme", "", "Lever", [One of the few L1 or L2 tokens a theme sets to give it its character, such as `--font-family-heading` or `--border-radius-step` (#link(<themes:levers>)[levers]).]),
  ("Theme", "", "Theme configuration", [`src/styles/themes.dhall`: the themes, with their default palettes, the levers they set and the fonts they bundle, and the list of levers. The top of the theme hierarchy.]),
  ("Palette", "", "Palette", [Every color of the semantic level: the decor colors and the intent colors, in a light and a dark mode. The accent is central: a palette is named after its accent, whose hue is its prima, and every decor color is made from that hue. #title-case(colors.palettes.first().name) is both a palette and its accent. The palettes are #listed(colors.palettes.map(p => title-case(p.name))), listed in `palettes.dhall` and chosen with `data-palette`. A palette is one part of a theme: spacing, type, shape and motion belong to the theme, not to the palette.]),
  ("Palette", "", "Prima", [The palette's hue, `--hue-accent`, from which its decor colors are made. The only token that knows which palette is in effect.]),
  ("Palette", "", "Mode", [Light or dark, chosen with `data-mode`. Every palette has both modes. A mode chooses the lightness and chroma of every color of the palette in effect, and changes nothing but color.]),
  ("Palette", "", "Color configuration", [`src/styles/palettes.dhall`: the palettes, the decor colors and the intent colors. The top of the color hierarchy; nothing else holds a color value.]),
  ("Palette", "Decor", "Decor colors", [The colors a page is made of, made from the palette's hue: #listed(colors.decor.map(c => c.name)).]),
  ("Palette", "Decor", "Base", [The background of the page.]),
  ("Palette", "Decor", "Surface", [The color of anything raised from the background, such as a card or a panel; the fill of the default variant, `tertiary`.]),
  ("Palette", "Decor", "Accent", [The color the palette is named for: deep in light mode and light in dark, so it stands clear of the page. The focus ring, a checked control, a selected segment and the fill of the `secondary` variant.]),
  ("Palette", "Decor", "Pop", [The accent's hue, deeper and stronger, kept for critical emphasis: the fill of the `primary` variant, for the main call to action, and of selected text.]),
  ("Palette", "Intent", "Intent colors", [The colors that report the intent of what they mark: #listed(colors.intent.colors.map(c => c.name).sorted()). Each has its own hue, the same in every palette. Also the fills of the intent variants. Not to be confused with semantic tokens, the token level L2.]),
  ("Palette", "Intent", "Danger", [Something destructive, or something that failed: a wrong answer, an error.]),
  ("Palette", "Intent", "Informational", [A neutral notice: something to know, with nothing to do.]),
  ("Palette", "Intent", "Positive", [Success or confirmation: a right answer, a saved change.]),
  ("Palette", "Intent", "Warning", [Caution: a risk that can still be reversed.]),
  ("Layout", "", "Layout", [The way a page is structured: where its components sit and how they reflow. A layout is built from layout helpers in the page's markup, never from component styles or tokens, and is not part of a theme (#link(<form:arrangement>)[arrangement]).]),
  ("Layout", "", "Layout helper", [One class in `helpers.scss`, such as `.stack` or `.cluster`, that sets only layout properties (#link(<helpers:layout>)[layout helpers]).]),
  ("Token", "", "Design token", [A CSS custom property of wacss, at one of the four levels. In this book, "token" alone always means a design token.]),
  ("Token", "", [_AI token_], [A unit of text read or written by a language model; the measure of an AI agent's cost. Unrelated to design tokens.]),
  ("Token", "Level", "Primitive token (L1)", [A quantized value: a literal on one of a few scales — space, type, radius, border, depth, motion or hue. It belongs to no component. Hues come from the color configuration; the rest are hand-written.]),
  ("Token", "Level", "Semantic token (L2)", [A default that components can reference: a design decision that holds across the library, named for its meaning, never for a CSS property, and never for or specific to one component. The palette's colors are written from the color configuration; the rest are hand-written.]),
  ("Token", "Level", "Component token (L3)", [A component default: a generated token named `--<component>-<property>`, one for every styled property of a component, part or pseudo-element, whose value references the L2 default its schema chose. No variant or state appears in its name.]),
  ("Token", "Level", "Channel token (L4)", [A hand-written token named `--<condition>-<property>` in `channel.scss`: what one variant or state does to one CSS property. The shipped map, two channels per variant and one per state, is a default that a library user can remap or extend.]),
  ("Component", "", "Element component", [A component selected by element name.]),
  ("Component", "", "Class component", [A component selected by a single class.]),
  ("Component", "", "Child", [A component given to another component as data, `{ component, data }`. A Table's cell, a Card's figure and an Accordion's section may each be one.]),
  ("Component", "", "Category", [What a component is for: #listed(vocabulary.categories.map(c => c.name)), each defined in `vocabulary.dhall` (#link(<using:categories>)[categories]). A component may be in more than one.]),
  ("Component", "", "Level", [How much a component contains: #listed(vocabulary.levels.map(l => l.name)), from a primitive leaf to a full-width block. Each schema declares one.]),
  ("Component", "", "Function", [What a component is for at its simplest: #listed(vocabulary.functions.map(f => f.name)). A form is an action even though it contains inputs; a card displays even when it contains actions. Each schema declares one.]),
  ("Component", "", "Part", [A set of descendant elements a component styles with tokens of its own, such as a Table's cells or a Slider's thumbs. Declared in the schema's `parts`.]),
  ("Component", "Property", "Themable property", [A CSS property whose value is controlled by tokens, and which a channel may set.]),
  ("Component", "Property", "Structural property", [A CSS property with a fixed value the component needs in order to work.]),
  ("Component", "Condition", "Variant", [A named emphasis a component can take, such as `primary`. The default is `tertiary`, which adds no class. There are no color roles or per-component role maps: a variant's fill comes from its channel.]),
  ("Component", "Condition", "State", [A condition a component can be in, such as `hover`. The default state is `static`; pairs such as open and closed are one state.]),
  ("Component", "Condition", "Channel", [One condition — a variant or a state — and the single CSS property it owns, defined by its L4 channel token. Conditions that can be true at the same time must own different properties, so hover uses `box-shadow` and focus `outline` and both rings show together.]),
  ("Component", "Condition", "Derived color", [A text, underline or border color, which a component makes from its own background by a template in `vocabulary.dhall`. There are no derived-color tokens above components.]),
  ("Site", "", "Site file", [One JSON file that is a whole website: its language, its pages, each a title, a description and a list of items, and its redirects (#link(<site:file>)[the site file]).]),
  ("Site", "", "Item", [A component given as data in a site file, `{ component, data, children }`: its title, its arguments and the items it holds.]),
  ("Site", "", "Binary", [`wacss`, the program that checks a site file and builds it into a website, with everything it needs built in (#link(<site>)[building a site]).]),
  ("Site", "", "Browser", [What a component runs in the browser, declared by its schema's `browser`: #listed(vocabulary.browser.map(b => b.name)). A component without it runs nothing there (#link(<site:browser>)[in the browser]).]),
  ("Site", "", "Island", [A component that runs in the browser, drawn on its own inside a `wacss-island` element, which the loader makes live with the props it was drawn with.]),
)
-->

<!-- How many rows from index i on share the value that key(entry) gives. -->
<!--raw-typst
#let run(i, key) = {
  let n = 1
  while i + n < entries.len() and key(entries.at(i + n)) == key(entries.at(i)) { n += 1 }
  n
}
-->

<!--raw-typst
#table(
  columns: (auto, auto, auto, 1fr),
  [Group], [Subgroup], [Term], [Meaning],
  ..entries.enumerate().map(((i, (group, sub, term, meaning))) => {
    let cells = ()
    // A group's cell, and a subgroup's within it, is written on the first of its rows and spans them.
    if i == 0 or entries.at(i - 1).at(0) != group {
      cells.push(table.cell(rowspan: run(i, e => e.at(0)), strong(group)))
    }
    if i == 0 or entries.at(i - 1).at(0) != group or entries.at(i - 1).at(1) != sub {
      cells.push(table.cell(rowspan: run(i, e => (e.at(0), e.at(1))), sub))
    }
    cells + (term, meaning)
  }).flatten(),
)
-->

In token names, `<component>`, `<condition>` and `<property>` are
placeholders. An L3 name holds a component and a CSS property, with a
pseudo-element's name before that property when needed; an L4 name holds a
condition and a property. The words "variant" and "state" never appear in
a component token name.
