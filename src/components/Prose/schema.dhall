let P = ../prelude.dhall

in  { title = "Prose"
    , type = "object"
    , description = "A passage of text: an optional heading, then paragraphs, then an optional line of links. It is the component for running text on a page, such as an introduction or the body of a documentation page."
    , categories = [ "Display" ]
    , level = "composite"
    , function = "display"
    , variants = [ "tertiary" ]
    , states = [ "static" ]
    , themeableProperties = [ "color", "max-inline-size" ]
    , values.color = "inherit"
    , values.max-inline-size = "var(--measure)"
    , structuralProperties.static = { display = "flex", `flex-direction` = "column" }
    , parts.title =
      { selector = "h1"
      , themeableProperties = [ "font-size", "font-weight", "line-height" ]
      }
    , values.title-font-size = "var(--font-size-title)"
    , values.title-font-weight = "var(--font-weight-heading)"
    , values.title-line-height = "var(--line-height-heading)"
    , parts.heading =
      { selector = "h2"
      , themeableProperties = [ "font-size", "font-weight", "line-height" ]
      }
    , values.heading-font-size = "var(--font-size-heading)"
    , values.heading-font-weight = "var(--font-weight-heading)"
    , values.heading-line-height = "var(--line-height-heading)"
    , parts.paragraph =
      { selector = "p"
      , themeableProperties = [ "font-size", "line-height" ]
      }
    , values.paragraph-font-size = "var(--font-size-body)"
    , values.paragraph-line-height = "var(--line-height-body)"
    , arguments =
          P.commonAttributes
      //  { heading = P.described "The heading above the paragraphs."
          , level =
                P.choice [ "1", "2" ] "2"
            //  { description = "The heading's level: 1 for a page's title, 2 for a part of a page." }
          , paragraphs =
            { type = "array"
            , description = "The paragraphs, in order."
            , items = P.string
            }
          , links =
            { type = "array"
            , description = "Links shown after the paragraphs on one line, each { href, label }."
            , items =
              { type = "object"
              , properties =
                { href = P.described "Where the link goes."
                , label = P.described "The link's text."
                }
              }
            }
          , linksLabel =
              P.stringWith "See also" // { description = "The words before the links." }
          }
    , required = [] : List Text
    , details =
      [ "Its parts are arranged by the stack layout helper. Its links are Links, joined as a sentence joins words: a, b and c."
      ]
    , related = [ "Section", "Link", "Table" ]
    , usage =
      [ ''
        {
          "component": "Prose",
          "data": {
            "level": "1",
            "heading": "Button",
            "paragraphs": ["An action."],
            "links": [{"href": "/component/link", "label": "Link"}]
          }
        }''
      ]
    }
