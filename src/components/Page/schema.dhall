let P = ../prelude.dhall

in  { title = "Page"
    , type = "object"
    , description = "The webpage: the body of the document, on the palette's base. Its text is made from its background, as every component's is, and every component on the page sits within it."
    , categories = [ "Display" ]
    , level = "block"
    , function = "display"
    , element = [ "body" ]
    , variants = [ "tertiary" ]
    , states = [ "static" ]
    , themeableProperties =
      [ "background-color", "color", "font-family", "font-size", "line-height" ]
    , values.background-color = "var(--webpage-background)"
    , values.font-family = "var(--font-family-body)"
    , values.font-size = "var(--font-size-body)"
    , values.line-height = "var(--line-height-body)"
    , structuralProperties.static.min-block-size = "100vh"
    , arguments = P.commonAttributes
    , details =
      [ "The page is the outermost component. Text outside any other component, such as headings and paragraphs, is the page's text, near-black or near-white whichever reads better on its background; a component without a text color of its own takes the text of the component it is in."
      ]
    , related = [ "Card", "NavBar" ]
    , usage =
      [ ''
        {
          "component": "Page",
          "children": [{"component": "Prose", "data": {"level": "1", "heading": "Welcome"}}]
        }''
      ]
    }
