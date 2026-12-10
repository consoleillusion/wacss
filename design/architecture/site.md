# Building a site
<!--raw-typst <site> -->
wacss builds a website from one JSON file, the site file, with its binary,
`wacss`. The binary carries everything a site needs: the stylesheet and its
fonts, `tokens.json`, and every component compiled twice, once to be drawn
on the server and once to run in the browser. Nothing else is installed to
use it. It is written in Rust; it draws components by running their
compiled server code in QuickJS, a small JavaScript engine built into it.

## Commands
<!--raw-typst <site:commands> -->
| Command | Does |
| --- | --- |
| `wacss build <site.json> <folder>` | Check the site, then write it to the folder. If the check finds problems, every one is reported and nothing is written. The folder must be new, empty, or one the binary built before, which holds the file `.wacss`; such a folder is emptied first. Any other folder is refused. |
| `wacss serve <site.json> [port]` | Build the site into memory and serve it at `http://127.0.0.1:<port>/`, 4321 by default, building it again whenever the site file changes. A site that fails its check is served as a page listing its problems. |
| `wacss check <site.json>` | Check the site and report every problem, without building it. |

Each command reports on standard error and exits with status 0 on success
and 1 otherwise.

## The site file
<!--raw-typst <site:file> -->
A site file is one JSON object.

| Field | Required | Holds |
| --- | --- | --- |
| `lang` | yes | The language of every page, such as `"en"`, written on each page's `html` element. |
| `pages` | yes | At least one page, keyed by its path. |
| `redirects` | no | Paths that lead on to another address, each `"<path>": "<address>"`. A redirect's path is not also a page. |

A path starts with `/`, has no trailing `/` unless it is the root, and no
segment `.` or `..`. A page at the path `p` is written to `p/index.html`;
the root is `index.html`.

| Page field | Required | Holds |
| --- | --- | --- |
| `title` | yes | The document's whole title, as the browser shows it. |
| `description` | no | The document's description, for search engines and link previews. |
| `items` | yes | The document's body: an ordered list of items. |

An item is a component given as data, `{ component, data, children }`: the
component's title, its arguments, and the items it holds, if it holds any.
A page's body is usually one Page, the `body` element, holding everything
else; the binary does not require it.

```json
{ "lang": "en",
  "redirects": { "/": "/home" },
  "pages": {
    "/home": {
      "title": "Home · Soulful Beauty",
      "description": "Beauty treatments at your door.",
      "items": [
        { "component": "Page", "children": [
          { "component": "NavBar", "data": { "title": "Soulful Beauty", "href": "/home" } },
          { "component": "Main", "data": { "class": "center stack box" }, "children": [
            { "component": "Prose", "data": { "level": "1", "heading": "Welcome" } }
          ] }
        ] }
      ]
    }
  }
}
```

Nothing else is in a site file: no markup, no styles and no scripts.

## Checks
<!--raw-typst <site:checks> -->
Every rule the check applies is stated here or in a component's schema; it
fixes nothing and guesses nothing. It reports every problem it finds, each
with its place in the file, such as
`site.pages["/home"].items[0].children[1].data.label: Button: "label" is a required property`.

- The file is JSON, and the site, each page, and each item in a page's
  `items` or in an item's `children` have the fields above and no others.
  A component given as data inside an argument may have others, such as a
  FilterGrid item's `label` and `tags`.
- Each item's `component` names a component the binary carries.
- Each item's `data` is valid against its component's arguments, read as a
  JSON Schema: the schema's `arguments` are its properties and its
  `required` its required properties. An argument whose type is
  `function` cannot be written in JSON, and giving one is a problem.
- Each item's `children` are items, checked the same way.
- A component given as data inside an argument is checked as an item where
  the component's schema declares the argument to take one: an argument
  whose schema is an object with a `component` property, such as a Card's
  `figure`, or a list or object whose schema holds one. A component given
  as data where the schema declares none, such as in a Table's cell or a
  Grid's items, is checked as the page is drawn: a title that names no
  component stops the build, with the page's path.

## Drawing a page
<!--raw-typst <site:drawing> -->
Every component is drawn by Svelte's server renderer. The binary holds
them all, compiled for the server, in one ES module with no imports,
`dist/site/server.js`; it loads the module into QuickJS once and calls its
`renderPage` once for each page, with the page's items as JSON. Each call
returns the page's body, what its components put in the document's head,
the components on it that run in the browser, and anything its components
wrote to the console.

The items are drawn by `src/lib/Render.svelte`. It finds each item's
component by its title in the registry, `wacss:components`, a module the
bundle build writes from the components `dist/tokens.json` lists; gives it
its data; and gives it its children, drawn the same way. A component that
holds another given as data, such as a Card's figure, draws it with
`src/lib/Child.svelte`, which draws it with Render. A title that names no
component is an error.

QuickJS has no `Intl` and no `console`. The server bundle provides both
(`src/lib/intl.ts`, `src/lib/console.ts`). Its `Intl` has only
`Intl.Locale`, which LayerChart reads when it loads; every formatter throws,
because no component formats anything while it is drawn on the server and
one that did would draw different text from the browser. Its `console`
keeps each message, and the binary reports them as warnings for the page:
`wacss: warning: site.pages["/home"]: …`.

Each page is written as one document:

1. `<!doctype html>`, and `html` with the site's `lang`.
2. In the head: the character set, the viewport, the page's title and
   description, the stylesheet `/wacss/wacss.css`, the stylesheet of each
   component on the page that runs in the browser and has one, whatever the
   page's components put in the head (such as ThemeSwitcher's script that
   restores the remembered theme), a module script for each component on
   the page whose `browser` is `enhance`, and the loader, when the page has
   an island.
