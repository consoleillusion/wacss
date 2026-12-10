let P = ../prelude.dhall

in  { title = "Link"
    , type = "object"
    , description = "A link to another page or place. Every plain anchor is styled as one; it is underlined, and the current page's link reads heavier."
    , categories = [ "Navigation" ]
    , level = "primitive"
    , function = "action"
    , element = [ "a:not([data-button-root])" ]
    , variants = [ "tertiary" ]
    , states = [ "static", "hover", "focus", "current" ]
    , themeableProperties =
      [ "color"
      , "text-decoration-color"
      , "text-decoration-thickness"
      , "font-weight"
      , "outline"
      , "box-shadow"
      , "transition-duration"
      , "transition-timing-function"
      ]
    , values.background-color = "transparent"
    , values.box-shadow = "var(--box-shadow-rest)"
    , values.font-weight = "var(--font-weight-body)"
    , values.outline = "var(--outline-rest)"
    , values.text-decoration-thickness = "var(--underline-thickness)"
    , values.transition-duration = "var(--duration-interaction)"
    , values.transition-timing-function = "var(--easing)"
    , structuralProperties.static =
      { `text-decoration-line` = "underline"
      , `text-underline-offset` = "0.2em"
      , `outline-style` = "solid"
      , `transition-property` = "text-decoration-color, outline, box-shadow"
      }
    , arguments =
          P.commonAttributes
      //  { href = P.described "Where the link goes."
          , label = P.described "The link's text."
          , current =
                  P.booleanWith False
              //  { description = "Marks the link as the current page's, with aria-current." }
          }
    , required = [ "href" ]
    , details =
      [ "It is underlined, with the underline drawn as a hairline."
      ]
    , stateEffects =
      { hover = "A box-shadow ring appears."
      , focus = "The focus outline appears."
      , current = "The text reads in the heading weight."
      }
    , usage =
      [ ''
        {"component": "Link", "data": {"href": "/guide", "label": "Read the guide"}}''
      ]
    }
