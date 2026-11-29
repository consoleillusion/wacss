# The Design page
<!--raw-typst <page-design> -->
`/design` is a gallery: every component in each of its variants, with a
Link in each heading to that component's own page. Its data in
`src/site.ts` is a title, a description and one `Design` child. The
token graph no longer lives here: it sits on each component's page,
before the API details ([a component's page](#page-component-single)).

## The gallery
<!--raw-typst <page-design:graph> -->
Titles are in name order. Under each one, that component appears in every
variant, side by side on one line, each under a small label naming the
variant and without a card, laid out by the `.cluster` helper. Variants
are read from `dist/tokens.json`, in vocabulary order, so a new schema
appears here without a change to the demo. There is no selector on this
page: choose a component through its heading, or through the selector on
any component page's token graph, which takes you straight to that
component's page with a smooth transition
([navigation](#page-component-single:order)).

Editing tokens, copying a `:root` block and resetting edits all happen in
the graph on a component's page, where the token names and the component
they belong to can be read together. A channel's *value* can be changed
there live, like any other token. Changing which CSS property a condition
owns means editing `src/styles/channel.scss` and regenerating; that is a
source change, not a live edit ([choosing your own channels](#channels:choosing)).
