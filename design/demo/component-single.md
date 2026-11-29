# A component's page
<!--raw-typst <page-component-single> -->
`/component/<name>` presents one component exactly as its chapter in the
Components part of this book does, with the component itself, live, in
place of a description of how it looks. Its data in `src/site.ts` is the
component's title as the page title and one `ComponentPage` child, given
the title. The page reads the component's schema, through
`dist/tokens.json`, and the shared vocabulary of variants and states, so
it says what the chapter says, in the same order; neither can fall behind
the schema ([component chapters](#schema:chapters)). The variant and state
tables name the L4 channel tokens that the generator made for each
condition. No card frames the component or any part of the page.

## Order
<!--raw-typst <page-component-single:order> -->
The page gives, in turn: the description and details; whether it is an
element or a class component, and what its rules select; its level and
function; its categories; its variants and states; its token graph; its
arguments, with the notes that follow them and any further sections; its
themable properties; its examples of use, each a CodeBlock, highlighted
and with a button that copies it; what is planned; and Links to the
related components.

## The token graph
<!--raw-typst <page-component-single:graph> -->
Before the arguments, a Select names the component and a graph shows
every token it depends on, laid out by inheritance from top to bottom
([the Design page](#page-design) no longer holds a graph). Choosing
another component in the Select navigates to that component's page with
a smooth transition; the graph, the variant line and the tables then
belong to the new page. The page shell uses Astro's `ClientRouter`, and
its controls are bound again on every `astro:page-load`, so the palette,
mode and state selectors keep working across pages.

Selecting a token opens an editor and highlights what it affects in the
accent, what affects it in the pop, and indirect relations in the muted
text color. An edit is applied to the `html` element at once, so the live
component above changes as you type. The component's tokens, or every
token, can be copied with any edits as a `:root` block, and all edits can
be reset.

## Variants and states
<!--raw-typst <page-component-single:variants> -->
Under the heading _Variants and states_, one line shows a state
selector, a Select, then the component live in each of its variants, in
vocabulary order, each under a small label naming the variant. The
tables of variants with their channels and meanings, and of states with
their effects, follow, as in the chapter.

The selector lists the component's states in schema order and starts at
`static`. A component with no state other than `static` shows the
selector disabled. Choosing a state applies it to the live instances on
the line, and only to those. Choosing `static` undoes it.

| State | How the page applies it |
| --- | --- |
| disabled | Sets `aria-disabled="true"` |
| buffering | Sets `aria-busy="true"` |
| open | Sets `aria-expanded="true"` |
| hover, focus, active | A page cannot make an element hovered, focused or active, so the element's channel properties are set inline to `var(--<state>-<property>)`, pointing the shared slot at that state's channel token |

There is no `pressed` state to force: `aria-pressed` marks a toggle's
condition without changing a channel. There are no state tokens to point
at; a state rule sets a component's own L3 slot from its channel, and
setting the property inline does the same thing
([rules](#stylesheet:rules)).

Instances are sized to show the component whole: a Card at 18 rem, an
Accordion and a Form at up to 32 and 28 rem, a Globe at 14 rem, a
chart at up to 36 rem, and a NavBar across the full width.
