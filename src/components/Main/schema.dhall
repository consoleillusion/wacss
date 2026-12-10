let P = ../prelude.dhall

in  { title = "Main"
    , type = "object"
    , description = "The main content of a page: its one main landmark, which holds what the page is for."
    , categories = [ "Display" ]
    , level = "block"
    , function = "display"
    , element = [ "main" ]
    , variants = [ "tertiary" ]
    , states = [ "static" ]
    , themeableProperties = [] : List Text
    , arguments = P.commonAttributes
    , details =
      [ "A page has one Main, inside its Page, beside the NavBar above it and the Footer below. It has no tokens of its own: it is laid out by the layout helpers given as its class, such as center, stack and box, and holds the page's content as its children."
      ]
    , related = [ "Page", "NavBar", "Footer" ]
    , usage =
      [ ''
        {
          "component": "Main",
          "data": {"class": "center stack box"},
          "children": [{"component": "Prose", "data": {"level": "1", "heading": "Welcome"}}]
        }''
      ]
    }
