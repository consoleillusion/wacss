# The component grid
<!--raw-typst <page-component> -->
`/component` shows every component at a glance. Its Main holds a Prose,
the page's title and one line of description, and a FilterGrid.

## The filter
<!--raw-typst <page-component:filter> -->
The FilterGrid has two filters, centred above the grid: the component's
`level`, with the values primitive, composite and block, and its
`function`, with display, input and action, both written in
`src/site/site.json` in the vocabulary's order. Each is a SegmentedControl holding All and one
choice for each value.

- At first, All is chosen in both and every component is shown.
- Each holds exactly one choice. Choosing All shows every value of that
  kind again. The arrow keys, Home and End also move and choose.
- The two combine with AND: a component is shown only when its level and
  its function both match ([FilterGrid](#filter-grid)).

## The grid
<!--raw-typst <page-component:grid> -->
The components are laid out by the FilterGrid in alphabetical order, each
in its own frame on the surface, with its name beneath it as the frame's
caption. Each frame holds one instance of the component in its default
variant, `tertiary`, with the data its item in `src/site/site.json` gives it.
The instance is drawn at its own size: nothing is scaled or cropped to fit.
A component that holds controls, such as a Toolbar or a Fieldset, is shown
holding the children its sample gives it. A Page is the document's body
and a Main its one main landmark, and neither can be shown inside another
page, so each one's frame holds a line of Prose saying so.
