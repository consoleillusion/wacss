# The component grid
<!--raw-typst <page-component> -->
`/component` shows every component at a glance. Its data in `src/site.ts`
is a title, a description, and one `ComponentGrid` child listing the
components' titles.

## The bar on every page
<!--raw-typst <page-component:bar> -->
Every demo page opens with a NavBar: the title, wacss, linking to
`/component`; a Link for each page in `site.nav`, the current one marked;
and, at the far end, a Select choosing the palette and a tertiary Button
switching the mode, both given as data. The bar is built only from wacss
components and layout helpers.

## The grid
<!--raw-typst <page-component:grid> -->
Above the grid, a row of Chips filters it by category, from each
component's `categories`: an All chip, then one chip for each category,
in alphabetical order. A selected chip carries `aria-pressed`; it is a
toggle button whose pressed condition is exposed to assistive technology
and read by the filter script. There is no `pressed` styling state, so
selection is not shown by a channel.

- At first, All is selected and every component is shown.
- Selecting a category unselects All; the grid then shows the components
  in any selected category.
- Selecting All shows every component again, unselects the categories and
  remembers which were selected. Unselecting All brings them back. With
  nothing remembered, All stays selected.
- Unselecting the last selected category selects All.


The components are laid out with the `.grid` layout helper, in
alphabetical order, each cell at least 22 rem wide. Each component is a
card. The card's figure shows one instance of the component in its
default variant, `tertiary`, with the demo's sample data from
`src/demo/samples.ts`. The instance is placed through the card's `figure`
slot rather than as data, so that a reactive component, such as an
Accordion, is still made interactive in the browser. The card's header is
the component's title and its text the component's description. Its
footer is a Button, given as data, labelled "View" and the title, which
links to the component's own page ([a
component's page](#page-component-single)).

## Fitting instances to the figure
<!--raw-typst <page-component:fit> -->
An accordion fills the figure's width, with a little padding at each side.
A Card or a Form shown in a card's figure is drawn smaller, so that the
whole of it fits; the demo's own stylesheet, `src/demo/demo.scss`, sets
how much smaller.

Instances are found by title: the `Instance` part of the demo renders the
component whose folder matches the title, with the data given, so a new
component appears in the grid once its title is listed and its sample is
written.
