# The component schema
<!--raw-typst <schema> -->
## A component's folder
<!--raw-typst <schema:folder> -->
Every component has a folder, `src/components/<Name>/`, whose name is the
component's title in PascalCase. It contains:

| File | Purpose |
| --- | --- |
| `schema.dhall` | Required. The component's contract: how it may be styled and what data it takes. |
| `<Name>.svelte` | The component, when it wraps a bits-ui component or needs reactivity. At most one per folder. |
| `<Name>.astro` | The component, when it is structure only. |


## Fields
<!--raw-typst <schema:fields> -->
A schema is a Dhall record. It imports `../prelude.dhall`, which provides
helpers for writing the `arguments` field.

| Field | Required | Meaning |
| --- | --- | --- |
| `title` | yes | The folder name. Its kebab-case form, the component's *name*, prefixes every token and is the class of a class component. |
| `type` | yes | Always `"object"`; the schema doubles as a JSON Schema. |
| `description` | yes | One sentence, shown on the demo site and in documentation. |
| `categories` | yes | What the component is for, from the categories defined in `src/components/vocabulary.dhall` ([categories](#using:categories)). A component may be in more than one. |
| `level` | yes | How much the component contains: `primitive`, `composite` or `block`, from the vocabulary ([level](#using:level)). One value per component; the demo's level chips filter by it. |
| `function` | yes | What the component is for at its simplest: `display`, `input` or `action`, from the vocabulary ([function](#using:function)). One value per component; the demo's function chips filter by it. |
| `element` | no | A list of element selectors. If present, the component is an element component selected by them; if absent, it is a class component selected by `.<name>`. A component that renders a native element that expresses it selects that element; a class is used only when none does ([selection](#philosophy:selector)). |
| `variants` | yes | An array of variant names ([variants](#variants)), including `tertiary`, in vocabulary order. A variant styles the component through its channel; the schema chooses which variants are available. |
| `states` | yes | An array of state names ([states](#states)), including `static`. |
| `themeableProperties` | yes | The CSS properties whose values come from tokens, and to which channels may apply. |
| `structuralProperties` | no | Literal declarations, keyed by state. `static` holds what always applies; another state holds what applies only in that state. |
| `pseudoElements` | no | A record keyed by pseudo-element (`` `::after` ``), each with its own `themeableProperties` and `structuralProperties`, and optionally `on`: a selector the element must match for the pseudo-element to be drawn. |
| `parts` | no | A record keyed by part name (`cell`), each a set of descendant elements the component styles: `selector`, the elements within the component (`` "th, td" ``); its own `themeableProperties` and `structuralProperties` ([targets](#generation:targets)). |
| `values` | no | The component's own value of a themable property, keyed as the token is (`font-size`, `after-rotate`, `cell-padding-block`), written in L1 and L2 tokens: which semantic token the slot refers to, such as `var(--font-size-heading)` for a Stat's number. Every themable property needs one, unless the default variant's channel or a derived color gives its value; shared sets of values live in `prelude.dhall`. |
| `arguments` | yes | A JSON Schema for each argument the component accepts. |
| `required` | no | The arguments that must be given. |
| `details` | no | Paragraphs of plain text that follow the description in the component's chapter: how it is built and how it behaves. |
| `argumentNotes` | no | Paragraphs of plain text that follow the arguments. |
| `stateEffects` | yes, for each state but `static` | A record mapping each state to one sentence: what changes in it. |
| `stateNotes` | no | Paragraphs of plain text that follow the states. |
| `sections` | no | Further sections of the chapter, each `{ heading, text, columns, rows, notes }`: paragraphs, then a table when `columns` is not empty, then paragraphs. |
| `usage` | yes | Examples of use, each a block of Astro code. |
| `planned` | no | Sentences on what is planned and not yet done. |
| `related` | no | The titles of other components the chapter refers to. |

Every argument has a `description`: one sentence saying what it does.
The prelude's shared arguments, `commonAttributes`, `fieldAttributes` and
`fieldArguments`, carry their own, as do its `child`, the arguments shared
by controls that take another component as data.

Everything a schema says is data or plain text. It holds no markup for
any one renderer: the book, the demo site and any other reader each
arrange it in their own way.

## Component chapters
<!--raw-typst <schema:chapters> -->
The schema is the only description of a component. Each chapter of the
Components part is not written by hand: the generator evaluates every
`schema.dhall`, with the prelude it imports, and records it in
`dist/tokens.json`; as the book compiles, `design/components/component.typ`
lays that result out. The chapter's description and details, its arguments
with their types, defaults and descriptions, its variants and their
channels, its states and their effects, its themable properties and its
examples all come from the schema and the shared token data, so the book
and the component's API cannot diverge. To change a chapter, change the
schema.

Typst reads the evaluated data rather than Dhall itself. The book takes
the components from `dist/tokens.json`, where the generator lists every
folder in `src/components` that has a schema; their chapters are in name
order. The demo site lists them the same way. The book stops with a
message when a state has no entry in `stateEffects`, when `usage` is empty,
or when a schema's title differs from the name it is listed under.

## The shared vocabulary
<!--raw-typst <schema:vocabulary> -->
`src/components/vocabulary.dhall` holds what every schema draws on: the
variants, in order, with `tertiary` first as the default and a sentence on
what each is for; the states, in rule order, with their selectors, pointer
flags and meanings; `interactive`, the elements a person can act on;
`colorProperties`, the CSS properties treated as colors; the `derived`
templates by which a component makes its text, underline and border from
its background; the levels, from primitive to block; the functions,
display, input and action; and the categories, each with what makes a
component one. There are no color roles and no per-component role maps: the
visual value of a variant comes from its channel token in
`src/styles/channel.scss`. The generator, this book and the demo site all
read the vocabulary, so none keeps a list of its own. The build stops with
a message when a schema names a variant, a state, a level, a function or a
category that is not in it.

## An example
<!--raw-typst <schema:example> -->
```dhall
let P = ../prelude.dhall

in  { title = "Button"
    , type = "object"
    , description = "An action. Wraps the bits-ui Button; renders a button, or an anchor when href is set. …"
    , categories = [ "Action" ]
    , level = "primitive"
    , function = "action"
    , element = [ "button:not(.chip, [class^=\"lc-\"])", "a[data-button-root]" ]
    , variants = [ "tertiary", "secondary", "primary", "danger" ]
    , states = [ "static", "hover", "focus", "active", "open", "disabled", "buffering" ]
    , themeableProperties =
      [ "background-color", "color", "border-color", "border-width", "border-radius", … ]
    , values.border-radius = "var(--border-radius-corner)"
    , …
    , structuralProperties =
      { static = { display = "inline-flex", cursor = "pointer", `border-style` = "solid", … }
      , disabled.cursor = "not-allowed"
      }
    , arguments =
          P.commonAttributes
      //  { variant =
                  P.choice [ "tertiary", "secondary", "primary", "danger" ] "tertiary"
              //  { description = "Its emphasis." }
          , label = P.described "The text of the button. Children, if given, replace it."
          , href = P.described "Renders an anchor that goes here, instead of a button."
          , …
          }
    , …
    }
```

## Children
<!--raw-typst <schema:children> -->
A component that shows another component receives it as data:

```js
{ component: "Button", data: { label: "Open", href: "/docs" } }
```

`component` is the other component's title and `data` the arguments it
receives. The containing component loads it by title and renders it,
without importing it. Card's `figure` and `footer` and an accordion
item's `content` are children of this kind.

Everything else inside a component is plain HTML: headings, paragraphs,
the bits-ui elements it wraps. These are styled by the element
components that select them, for example Button's rules for an
accordion's trigger, and by inheritance from their container: color,
font and `em` lengths. They are arranged with layout helpers
([layout helpers](#helpers:layout)). A component has no rules for
its descendants, and nothing inside a component is a component of its
own unless it is given as data.

## Checks
<!--raw-typst <schema:checks> -->
The build stops with a message only where the generated CSS would
otherwise be broken:

1. The title differs from the folder name. Components are found by
   title, so the component could not be loaded.
1. `variants` lacks the default variant, `tertiary`. The base slot would
   have no default-variant channel and no classless rule.
1. A variant or a state is not in the vocabulary. There would be no place
   for it in rule order, or no selector for it.
1. A themable property has no schema value, no derived
   template and no channel on the default variant. Its L3 token would refer
   to a value that does not exist.
1. A level, a function or a category is not in the shared vocabulary. It
   would have no place in the demo's filters or the book's tables.
