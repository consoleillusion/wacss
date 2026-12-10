let P = ../prelude.dhall

in  { title = "Section"
    , type = "object"
    , description = "A band across the page that holds one stretch of content: a heading, a line of text and actions, or anything given as its children. It is the full-width surface behind a call to action."
    , categories = [ "Display" ]
    , level = "block"
    , function = "display"
    , variants = [ "tertiary", "primary" ]
    , states = [ "static" ]
    , themeableProperties =
      [ "background-color"
      , "background-image"
      , "color"
      , "border-color"
      , "border-width"
      , "border-radius"
      , "padding-block"
      , "padding-inline"
      , "max-inline-size"
      , "gap"
      , "box-shadow"
      ]
    , values.link-background-color = "transparent"
    , values.border-width = "var(--border-width-container)"
    , values.heading-font-size = "var(--font-size-title)"
    , values.heading-font-weight = "var(--font-weight-heading)"
    , values.heading-line-height = "var(--line-height-heading)"
    , values.max-inline-size = "var(--max-inline-size-band)"
    , values.padding-block = "var(--padding-band-block)"
    , values.padding-inline = "0"
    , values.gap = "var(--gap-intro)"
    , values.description-color = "color-mix(in oklch, currentColor var(--ink-soft), transparent)"
    , values.description-font-size = "var(--font-size-lede)"
    , values.border-radius = "var(--border-radius-corner)"
    , values.box-shadow = "var(--box-shadow-rest)"
    , values.description-line-height = "var(--line-height-body)"
    , values.link-box-shadow = "var(--box-shadow-rest)"
    , values.link-outline = "var(--outline-rest)"
    , values.link-text-decoration-thickness = "var(--underline-thickness)"
    , values.link-transition-duration = "var(--duration-interaction)"
    , values.link-transition-timing-function = "var(--easing)"
    , structuralProperties.static =
      { display = "block"
      , `border-style` = "solid"
      , `background-position` = "center"
      , `background-size` = "cover"
      }
    , parts.eyebrow =
      { selector = "[data-section-eyebrow]"
      , themeableProperties = [ "color", "font-size", "font-weight", "letter-spacing", "text-transform" ]
      }
    , values.eyebrow-color = "var(--color-accent)"
    , values.eyebrow-font-size = "var(--font-size-eyebrow)"
    , values.eyebrow-font-weight = "var(--font-weight-eyebrow)"
    , values.eyebrow-letter-spacing = "var(--letter-spacing-eyebrow)"
    , values.eyebrow-text-transform = "var(--text-transform-eyebrow)"
    , parts.heading =
      { selector = "h2"
      , themeableProperties = [ "font-size", "font-weight", "line-height" ]
      }
    , parts.description =
      { selector = "p"
      , themeableProperties = [ "color", "font-size", "line-height" ]
      }
    , parts.link =
      { selector = "a:not([data-button-root])"
      , themeableProperties =
        [ "color"
        , "text-decoration-color"
        , "text-decoration-thickness"
        , "outline"
        , "box-shadow"
        , "transition-duration"
        , "transition-timing-function"
        ]
      , structuralProperties.static =
        { `text-underline-offset` = "0.2em"
        , `outline-style` = "solid"
        , `transition-property` = "color, text-decoration-color, outline, box-shadow"
        }
      }
    , arguments =
          P.commonAttributes
      //  { `as` =
                  P.choice [ "section", "div", "article" ] "section"
              //  { description = "The band's root element." }
          , variant =
                  P.choice [ "tertiary", "primary" ] "tertiary"
              //  { description = "Its emphasis." }
          , eyebrow = P.described "A short label above the title."
          , title = P.described "The band's heading."
          , text = P.described "A line beneath the heading."
          , actions =
            { type = "array"
            , description = "Buttons or links after the text, each given as { component, data }."
            , items = P.child
            }
          , centered =
                  P.booleanWith False
              //  { description = "Centres the heading, text and actions, and gives the text a narrower measure."
              }
          }
    , details =
      [ "The band spans the page; a center helper keeps its content to the reading measure. An optional eyebrow sits above its title. Its fill is the surface, or the pop when it takes the primary emphasis, and its text is derived from that fill. Its background-image, none by default, lays a gradient or picture over the fill. A call to action is a Section with actions, centered, often with the primary emphasis."
      ]
    , related = [ "Hero", "Card", "Button", "Notice" ]
    , usage =
      [ ''
        {
          "component": "Section",
          "data": {
            "centered": true,
            "title": "Ready to Book Your Treatment?",
            "text": "Contact us today to schedule your personalised spa experience.",
            "actions": [
              {
                "component": "Button",
                "data": {"variant": "primary", "label": "Book Now", "href": "/contact"}
              }
            ]
          }
        }''
      ]
    }
