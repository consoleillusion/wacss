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

## The filter
<!--raw-typst <page-component:filter> -->
Above the grid, two SegmentedControls sit on the same line, centred as a
group, each holding one group of Chips in its own surface, separated by a
gap and sized to its contents rather than the page. The first filters
the component's `level`, from the vocabulary: All, primitive, composite
and block. The
second filters its `function`: All, display, input and action. Both are
read from `src/components/vocabulary.dhall`, in vocabulary order.

- At first, All is selected in both groups and every component is shown.
- Each group holds exactly one choice. Selecting a chip unselects the
  other chips in that group; selecting All shows every value of that kind
  again. The arrow keys, Home and End also move and choose within a group.
- The two controls combine with AND: a figure is shown only when its level
  and its function both match the chosen chips. There is no remembered
  selection and no OR filter.

Each control dispatches a bubbling `segmentedchange` event with
`{ name, value }`; the demo's script listens for both and sets `hidden` on
the figures that do not match ([SegmentedControl](#segmented-control)).

## The grid
<!--raw-typst <page-component:grid> -->
The components are laid out with the `.grid` layout helper, in
alphabetical order, each cell at least 20 rem wide. The grid page's
centred measure is 144 rem, twice the demo's usual 72 rem, and the gap
between cells is 16 rem rather than the helper's usual 1.5 rem. Both are
overrides in `src/demo/demo.scss`, so the shared helper keeps its default
for the rest of the library. Each cell is one
`figure`, labelled by the component's title for assistive technology and
holding a single instance of the component in its default variant,
`tertiary`, with the demo's sample data from `src/demo/samples.json`. There
are no cards, titles, descriptions or links: the figure is the component.
The instance is placed through the figure itself rather than as data, so
that a reactive component, such as an Accordion, is still made interactive
in the browser.

## Fitting instances to the figure
<!--raw-typst <page-component:fit> -->
An accordion fills the figure's width, with a little padding at each side.
A Card or a Form shown in a figure is drawn smaller, so that the whole of
it fits; the demo's own stylesheet, `src/demo/demo.scss`, sets how much
smaller. A figure hidden by a filter is given `display: none`, since the
layout helper would otherwise draw an empty cell.

Instances are found by title: the `Instance` part of the demo renders the
component whose folder matches the title, with the data given, so a new
component appears in the grid once its title is listed and its sample is
written.
