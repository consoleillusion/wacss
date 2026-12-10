// wacss specification: the book.
//
// This file is the only entrypoint and the only place with styling. The chapter
// files (*.md next to this one) hold content only.
//
//   typst compile --root . --font-path design/fonts --input mode=light design/index.typ -> light mode
//   typst compile --root . --font-path design/fonts --input mode=dark design/index.typ  -> dark mode
//
// The modes are the dictionaries in `modes`.

// ---------------------------------------------------------------------------
// Document data
// ---------------------------------------------------------------------------

#let title = "wacss"
#let subtitle = "Specification"
#let eyebrow = "Design System & Component Library"
#let version = json("/package.json").version
#let summary = [
  A data-driven component library with one global, token-driven stylesheet. \
  Pass data, get a complete, accessible UI.
]
#let status = "Draft"

// Chapters are Markdown, rendered into this book by cmarker. Their Typst expressions are
// evaluated with the shared data in scope, so values are still read from the generator.
#import "@preview/cmarker:0.1.10" as cmarker
#import "data.typ" as data
#import "palette-data.typ" as palette-data
#import "palette-pages.typ": palette-pages

// Each component's chapter is laid out by components/component.typ from its evaluated schema.
// Typst cannot list a folder, so the titles are read from what the generator found in
// src/components. They are grouped by function and then level, in vocabulary order.
#let components = data.component-titles
#let title-case = data.title-case
#let grouped-components = data.vocabulary.functions.map(f => (
  name: f.name,
  levels: data.vocabulary.levels.map(l => (
    name: l.name,
    titles: components.filter(t => {
      let c = data.generated.components.at(t)
      c.at("function") == f.name and c.at("level") == l.name
    }),
  )),
))

// The data and helpers available to raw Typst expressions inside the Markdown chapters.
#let markdown-scope = (
  listed: data.listed,
  title-case: data.title-case,
  quoted: data.quoted,
  token: data.token,
  resolved: data.resolved,
  measure: data.measure,
  vocabulary: data.vocabulary,
  colors: data.colors,
  tokens: data.tokens,
  generated: data.generated,
  scripts: data.scripts,
  component-titles: data.component-titles,
  num: palette-data.num,
  names: palette-data.names,
  palette-list: palette-data.palette-list,
  decor: palette-data.decor,
  intent: palette-data.intent,
  derived: palette-data.derived,
  swatches: palette-data.swatches,
  exact: palette-data.exact,
  luminance: palette-data.luminance,
  contrast: palette-data.contrast,
  lowest: palette-data.lowest,
  ratio: palette-data.ratio,
)

// Each part is a level-1 heading; each file's own headings nest beneath it. An entry
// "groups:components" lays out the component chapters under function and level headings.
#let parts = (
  ("Introduction", ("introduction/what", "introduction/philosophy", "introduction/usability", "introduction/demo", "demo/component", "demo/component-single", "introduction/glossary")),
  ("Architecture", ("architecture/overview", "architecture/tokens", "architecture/foundations", "architecture/channels", "architecture/variants", "architecture/states", "architecture/schema", "architecture/generation", "architecture/stylesheet", "architecture/helpers", "architecture/customising", "architecture/build", "architecture/site", "architecture/reference")),
  ("Aesthetics", ("aesthetics/intent", "aesthetics/palettes", "aesthetics/themes", "aesthetics/animation", "aesthetics/form")),
  ("Components", ("components/using", "groups:components")),
)

// ---------------------------------------------------------------------------
// Modes
// ---------------------------------------------------------------------------

