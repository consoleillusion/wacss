# The demo site
<!--raw-typst <demo> -->
The demo site shows every component in its variants and states, and draws
the token hierarchy so that it can be inspected and edited. It is not part
of the library; `bun run dev` serves it. It is built the way wacss expects
any site to be built: as a site file, built by the wacss binary.

## The site as data
<!--raw-typst <demo:data> -->
The whole site is one site file, `src/site/site.json`
([the site file](#site:file)). It is maintained by hand and kept in the
repository; no script writes it. The wacss binary builds it
([building a site](#site)): `bun run dev` serves it, and `bun run build`
writes it to `demo-dist/`.

The root path redirects to `/component`. Every page's items are one Page,
holding the page's NavBar and then a Main, laid out by the `center`,
`stack` and `box` layout helpers, which holds the page's content. Each
page's title is its own title followed by ` · wacss`.

```json
{ "lang": "en",
  "redirects": { "/": "/component" },
  "pages": {
    "/component": {
      "title": "Component · wacss",
      "description": "…",
      "items": [ { "component": "Page", "children": [
        { "component": "NavBar", "data": { "title": "wacss", "end": [ { "component": "ThemeSwitcher", "data": { … } } ] } },
        { "component": "Main", "data": { "class": "center stack box" }, "children": [
          { "component": "Prose", "data": { "heading": "Component", "level": "1" } },
          { "component": "FilterGrid", "data": { "filters": [ … ], "items": [ … ] } } ] } ] } ]
    },
    "/component/button": { … }
  }
}
```

The site adds no stylesheet, no classes and no styles of its own:
everything on a page is a wacss component or a wacss layout helper. A
component appears on the site once `src/site/site.json` names it; the data
given to it there is what its instance shows. Nothing ties the site file to
the schemas beyond the binary's check of each item's data
([checks](#site:checks)): when a schema changes, the pages that describe
that component are edited to match.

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
([ThemeSwitcher](#theme-switcher)). Every link loads its page; moving
between pages fades from one to the next where the browser supports view
transitions ([reset](#helpers:reset)).
