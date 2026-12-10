let P = ../prelude.dhall

in  { title = "MobileNav"
    , type = "object"
    , description = "A compact navigation for narrow screens: a toggle that discloses the page's links beneath it. The toggle says whether it is open, so the menu's state is a real condition, not a styling argument."
    , categories = [ "Navigation" ]
    , level = "composite"
    , function = "action"
    , browser = "hydrate"
    , variants = [ "tertiary" ]
    , states = [ "static", "open" ]
    , themeableProperties =
      [ "background-color"
      , "color"
      , "border-color"
      , "border-width"
      , "padding-block"
      , "padding-inline"
      , "gap"
      ]
    , values.background-color = "transparent"
    , values.toggle-background-color = "transparent"
    , values.link-background-color = "transparent"
    , values.border-width = "var(--border-width-container)"
    , values.gap = "var(--gap-content)"
    , values.link-box-shadow = "var(--box-shadow-rest)"
    , values.link-outline = "var(--outline-rest)"
    , values.link-text-decoration-thickness = "var(--underline-thickness)"
    , values.link-transition-duration = "var(--duration-interaction)"
    , values.link-transition-timing-function = "var(--easing)"
    , values.menu-border-block-end-width = "var(--border-width-hairline)"
    , values.menu-gap = "var(--gap-content)"
    , values.menu-padding-block = "var(--padding-control-block)"
    , values.padding-block = "var(--padding-control-block)"
    , values.padding-inline = "var(--padding-control-inline)"
    , values.toggle-border-radius = "var(--border-radius-corner)"
    , values.toggle-border-width = "var(--border-width-hairline)"
    , values.toggle-font-size = "var(--font-size-body)"
    , values.toggle-padding-block = "var(--padding-control-block)"
    , values.toggle-padding-inline = "var(--padding-control-inline)"
    , structuralProperties.static =
      { display = "block"
      , `border-style` = "solid"
      }
    , parts.toggle =
      { selector = "button"
      , themeableProperties =
        [ "background-color"
        , "color"
        , "border-color"
        , "border-width"
        , "border-radius"
        , "padding-block"
        , "padding-inline"
        , "font-size"
        ]
      , structuralProperties.static =
        { display = "inline-flex"
        , `align-items` = "center"
        , `justify-content` = "center"
        , `border-style` = "solid"
        , cursor = "pointer"
        }
      }
    , parts.menu =
      { selector = "[data-mobile-nav-menu]"
      , themeableProperties =
        [ "gap"
        , "padding-block"
        , "border-color"
        , "border-block-end-width"
        ]
      , structuralProperties =
        { static =
          { display = "none"
          , `align-items` = "center"
          , `border-block-end-style` = "solid"
          }
        , open.display = "grid"
        }
      }
    , parts.link =
      { selector = "a"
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
        { `text-decoration-line` = "none"
        , `outline-style` = "solid"
        , `transition-property` = "color, text-decoration-color, outline, box-shadow"
        }
      }
    , arguments =
          P.commonAttributes
      //  { label = P.described "The toggle's accessible name, such as Toggle menu."
          , links =
            { type = "array"
            , description = "The links, in order."
            , items =
              { type = "object"
              , properties =
                { href = P.described "Where the link goes."
                , label = P.described "The link's text."
                }
              , required = [ "href", "label" ]
              }
            }
          , current = P.described "The path of the page shown; its link is marked current."
          }
    , required = [ "label" ]
    , details =
      [ "It is a Svelte component, because opening a menu is behaviour. Its root carries data-state=\"open\" only while the menu is shown; the vocabulary's open selector reads that attribute. The toggle also carries aria-expanded and names the menu it controls."
      ]
    , stateEffects.open = "The menu appears beneath the toggle."
    , related = [ "NavBar", "Link", "Icon" ]
    , usage =
      [ ''
        {
          "component": "MobileNav",
          "data": {
            "label": "Toggle menu",
            "current": "/services",
            "links": [{"href": "/", "label": "Home"}, {"href": "/services", "label": "Services"}]
          }
        }''
      ]
    }