// The book is typeset in its own palette, Sage: four colors per edition and a
// derived text color. Every other shade is mixed from them, as the token
// hierarchy does.
#let sage = (
  light: ("color-base": "#f7f8f7", "color-surface": "#ebecea", "color-accent": "#4a6a5c",
          "color-text": "#1c1d1c", "color-text-muted": "#5a5b5a"),
  dark: ("color-base": "#1b1c1c", "color-surface": "#252626", "color-accent": "#8fb4a1",
         "color-text": "#dcdfdf", "color-text-muted": "#989a9a"),
)
#let mix(a, b, amount) = color.mix((rgb(a), amount), (rgb(b), 100% - amount), space: oklab)
#let derive(t) = (
  page: rgb(t.at("color-base")),
  wash: rgb(t.at("color-surface")),
  ink: rgb(t.at("color-text")),
  muted: rgb(t.at("color-text-muted")),
  faint: mix(t.at("color-text"), t.at("color-base"), 45%),
  rule: mix(t.at("color-accent"), t.at("color-base"), 22%),
  kanji: mix(t.at("color-accent"), t.at("color-base"), 10%),
  accent: rgb(t.at("color-accent")),
)
#let modes = (light: derive(sage.light), dark: derive(sage.dark))

#let mode-name = sys.inputs.at("mode", default: "light")
#let c = modes.at(mode-name)

// ---------------------------------------------------------------------------
// Typography
// ---------------------------------------------------------------------------

#import "components/component.typ": component-chapter
#import "style.typ": sans, serif, mono, cjk, running-title, page-footer
#import "style.typ" as style
// The shared label, in the book's faint color unless another is given.
#let label-text(body, size: 6.8pt, fill: c.faint) = style.label-text(body, size: size, fill: fill)

// ---------------------------------------------------------------------------
// Base
// ---------------------------------------------------------------------------

#set document(title: title + " " + subtitle)
#set text(font: sans, size: 9.4pt, fill: c.ink, lang: "en", hyphenate: false)
#set par(leading: 0.78em, spacing: 1.05em, justify: false)
#set page(
  paper: "a4",
  margin: (x: 22mm, top: 26mm, bottom: 28mm),
  fill: c.page,
  footer: page-footer(c.ink, c.muted),
)

// Only parts (level 1) are numbered, in roman numerals. Every other heading is unnumbered.
#set heading(numbering: none)
#show heading.where(level: 1): set heading(numbering: "I")

// ---------------------------------------------------------------------------
// Headings
// ---------------------------------------------------------------------------

#let heading-number(it) = if it.numbering != none {
  counter(heading).display(it.numbering) + h(0.45em)
}

// Level 1: part divider page.
#show heading.where(level: 1): it => {
  pagebreak(weak: true)
  v(30%)
  // "Part I" is in the serif, whose capital I has a horizontal head and foot, as the
  // numerals in the contents are, and muted so the title leads.
  text(font: serif, size: 14pt, fill: c.muted)[Part #counter(heading).display("I")]
  v(4mm)
  block(text(font: serif, size: 36pt, weight: "regular", fill: c.ink, it.body))
  pagebreak(weak: true)
}

// Level 2: a file's title. Starts a new page.
#show heading.where(level: 2): it => {
  pagebreak(weak: true)
  block(above: 0pt, below: 8mm, width: 100%)[
    #text(font: serif, size: 23pt, weight: "regular", fill: c.ink)[#heading-number(it)#it.body]
    #v(4.5mm, weak: true)
    #line(length: 100%, stroke: 0.6pt + c.rule)
  ]
}

#show heading.where(level: 3): it => block(above: 9mm, below: 4mm, sticky: true)[
  #text(font: serif, size: 14.5pt, weight: "regular", fill: c.ink)[#heading-number(it)#it.body]
]

#show heading.where(level: 4): it => block(above: 7mm, below: 3mm, sticky: true)[
  #text(font: serif, size: 11.5pt, weight: "regular", fill: c.ink)[#heading-number(it)#it.body]
]

#show heading.where(level: 5): it => block(above: 6mm, below: 2.5mm, sticky: true)[
  #text(font: serif, size: 10pt, weight: "regular", fill: c.ink)[#heading-number(it)#it.body]
]

// ---------------------------------------------------------------------------
// Inline text
// ---------------------------------------------------------------------------

