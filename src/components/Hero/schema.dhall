let P = ../prelude.dhall

in  { title = "Hero"
    , type = "object"
    , description = "The opening of a page: an eyebrow, a heading, a line of introduction and the two or three actions that follow it. It can stand on a color or over a photograph; its background slot and overlay keep its text readable."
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
      , "min-block-size"
      , "max-inline-size"
      , "gap"
      , "box-shadow"
      ]
    , values.border-width = "var(--border-width-container)"
    , values.title-font-size = "var(--font-size-display)"
    , values.title-font-weight = "var(--font-weight-heading)"
    , values.title-line-height = "var(--line-height-display)"
    , values.max-inline-size = "var(--max-inline-size-band)"
    , values.padding-block = "var(--padding-band-block)"
    , values.padding-inline = "var(--padding-band-inline)"
    , values.content-gap = "var(--gap-intro)"
    , values.eyebrow-background-color = "transparent"
    , values.eyebrow-color = "var(--color-accent)"
    , values.eyebrow-border-width = "0"
    , values.eyebrow-padding-block = "0"
    , values.eyebrow-padding-inline = "0"
    , values.eyebrow-font-size = "var(--font-size-eyebrow)"
    , values.eyebrow-font-weight = "var(--font-weight-eyebrow)"
    , values.eyebrow-letter-spacing = "var(--letter-spacing-eyebrow)"
    , values.eyebrow-text-transform = "var(--text-transform-eyebrow)"
    , values.description-font-size = "var(--font-size-lede)"
    , values.description-color = "color-mix(in oklch, var(--hero-color) var(--ink-soft), transparent)"
    , values.border-radius = "var(--border-radius-corner)"
    , values.box-shadow = "var(--box-shadow-rest)"
    , values.content-max-inline-size = "var(--measure)"
    , values.description-line-height = "var(--line-height-body)"
    , values.eyebrow-border-radius = "var(--border-radius-corner)"
    , values.gap = "var(--gap-content)"
    , values.min-block-size = "var(--min-block-size-target)"
    , structuralProperties.static =
      { position = "relative"
      , display = "grid"
      , `place-items` = "center start"
      , overflow = "hidden"
      , `border-style` = "solid"
      , `background-image` = "var(--hero-image, none)"
      , `background-position` = "center"
      , `background-size` = "cover"
      }
    , pseudoElements.`::before` =
      { on = "[data-hero-image]"
      , themeableProperties = [ "opacity" ]
      , structuralProperties.static =
        { content = "\"\""
        , position = "absolute"
        , inset = "0"
        , background = "linear-gradient(180deg, var(--color-overlay), transparent)"
        }
      }
    , values.`before-opacity` = "var(--opacity-rest)"
    , parts.content =
      { selector = "[data-hero-content]"
      , structuralProperties.static.position = "relative"
      , themeableProperties = [ "gap", "max-inline-size" ]
      }
    , parts.eyebrow =
      { selector = "[data-hero-eyebrow]"
      , themeableProperties =
        [ "background-color"
        , "color"
        , "border-color"
        , "border-width"
        , "border-radius"
        , "padding-block"
        , "padding-inline"
        , "font-size"
        , "font-weight"
        , "letter-spacing"
        , "text-transform"
        ]
      , structuralProperties.static =
        { display = "inline-block"
        , `border-style` = "solid"
        }
      }
    , parts.title =
      { selector = "h1"
      , themeableProperties = [ "color", "font-size", "font-weight", "line-height" ]
      }
    , parts.accent =
      { selector = "[data-hero-accent]"
      , themeableProperties = [ "color" ]
      }
    , parts.description =
      { selector = "p"
      , themeableProperties = [ "color", "font-size", "line-height" ]
      }
    , arguments =
          P.commonAttributes
      //  { `as` =
                  P.choice [ "section", "div", "header" ] "section"
              //  { description = "The hero's root element." }
          , image = P.described "The address of a background photograph."
          , eyebrow = P.described "A short label above the heading."
          , title = P.described "The main heading."
          , titleAccent = P.described "A second line of the heading, set apart in the accent's color."
          , text = P.described "The introduction beneath the heading."
          , actions =
            { type = "array"
            , description = "Buttons or links after the introduction, each given as { component, data }."
            , items = P.child
            }
          , centered =
                  P.booleanWith False
              //  { description = "Centres the content and its actions."
              }
          }
    , details =
      [ "A photograph is passed as data and laid under the content; the overlay is a pseudo-element, so it needs no extra element in the page. The content part sits above it. Actions are components loaded by title, as in a Section."
      ]
    , related = [ "Section", "Button", "Link", "Image" ]
    , usage =
      [ ''
        {
          "component": "Hero",
          "data": {
            "image": "/massage.jpg",
            "eyebrow": "Mobile Beauty Spa · Auckland",
            "title": "Beauty & Wellness",
            "titleAccent": "At Your Doorstep",
            "text": "Experience personalised beauty treatments in the comfort of your home.",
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
