# A component's page
<!--raw-typst <page-component-single> -->
`/component/<name>` presents one component exactly as its chapter in the
Components part of this book does, with the component itself, live, in
place of a description of how it looks. What its Main holds is written in
`src/site/site.json` to say what the chapter says, in the same order
([component chapters](#schema:chapters)); the chapter is laid out from the
schema, and the page is edited to match it. Every part of it is a wacss
component: Prose for the text, a Specimen for the live component, Tables
for the variants, states and arguments, a TokenGraph, and CodeBlocks for
the examples.

## Order
<!--raw-typst <page-component-single:order> -->
The page gives, in turn: the description and details; whether it is an
element or a class component, and what its rules select; its level and
function; what it runs in the browser, when its schema declares `browser`;
its categories; its variants and states; its token graph; its
arguments, with the notes that follow them and any further sections; its
themable properties, or that it has none; its examples of use, each a
CodeBlock of JSON, highlighted
and with a button that copies it; what is planned; and Links to the
related components.

## Variants and states
<!--raw-typst <page-component-single:variants> -->
Under the heading _Variants and states_, a Specimen shows a state Select,
then the component live in each of its variants, in vocabulary order, each
under a small label naming the variant. The tables of variants with their
channels and meanings, and of states with their effects, follow, as in the
chapter. The Specimen lists the component's states in schema order,
starting at `static`, and applies the chosen one to its instances only
([Specimen](#specimen)).

## The token graph
<!--raw-typst <page-component-single:graph> -->
Before the arguments, a TokenGraph shows every token the component
depends on, laid out by inheritance from top to bottom, read in the
browser from `/wacss/tokens.json`, which the binary writes beside the site
([what a build writes](#site:output)). Its Select opens another component's page. Selecting a
token opens an editor; an edit is applied to the `html` element at once,
so the live component above changes as you type ([TokenGraph](#token-graph)).
