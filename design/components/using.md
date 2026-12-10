# Using components
<!--raw-typst <using> -->
A component is used by passing it data. Every argument it accepts is
listed in its schema. The chapters that follow are laid out from the
schemas as this book compiles, so they always match the components' API
([component chapters](#schema:chapters)). They are grouped by function —
display, input and action — and, within each, by level: primitive,
composite and block.

## Categories
<!--raw-typst <using:categories> -->
Every component belongs to one or more categories, which say what it is
for. The categories are defined in `src/components/vocabulary.dhall`, and
each schema names its own; the demo filters its components by them.

<!--raw-typst
#let members(name) = generated.components.pairs().filter(((t, c)) => name in c.at("categories", default: ())).map(((t, c)) => t).sorted()
-->
<!--raw-typst
#table(
  columns: (auto, 1fr, 1fr),
  [Category], [What makes a component one], [Components],
  ..vocabulary.categories.map(c => (strong(c.name), c.description, members(c.name).join(", "))).flatten(),
)
-->

## Level
<!--raw-typst <using:level> -->
Every component also has one level: primitive, composite or block. The
levels are defined in `src/components/vocabulary.dhall` and declared in
each schema; the demo's level chips filter by them.

<!--raw-typst
#table(
  columns: (auto, 1fr, 1fr),
  [Level], [What it means], [Components],
  ..vocabulary.levels.map(l => (strong(l.name), l.description, generated.components.pairs().filter(((t, c)) => c.level == l.name).map(((t, c)) => t).sorted().join(", "))).flatten(),
)
-->

## Function
<!--raw-typst <using:function> -->
Every component has one function: display, input or action. The functions
are defined in `src/components/vocabulary.dhall` and declared in each
schema; a card displays even when it contains actions, and a form acts even
though it contains inputs. The demo's function chips filter by them.

<!--raw-typst
#table(
  columns: (auto, 1fr, 1fr),
  [Function], [What it means], [Components],
  ..vocabulary.functions.map(f => (strong(f.name), f.description, generated.components.pairs().filter(((t, c)) => c.function == f.name).map(((t, c)) => t).sorted().join(", "))).flatten(),
)
-->

## Marketing sections
<!--raw-typst <using:marketing> -->
wacss is meant to cover generic marketing and small-business websites with
a few reusable components rather than one component per classic block. A
page is made of blocks; a block holds composites given as data.

- **Hero** is a block of its own: the opening of a page, with the page's
  one `h1`, a display-sized heading and an optional background photograph.
  It is not a Section.
- **Section** is the block for every other band of a marketing page.
  A features grid, a testimonials row, a pricing table, a stats band or a
  call to action is a Section holding different composites.
- **MediaBlock** is the composite for a figure with its explanation: a
  service, a selling point, a step, a team member or an about-us passage.
  There is no separate feature component: a feature is a
  MediaBlock whose figure is an Icon, placed on top.

Marketing components take their function from what they do, like every
other component, and have no function or category of their own. A
marketing component is a display unless it takes input or carries out an
action: a MediaBlock, a Testimonial or a pricing plan displays, even when
it holds a Button, and a newsletter signup is a Form, an action.

## Passing data
<!--raw-typst <using:data> -->
A component is given its arguments as data, as an item of a site file
([the site file](#site:file)): its title, its arguments as `data`, and the
items it holds as `children`.

```json
[ { "component": "Button", "data": { "variant": "primary", "label": "Save" } },
  { "component": "Accordion", "data": { "items": [ { "value": "a", "title": "Shipping", "content": "Two to four days." } ] } },
  { "component": "Card", "data": { "header": "Button", "text": "An action.",
      "figure": { "component": "Button", "data": { "label": "Try me" } } } } ]
```

The wacss binary builds a website from such a file
([building a site](#site)). A component that runs in the browser, such as
the Accordion, is made live there without anything further in the data.
The components are Svelte, but those that show other components find them
through `wacss:components` and `wacss:render`, modules that wacss's own
build provides; using the components in another Svelte project is planned
([build](#build:planned)).

Every component also accepts `id` and `class`. A `class` is added to the
component's root and is meant for layout helpers; a non-default variant's
class is added by the component itself. A user-supplied `class` does not
restyle the component.

A component that shows another component takes it as data,
`{ component, data }`: the other component's title and the arguments it
receives ([children](#schema:children)). Card's `figure` and
`footer` and an accordion item's `content` work this way.

## Variants and states
<!--raw-typst <using:variants> -->
The `variant` argument selects one of the variants the component
declares; the default variant, `tertiary`, adds no class and uses the
surface fill. The other variants are `secondary` (the accent), `primary` (the pop)
and the intent variants. A variant sets the component's slots
from its channel; it does not select a separate set of tokens. States are
never passed as styling. They follow from the element's real condition:
the pointer, keyboard focus, `disabled` or `buffering` (`aria-busy`), an
open item, or the current page, as mapped by
[the state vocabulary](#states:vocabulary). There is no `pressed` styling
state.

## Reading a component's tokens
<!--raw-typst <using:tokens> -->
Each reference below lists the component's themable properties. For each
property `p` there is one token `--<name>-p`, holding the slot's base value.
Variant and state rules set that slot from a shared L4 channel token,
`--<variant>-<property>` or `--<state>-<property>`; there is no token named
for a variant × state pair. These names are listed so the hierarchy can be
read; they are customised through the L1, L2 and L4 tokens they are made
from ([customising](#customising)). Each component's
page on the demo site shows them in its token graph
([the token graph](#page-component-single:graph)).

## More to come
<!--raw-typst <using:more> -->
<!--raw-typst #listed(component-titles) --> are the first components. Each further
component follows the same schema and generation; its chapter appears here as soon
as its folder, with its schema, exists in `src/components`.
