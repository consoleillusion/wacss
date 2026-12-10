# The demo site
<!--raw-typst <demo> -->
The demo site shows every component in its variants and states, and draws
the token hierarchy so that it can be inspected and edited. It is not part
of the library; `bun run dev` serves it. It is built the way wacss expects
any site to be built: as data, drawn only by wacss.

## The site as data
<!--raw-typst <demo:data> -->
The whole site is one JSON document, `src/site/site.json`. It is
maintained by hand and kept in the repository; no script writes it. The
Astro build takes it as data and draws every page from it.

The document has a title, a description, a language and a set of pages,
keyed by path. Each page has a title, a description, a `header` and a
`main`, each an ordered list of wacss components given as data:
`{ component, data, children }`. Nothing else is in it.

```json
{ "title": "wacss", "lang": "en",
  "pages": {
    "/component": {
      "title": "Component",
      "header": [ { "component": "NavBar", "data": { "title": "wacss", "end": [ { "component": "ThemeSwitcher", "data": { … } } ] } } ],
      "main": [ { "component": "Prose", "data": { "heading": "Component", "level": "1" } },
                { "component": "FilterGrid", "data": { "filters": [ … ], "items": [ … ] } } ]
    },
    "/component/button": { … }
  }
}
```

A single Astro route draws every page. It sets the document's head, loads
wacss's stylesheet, and renders the page's header and main inside a Page,
the main laid out by the `center`, `stack` and `box` layout helpers. It
adds no stylesheet, no classes and no styles of its own: everything on the
page is a wacss component or a wacss layout helper. The root path
redirects to `/component`.

Every item is drawn by the shared renderer, `src/lib/Render.astro`, which
finds a component by its title, gives it its data and its children, and
makes it interactive in the browser when it responds to input. A component
appears on the site once `src/site/site.json` names it; the data given to
it there is what its instance shows. Nothing ties the document to the
schemas: when a schema changes, the pages that describe that component
are edited to match.

## Pages
<!--raw-typst <demo:pages> -->
Each kind of page has its own chapter: the
[component grid](#page-component) at `/component`, and a
[component's own page](#page-component-single) at
`/component/<name>`, such as `/component/button` or `/component/card`.
The navigation bar links to the grid, labelled "Component" after its path,
and marks the grid's link as current on a component's own page too.

## Every page
<!--raw-typst <demo:chrome> -->
Each page opens with a NavBar: the title, wacss, linking to `/component`,
the link to the grid, and, at the far end, a ThemeSwitcher, which chooses
the theme, the palette and the mode. The choices are remembered between
visits and restored before the page is drawn
([ThemeSwitcher](#theme-switcher)). The route uses Astro's `ClientRouter`,
and every interactive component binds itself again on each page load, so
the controls keep working as pages change.