#show strong: set text(weight: 600)

// Links written in the text are accent-colored and underlined; the internal
// links the contents page builds from locations are left plain.
#show link: it => if type(it.dest) in (location, dictionary) {
  it
} else {
  set text(fill: c.accent)
  underline(stroke: 0.5pt + c.accent.transparentize(55%), offset: 2.2pt, it)
}

#show raw.where(block: false): it => highlight(
  fill: c.wash,
  top-edge: "ascender",
  bottom-edge: "descender",
  extent: 1.6pt,
  radius: 2pt,
  text(font: mono, size: 0.86em, fill: c.ink, it),
)

// ---------------------------------------------------------------------------
// Code blocks: restrained, no syntax colors.
// ---------------------------------------------------------------------------

// Dhall has no built-in syntax in Typst; this definition highlights it.
#set raw(syntaxes: "dhall.sublime-syntax")

#show raw.where(block: true): it => block(
  width: 100%,
  fill: c.wash,
  inset: (x: 11pt, y: 10pt),
  radius: 3pt,
  above: 1.1em,
  below: 1.5em,
  {
    set text(font: mono, size: 7.7pt, fill: c.ink)
    set par(leading: 0.62em, spacing: 0.62em)
    it
  },
)

// ---------------------------------------------------------------------------
// Tables
// ---------------------------------------------------------------------------

#set table(
  stroke: (x, y) => (bottom: if y == 0 { 0.8pt + c.ink } else { 0.5pt + c.rule }),
  inset: (x: 5pt, y: 6.5pt),
  align: left + top,
)
#show table: set text(size: 8.2pt)
#show table: set block(above: 1.1em, below: 1.2em)
#show table.cell.where(x: 0): set text(weight: 500)
#show table.cell.where(y: 0): set text(size: 6.6pt, weight: 600, tracking: 0.12em, fill: c.faint)

// ---------------------------------------------------------------------------
// Lists
// ---------------------------------------------------------------------------

#set list(marker: text(fill: c.faint)[•], indent: 3pt, body-indent: 7pt, spacing: 0.65em)
#set enum(numbering: n => text(fill: c.faint)[#n.], indent: 3pt, body-indent: 7pt, spacing: 0.65em)

#show quote.where(block: true): it => block(
  inset: (left: 10pt, y: 2pt),
  stroke: (left: 1.2pt + c.accent),
  text(fill: c.muted, it.body),
)

// ---------------------------------------------------------------------------
// Cover
// ---------------------------------------------------------------------------

// The title page carries only the kanji and the title.
#page(margin: (x: 22mm, top: 34mm, bottom: 28mm), footer: none)[
  #align(right)[
    #text(font: cjk, size: 260pt, weight: "extralight", fill: c.kanji)[和]
  ]
  #v(1fr)
  #block({
    set text(top-edge: "x-height", bottom-edge: "baseline")
    text(font: serif, size: 46pt, tracking: 0.03em, fill: c.accent, title)
  })
]

// The inside cover carries the eyebrow, subtitle, summary, status, version and date.
#page(margin: (x: 22mm, top: 34mm, bottom: 28mm), footer: none)[
  #block({
    set text(top-edge: "cap-height", bottom-edge: "baseline")
    stack(
      spacing: 0pt,
      label-text(eyebrow, size: 7.2pt),
      v(6mm),
      text(font: serif, size: 19pt, fill: c.muted, subtitle),
    )
  })
  #v(12mm)
  #block(width: 78%, text(size: 11pt, fill: c.muted, summary))
  #v(1fr)
  #line(length: 100%, stroke: 0.5pt + c.rule)
  #v(3mm)
  #label-text(status + " · Version " + version + " · " + datetime.today().display("[month repr:long] [year]"), size: 7pt)
]

// ---------------------------------------------------------------------------
// Contents
// ---------------------------------------------------------------------------