3. The body as Render drew it.

A redirect is written as a document that leads on to its address at once,
with `<meta http-equiv="refresh">` and a canonical link.

## In the browser
<!--raw-typst <site:browser> -->
A component runs in the browser only if its schema declares `browser`
([the schema's fields](#schema:fields)), with one of the values the
vocabulary defines:

| Value | In the browser |
| --- | --- |
| `hydrate` | Drawn on the server, then made live by Svelte with the same data. |
| `render` | Drawn only in the browser; the server leaves its place empty. |
| `enhance` | Drawn on the server; its script, `<Name>.client.ts`, binds behaviour to its markup. |

A component whose `browser` is `hydrate` or `render` is drawn as an island:
an element `wacss-island`, which takes no part in layout
([reset](#helpers:reset)), holding the component drawn on its own. Its
attributes say what to make live: the component's title, its value of
`browser`, the id prefix it was drawn with, so that the ids the browser
makes match the server's, and its props, as JSON. The props are its data,
in which every component given as data has been drawn and its html added
beside it; the items it holds are drawn to html as well. Both are placed
with `{@html}`. The browser makes the island live with those html strings
as they are, so the components the island holds stay as the server drew
them; any of them that runs in the browser is an island of its own and is
made live on its own. Because Svelte takes the nodes up to the first empty
comment at the top level of `{@html}` as its own, the comments at the top
level of these strings are removed; comments inside elements, including
an inner island's markers, are kept.

The loader, `/wacss/lib/islands.js`, finds every island on the page,
imports its component from `/wacss/components/<Name>/<Name>.js`, and
hydrates it with the same props and id prefix, or mounts it when its
`browser` is `render`. All of these modules share one Svelte runtime and
the chunks in `/wacss/chunks/`.

A component whose `browser` is `enhance` is drawn on the server like any
other, and its script runs once the page has loaded:
`/wacss/components/<Name>/<Name>.client.js` binds behaviour to every
instance of the component on the page. The components it holds stay as
they are, each live if it runs in the browser itself.

A component that shows a component that runs in the browser draws it with
Render, so that it becomes an island: FilterGrid's SegmentedControls and
ThemeSwitcher's ModeToggle are drawn this way.

wacss's components have no styles of their own, but the libraries some of
them use do: LayerChart, @xyflow/svelte, Leaflet and bits-ui. A component
that runs in the browser has these in `/wacss/components/<Name>/<Name>.css`,
which the page links when it holds that component. The charts import
`layerchart/core.css` first, which declares the order of LayerChart's
cascade layers before its styles.

A page that has no island and no component whose `browser` is `enhance`
loads no JavaScript.

## What a build writes
<!--raw-typst <site:output> -->
| File | Contents |
| --- | --- |
| `<path>/index.html` | Each page and each redirect. |
| `wacss/wacss.css` | The stylesheet ([assembly](#stylesheet:assembly)). |
| `wacss/fonts/` | The bundled fonts, beside the stylesheet that points to them. |
| `wacss/tokens.json` | `dist/tokens.json`, which the TokenGraph reads ([outputs](#build:outputs)). |
| `wacss/lib/islands.js`, `wacss/components/`, `wacss/chunks/` | The browser code the pages use: the loader, each component's module, script and stylesheet, and every module they import and every file they load from beside themselves, such as Globe's `relief.webp`. Nothing the pages do not use is written. |
| `.wacss` | The mark of a folder the binary built. |

The browser files a page uses are found from the modules it names: each
module's quoted relative paths name the files it imports or loads, and
each of those is followed in turn.

## How the binary is built
<!--raw-typst <site:binary> -->
`bun run build:site` writes `dist/`: it generates the stylesheet and tokens,
then `scripts/build-site.ts` compiles the components with Svelte and
bundles them with Bun:

- `dist/site/server.js`, every component compiled for the server, with
  Svelte's server build, in one ES module;
- `dist/site/client/`, the loader, a module for each component whose
  `browser` is `hydrate` or `render`, and the script of each whose
  `browser` is `enhance`, compiled for the browser in one bundle split into
  shared chunks, minified;
- each such component's stylesheet, built on its own, unsplit, because the
  split bundle gives styles shared by several components to only one;
- the files in such a component's folder other than its schema, its source
  and its script, which it loads from beside its module.

`cargo build --release --manifest-path cli/Cargo.toml` then compiles the
binary from `cli/`, embedding `dist/site/server.js`, `dist/site/client/`,
`dist/wacss.css`, `dist/fonts/` and `dist/tokens.json`. `bun run build:cli`
does both. The crate is in six files:

| File | Holds |
| --- | --- |
| `cli/src/main.rs` | The commands. |
| `cli/src/assets.rs` | The embedded files. |
| `cli/src/check.rs` | The checks. |
| `cli/src/render.rs` | QuickJS and the server bundle. |
| `cli/src/site.rs` | The documents, and the files a build writes. |
| `cli/src/serve.rs` | The server. |

A release builds the binary for Linux on x86-64, macOS on Apple silicon
and Windows on x86-64, and attaches each to the release of its tag.

## Code blocks
<!--raw-typst <site:code> -->
A CodeBlock is highlighted while it is drawn on the server, by Shiki with
its JavaScript regular-expression engine, which needs no WebAssembly. It
can show CSS, HTML, JavaScript, JSON, shell and TypeScript (`css`, `html`,
`js`, `json`, `sh` and `ts`). QuickJS allows at most 255 capture groups in
a regular expression, and the JavaScript and TypeScript grammars each have
one pattern with more, which finds a function assigned to a name. Shiki's
forgiving mode lets a pattern that cannot be compiled never match, so such
a name is colored as any other name; everything else is highlighted as
Shiki highlights it anywhere.
