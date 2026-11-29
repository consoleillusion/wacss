// The data behind the Palettes chapter, shared by its prose and its drawn pages.
// It is read from the same configuration and generated tokens as the rest of the book.
#import "data.typ": colors, generated, title-case

#let palette-list = colors.palettes
#let decor = colors.decor
#let intent = colors.intent
#let derived = generated.vocabulary.derived
#let names = palette-list.map(p => title-case(p.name))
#let num(x) = str(calc.round(x, digits: 4))

// Colors as the browser draws them, and as it computes them before rounding to 8 bits.
#let swatches = json("/design/palettes.json")
#let exact = json("/design/palettes-exact.json")

// WCAG contrast ratios, for the legibility table in the chapter.
#let luminance(hex) = {
  let (r, g, b, _) = rgb(hex).components().map(x => x / 100%)
  let lin(c) = if c <= 0.04045 { c / 12.92 } else { calc.pow((c + 0.055) / 1.055, 2.4) }
  0.2126 * lin(r) + 0.7152 * lin(g) + 0.0722 * lin(b)
}
#let contrast(a, b) = {
  let (x, y) = (luminance(a), luminance(b))
  (calc.max(x, y) + 0.05) / (calc.min(x, y) + 0.05)
}
#let lowest(name, mode) = calc.min(..palette-list.map(p => {
  let t = swatches.at(p.name).at(mode)
  contrast(t.at("color-" + name), t.at("text-" + name))
}))
#let ratio(x) = {
  let r = str(calc.round(x, digits: 1)) + ":1"
  if x < 4.5 { [#r, fails] } else { r }
}