// Contents entries link to an explicit page position rather than a named
// destination, so every PDF viewer follows them.
#let target(h) = {
  let loc = h.location()
  (page: loc.page(), x: 0pt, y: loc.position().y)
}

// The contents list parts and chapters, each chapter with its sections run on
// beneath it as one muted line, so the whole book fits on few pages and reads
// at a glance. A part's heading stays on the page of its first chapter, and a
// chapter never splits from its sections.
#let contents = context {
  let parts = ()
  for entry in query(heading.where(outlined: true)).filter(e => e.level <= 3) {
    if entry.level == 1 {
      parts.push((heading: entry, chapters: ()))
    } else if entry.level == 2 and parts.len() > 0 {
      parts.at(-1).chapters.push((heading: entry, sections: ()))
    } else if entry.level == 3 and parts.len() > 0 and parts.at(-1).chapters.len() > 0 {
      parts.at(-1).chapters.at(-1).sections.push(entry)
    }
  }
  let page-of(e) = counter(page).at(e.location()).first()
  for part in parts {
    let ph = part.heading
    // The part's numeral is set large in the serif, whose capital I has a
    // horizontal head and foot, and partly transparent, so it marks the part
    // without competing with its title.
    // The numeral's top is level with the top of the part's title; the title
    // and its page number share a baseline.
    block(sticky: true, above: 10mm, below: 4.5mm, link(target(ph), grid(
      columns: (18mm, 1fr),
      align: left + top,
      text(font: serif, size: 26pt, fill: c.accent.transparentize(60%), top-edge: "cap-height", bottom-edge: "baseline", numbering("I", ..counter(heading).at(ph.location()))),
      grid(
        columns: (1fr, auto),
        align: (left + bottom, right + bottom),
        text(font: serif, size: 14pt, fill: c.ink, top-edge: "cap-height", bottom-edge: "baseline", ph.body),
        text(size: 8pt, fill: c.faint, bottom-edge: "baseline", str(page-of(ph))),
      ),
    )))
    for chapter in part.chapters {
      let ch = chapter.heading
      block(breakable: false, above: 0pt, below: 5mm, inset: (left: 18mm), {
        link(target(ch), grid(
          columns: (1fr, auto),
          column-gutter: 4mm,
          text(size: 9.6pt, fill: c.ink, ch.body),
          text(size: 8pt, fill: c.faint, str(page-of(ch))),
        ))
        if chapter.sections.len() > 0 {
          block(above: 1.6mm, below: 0pt, width: 88%, par(leading: 0.55em, justify: false, text(
            size: 7.6pt,
            fill: c.muted,
            chapter.sections.map(s => link(target(s), s.body)).join(text(fill: c.faint)[#h(0.45em)·#h(0.45em)]),
          )))
        }
      })
    }
  }
}

#page(footer: page-footer(c.ink, c.muted, place: "contents"))[
  #block(below: 6mm, width: 100%)[
    #text(font: serif, size: 23pt)[Contents]
    #v(4.5mm, weak: true)
    #line(length: 100%, stroke: 0.6pt + c.rule)
  ]
  #contents
]

// ---------------------------------------------------------------------------
// Body
// ---------------------------------------------------------------------------

#for (part-title, files) in parts {
  heading(level: 1)[#part-title]
  for f in files {
    if f == "groups:components" {
      for group in grouped-components {
        heading(level: 2)[#title-case(group.name)]
        for level in group.levels {
          heading(level: 3)[#title-case(level.name)]
          if level.titles.len() == 0 {
            par[No #group.name components at this level.]
          } else {
            for title in level.titles {
              pagebreak(weak: true)
              [
                #set heading(offset: 3)
                #component-chapter(title)
              ]
            }
          }
        }
      }
    } else {
      cmarker.render(
        read(f + ".md"),
        scope: markdown-scope,
        h1-level: 2,
        heading-labels: none,
        set-document-title: false,
      )
      if f == "aesthetics/palettes" { palette-pages() }
    }
  }
}
