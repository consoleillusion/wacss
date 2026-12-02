let P = ../prelude.dhall

in  { title = "Section"
    , type = "object"
    , description = "A band across the page that holds one stretch of content: a heading, a line of text and actions, or anything given in its slot. It is the full-width surface behind a call to action."
    , categories = [ "Display" ]
    , level = "block"
    , function = "display"
    , variants = [ "tertiary" ]
    , states = [ "static" ]
    , themeableProperties =
      [ "background-color"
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
    , values.description-color = "color-mix(in oklch, var(--section-color) var(--ink-soft), transparent)"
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
      , `background-image` = "var(--section-wash, none)"
      , `background-position` = "center"
      , `background-size` = "cover"
      }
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
          , wash = P.described "A CSS image, such as a gradient, laid over the band's color. Passed as data, not as a styling class."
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
      [ "The band spans the page; a center helper keeps its content to the reading measure. It sits on the near-neutral surface, never on a saturated fill; an optional wash, given as data, lays a gradient or picture over it. A call to action is a Section with actions, centered, whose color comes only from its primary Button."
      ]
    , related = [ "Hero", "Card", "Button", "Notice" ]
    , usage =
      [ ''
        <Section centered title="Ready to Book Your Treatment?"
          text="Contact us today to schedule your personalised spa experience."
          actions={[{ component: "Button", data: { variant: "primary", label: "Book Now", href: "/contact" } }]} />''
      ]
    }
