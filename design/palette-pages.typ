// The drawn palette pages at the end of the Palettes chapter. The chapter's prose is
// Markdown; this file holds only the Typst layout that draws one page per palette and mode.
#import "style.typ": serif, mono, cjk, label-text, page-footer
#import "palette-data.typ": palette-list, decor, intent, swatches, exact, title-case

// A color with its variations: two tints (toward white), two tones (toward
// grey) and two shades (toward black), from lightest to darkest. The small
// squares touch the main square and each other.
#let variations(col) = (
  color.mix((col, 50%), (white, 50%), space: oklab),
  color.mix((col, 75%), (white, 25%), space: oklab),
  color.mix((col, 75%), (rgb("#808080"), 25%), space: oklab),
  color.mix((col, 50%), (rgb("#808080"), 50%), space: oklab),
  color.mix((col, 75%), (black, 25%), space: oklab),
  color.mix((col, 50%), (black, 50%), space: oklab),
)
// `outlined` draws a hairline around a whole swatch, above its fills.
#let outlined(width, height, edge, body) = box(width: width, height: height, {
  body
  place(top + left, rect(width: width, height: height, stroke: 0.5pt + edge, fill: none))
})
// The variations sit in a column on the left of the square, towards the middle of the page.
#let swatch(col, size, edge) = {
  let v = variations(col).map(x => rect(width: size / 6, height: size / 6, fill: x, stroke: none))
  outlined(size + size / 6, size, edge, grid(
    columns: (size / 6, size),
    rows: (size / 6,) * 6,
    grid.cell(x: 1, y: 0, rowspan: 6, rect(width: size, height: size, fill: col, stroke: none)),
    ..v,
  ))
}
#let swatch-small(col, size, edge) = {
  let v = variations(col).map(x => rect(width: size / 3, height: size / 3, fill: x, stroke: none))
  outlined(size + size * 2 / 3, size, edge, grid(
    columns: (size, size / 3, size / 3),
    rows: (size / 3,) * 3,
    grid.cell(rowspan: 3, rect(width: size, height: size, fill: col, stroke: none)),
    ..v,
  ))
}

// A color written in CSS oklch notation: lightness as a percentage, chroma, hue in degrees.
#let okl(value) = {
  // A color's oklch value as it is defined, from its computed CSS: oklch(…) as written, and
  // an rgb(…) color converted exactly; lightness, chroma and hue as plain numbers.
  let num(x, d) = str(calc.round(x, digits: d))
  if value.starts-with("oklch(") {
    let (l, ch, h) = value.slice(6, -1).split(" ").map(float)
    "oklch(" + num(l, 3) + " " + num(ch, 4) + " " + num(h, 1) + ")"
  } else {
    let (r, g, b) = value.slice(value.position("(") + 1, -1).split(",").map(x => int(x.trim()))
    let (l, ch, h, _) = oklch(rgb(r, g, b)).components()
    "oklch(" + num(l / 100%, 3) + " " + num(ch, 4) + " " + num(h.deg(), 1) + ")"
  }
}

// Swatch outlines are a neutral grey, partly transparent, so they take no color from the palette.
#let edge = rgb(50%, 50%, 50%, 40%)

// One page drawn in one mode of one palette. `t` holds its colors as drawn (hex), `x` the same
// colors as computed, whose oklch values are printed.
#let palette-page(t, x, name, kanji, description, mode) = {
  let c(k) = rgb(t.at(k))
  // The page's text and border, made from the base as Page makes them; muted text is the text
  // at 68%, as the demo draws captions.
  let ink = c("text-base")
  let muted = color.mix((ink, 68%), (c("color-base"), 32%), space: oklch)
  let label(body) = label-text(body, fill: muted)
  // The color's name and its oklch value share a line; the value stays muted.
  let color-heading(title, key, title-size, value-size) = box[
    #text(font: serif, size: title-size, title)#h(5pt)#text(size: value-size, font: mono, fill: muted, okl(x.at(key)))
  ]

  page(
    fill: c("color-base"),
    margin: (x: 28mm, top: 26mm, bottom: 24mm),
    footer: page-footer(ink, muted),
  )[
    #set text(fill: ink)
    #set par(leading: 0.85em)

    // Two columns: the mode, name and description on the left, aligned left and wrapping
    // within it; the palette's Japanese name on the right in its own column, written
    // vertically and sized so that it fills the height of the text beside it.
    #let chars = kanji.clusters()
    #let glyph = if chars.len() > 1 { 62pt } else { 118pt }
    // The heading sits on the palette's surface, which runs out to the left, right and top
    // edges of the page; the page margins remain its padding, and it is padded below.
    #block(
      width: 100%,
      fill: c("color-surface"),
      // Beneath it, a 1px rule in the pop at a tenth of its opacity, edge to edge.
      stroke: (bottom: 0.75pt + c("color-pop").transparentize(90%)),
      outset: (x: 28mm, top: 26mm),
      inset: (bottom: 9mm),
      below: 10mm,
      grid(
        columns: (58%, 1fr),
        align: (left + top, right + top),
        stack(
          spacing: 0pt,
          stack(spacing: 10pt, label[#mode], text(font: serif, size: 36pt, name)),
          v(7mm),
          text(size: 10pt, description),
        ),
        stack(
          spacing: 8pt,
          ..chars.map(k => text(font: cjk, size: glyph, weight: "light", fill: c("color-accent"), top-edge: "bounds", bottom-edge: "bounds", k)),
        ),
      ),
    )

    #v(9mm)

    // The decor colors on the right half of the page, one row each: the title and value and
    // then the color's use on the left, wrapping within the half, and the swatch, with its
    // tints, on the right.
    #grid(
      columns: (1fr, 1fr),
      [],
      block(
        width: 100%,
        below: 6mm,
        stack(
          ..decor.map(col => ("color-" + col.name, title-case(col.name), col.use)).enumerate().map(((i, (key, title, use))) => block(
            width: 100%,
            inset: (y: 3.5mm),
            grid(
              columns: (1fr, 18mm + 18mm / 6),
              column-gutter: 5mm,
              align: (left + horizon, right + horizon),
              stack(
                spacing: 6pt,
                color-heading(title, key, 13pt, 6.4pt),
                block(above: 0pt, inset: (top: 3pt), text(size: 8.5pt, use)),
              ),
              swatch(c(key), 18mm, edge),
            ),
          )),
        ),
      ),
    )

    #v(1mm)
    #line(length: 100%, stroke: 0.5pt + c("border-base"))
    #v(6mm)
    #grid(
      columns: (auto, 1fr, auto, 1fr, auto, 1fr, auto),
      ..intent.colors.map(col => ("color-" + col.name, title-case(col.name), col.use)).map(((key, title, use)) => stack(
        spacing: 5pt,
        swatch-small(c(key), 12mm, edge),
        v(4pt),
        color-heading(title, key, 8pt, 5.2pt),
        text(size: 7pt, fill: muted, use),
      )).intersperse([]),
    )
  ]
}

#let palette-pages() = {
  for p in palette-list {
    palette-page(swatches.at(p.name).light, exact.at(p.name).light, title-case(p.name), p.kanji, p.description, "Light")
    palette-page(swatches.at(p.name).dark, exact.at(p.name).dark, title-case(p.name), p.kanji, p.description, "Dark")
  }
}
