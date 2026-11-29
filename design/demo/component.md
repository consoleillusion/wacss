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
Above the grid, two rows of Chips filter it. The first is the component's
`level`, from the vocabulary: All, primitive, composite and block. The
second is its `function`: All, display, input and action. Both rows are
read from `src/components/vocabulary.dhall`, in vocabulary order. A
selected chip carries `aria-pressed`, exposed to assistive technology and
read by the filter script; the demo's own stylesheet also fills it with
the accent so the choice is visible.

- At first, All is selected in both rows and every component is shown.
- Each row holds exactly one choice. Selecting a chip unselects the other
  chips in that row; selecting All shows every value of that kind again.
- The two rows combine with AND: a card is shown only when its level and
  its function both match the chosen chips. There is no remembered
  selection and no OR filter.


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
