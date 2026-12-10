let P = ../prelude.dhall

in  { title = "MediaBlock"
    , type = "object"
    , description = "A figure with its explanation: a picture or symbol beside or above an eyebrow, a heading, a sentence or two, an optional list and the actions that follow. It is the item behind most marketing sections: a service, a selling point, a step, a team member or an about-us passage."
    , categories = [ "Display" ]
    , level = "composite"
    , function = "display"
    , variants = [ "tertiary" ]
    , states = [ "static" ]
    , themeableProperties =
      [ "background-color"
      , "color"
      , "border-color"
      , "border-width"
      , "border-radius"
      , "padding"
      , "gap"
      , "box-shadow"
      ]
    , values =
      { background-color = "transparent"
      , eyebrow-color = "var(--color-accent)"
      , eyebrow-font-size = "var(--font-size-eyebrow)"
      , eyebrow-font-weight = "var(--font-weight-eyebrow)"
      , eyebrow-letter-spacing = "var(--letter-spacing-eyebrow)"
      , eyebrow-text-transform = "var(--text-transform-eyebrow)"
      , heading-font-size = "var(--font-size-heading)"
      , heading-font-weight = "var(--font-weight-heading)"
      , heading-line-height = "var(--line-height-heading)"
      , description-color = "color-mix(in oklch, var(--media-block-color) var(--ink-soft), transparent)"
      }
    , values.border-width = "var(--border-width-container)"
    , values.padding = "0"
    , values.frame-background-color = "var(--color-surface)"
    , values.frame-border-width = "0"
    , values.frame-padding-block = "0"
    , values.frame-padding-inline = "0"
    , values.border-radius = "var(--border-radius-corner)"
    , values.box-shadow = "var(--box-shadow-rest)"
    , values.description-font-size = "var(--font-size-body)"
    , values.description-line-height = "var(--line-height-body)"
    , values.figure-border-radius = "var(--border-radius-corner)"
    , values.frame-border-radius = "var(--border-radius-corner)"
    , values.frame-box-shadow = "var(--box-shadow-rest)"
    , values.gap = "var(--gap-content)"
    , structuralProperties.static =
      { display = "block"
      , `border-style` = "solid"
      }
    , parts.figure =
      { selector = "[data-media-figure]"
      , themeableProperties = [ "border-radius" ]
      , structuralProperties.static =
        { display = "grid"
        , `place-items` = "start"
        , `align-content` = "start"
        , `min-inline-size` = "0"
        , overflow = "hidden"
        }
      }
    , parts.frame =
      { selector = "[data-media-frame]"
      , themeableProperties =
        [ "background-color"
        , "color"
        , "border-color"
        , "border-width"
        , "border-radius"
        , "padding-block"
        , "padding-inline"
        , "box-shadow"
        ]
      , structuralProperties.static =
        { display = "grid"
        , `place-items` = "center"
        , `inline-size` = "3.5em"
        , `block-size` = "3.5em"
        , `border-style` = "solid"
        }
      }
    , parts.eyebrow =
      { selector = "[data-media-eyebrow]"
      , themeableProperties = [ "color", "font-size", "font-weight", "letter-spacing", "text-transform" ]
      }
    , parts.heading =
      { selector = "h3"
      , themeableProperties = [ "color", "font-size", "font-weight", "line-height" ]
      }
    , parts.description =
      { selector = "p"
      , themeableProperties = [ "color", "font-size", "line-height" ]
      }
    , arguments =
          P.commonAttributes
      //  { figure =
                P.child
            //  { description = "The picture or symbol, as a component given by title: an Image, an Icon, a Stat or a map." }
          , placement =
                  P.choice [ "top", "start", "end" ] "top"
              //  { description = "Where the figure sits: above the text, or before or after it in the reading direction. Beside the text, figure and text share the width equally and stack when it runs short." }
          , eyebrow = P.described "A short label above the heading."
          , title = P.described "The heading."
          , text = P.described "The explanation beneath the heading."
          , list = P.child // { description = "A component after the text, usually a CheckList." }
          , actions =
            { type = "array"
            , description = "Buttons or links after the text, each given as { component, data }."
            , items = P.child
            }
          }
    , required = [ "title" ]
    , details =
      [ "Its figure, list and actions are components given as data and loaded by title, so a MediaBlock holds an Image, an Icon or a Button without importing them. An Icon is set in a small square tile on the surface color, --color-surface, without a border; any other figure fills the figure's width. The figure comes first in the source when it is placed on top or at the start and last when it is placed at the end, so the visual order matches the reading order. Beside the text, figure and text are arranged by the switcher layout helper; the text by the stack helper and the actions by the cluster helper."
      ]
    , related = [ "Section", "Image", "Icon", "CheckList", "Card" ]
    , usage =
      [ ''
        {
          "component": "MediaBlock",
          "data": {
            "figure": {"component": "Icon", "data": {"name": "sparkles"}},
            "title": "Premium Products",
            "text": "We use only the finest natural and professional-grade beauty products."
          }
        }''
      , ''
        {
          "component": "MediaBlock",
          "data": {
            "placement": "start",
            "figure": {"component": "Image", "data": {"src": "/studio.jpg", "alt": "The treatment room"}},
            "eyebrow": "About us",
            "title": "A spa that comes to you",
            "text": "Christina has brought treatments to clients' homes across Auckland for ten years.",
            "actions": [
              {
                "component": "Button",
                "data": {"variant": "primary", "label": "Book now", "href": "/contact"}
              }
            ]
          }
        }''
      ]
    }
