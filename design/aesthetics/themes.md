<!-- This chapter is written from the theme configuration, src/styles/themes.dhall, read through -->
<!-- dist/tokens.json. -->
# Themes
<!--raw-typst <themes> -->
A theme is every style of wacss together: a default palette, the fonts,
and the type, spacing, corners, borders, depth and motion. wacss ships <!--raw-typst #generated.themes.themes.len() --> themes: <!--raw-typst #listed(generated.themes.themes.map(t => title-case(t.name))) -->. They are set in
`src/styles/themes.dhall`, the top of the theme hierarchy, and this chapter
is written from that file.

## A few levers
<!--raw-typst <themes:levers> -->
Because every value in wacss is derived from a few bases and steps, a theme
needs to set only a few tokens to look entirely different. These are its
levers. Each applies across the whole library: a theme sets quantized L1
values and these few library-wide L2 defaults, never a token named for or
used by one component. A value for one component is component
customization ([customising](#customising)), not a theme:

<!--raw-typst
#table(
  columns: (auto, 1fr),
  [Lever], [What it changes],
  ..generated.themes.levers.map(l => (raw(l.name), l.changes)).flatten(),
)
-->

A theme's colors are its palette's. A theme names the palette it uses by
default; `data-palette` can still choose another, so any theme can be
shown in any palette, and in either mode.

## The default theme
<!--raw-typst <themes:default> -->
The first theme, Wa, is the default and sets no token: its values are the
primitive and semantic tokens themselves. It uses the system font stacks
from systemfontstack.com, the L1 primitives `--font-family-sans`,
`--font-family-serif` and `--font-family-mono`, so a page in the default
theme looks native
on every device and loads no font.

## Packaged themes
<!--raw-typst <themes:packaged> -->
Every other theme bundles open-source fonts, licensed under the SIL Open
Font License, in `src/fonts`. The build writes a font face for each and
copies the files beside the stylesheet. A browser downloads a font only
when a theme that uses it is in effect, so packaged themes cost a page
nothing until they are chosen.

<!--raw-typst
#table(
  columns: (auto, auto, auto, 1fr),
  [Theme], [Palette], [Fonts], [Character],
  ..generated.themes.themes.map(t => (
    strong(title-case(t.name) + " " + t.kanji),
    title-case(t.palette),
    if t.fonts.len() == 0 [System] else { t.fonts.map(f => f.family).dedup().join(", ") },
    t.description,
  )).flatten(),
)
-->

<!--raw-typst
#for t in generated.themes.themes.filter(t => t.tokens.len() > 0) {
  heading(level: 3, title-case(t.name) + " " + t.kanji)
  table(
    columns: (auto, 1fr),
    [Token], [Value],
    ..t.tokens.map(k => (raw(k.name), raw(k.value))).flatten(),
  )
}
-->
