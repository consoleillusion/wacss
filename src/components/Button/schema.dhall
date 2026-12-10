let P = ../prelude.dhall

in  { title = "Button"
    , type = "object"
    , description = "An action. Wraps the bits-ui Button; renders a button, or an anchor when href is set. A button that discloses content (aria-expanded) draws a chevron that turns while open."
    , categories = [ "Action" ]
    , level = "primitive"
    , function = "action"
    , element = [ "button:not(.chip, [class^=\"lc-\"])", "a[data-button-root]" ]
    , variants = [ "tertiary", "secondary", "primary", "danger" ]
    , states = [ "static", "hover", "focus", "active", "open", "disabled", "buffering" ]
    , themeableProperties =
      [ "background-color"
      , "background-image"
      , "color"
      , "border-color"
      , "border-width"
      , "border-radius"
      , "padding-block"
      , "padding-inline"
      , "gap"
      , "font-size"
      , "font-weight"
      , "outline"
      , "box-shadow"
      , "transform"
      , "opacity"
      , "filter"
      , "transition-duration"
      , "transition-timing-function"
      ]
    , values.after-rotate = "none"
    , values.after-transition-duration = "var(--duration-interaction)"
    , values.after-transition-timing-function = "var(--easing)"
    , values.border-radius = "var(--border-radius-corner)"
    , values.border-width = "var(--border-width-hairline)"
    , values.box-shadow = "var(--box-shadow-rest)"
    , values.filter = "var(--filter-rest)"
    , values.font-size = "var(--font-size-body)"
    , values.font-weight = "var(--font-weight-body)"
    , values.gap = "var(--gap-content)"
    , values.opacity = "var(--opacity-rest)"
    , values.outline = "var(--outline-rest)"
    , values.padding-block = "var(--padding-control-block)"
    , values.padding-inline = "var(--padding-control-inline)"
    , values.transform = "var(--transform-rest)"
    , values.transition-duration = "var(--duration-interaction)"
    , values.transition-timing-function = "var(--easing)"
    , structuralProperties =
      { static =
        { appearance = "none"
        , display = "inline-flex"
        , `align-items` = "center"
        , `justify-content` = "center"
        , `white-space` = "nowrap"
        , `text-decoration` = "none"
        , `border-style` = "solid"
        , `outline-style` = "solid"
        , `line-height` = "1"
        , cursor = "pointer"
        , `transition-property` = "background-color, color, border-color, outline, box-shadow, transform, opacity, filter"
        }
      , disabled.cursor = "not-allowed"
      }
    , pseudoElements.`::after` =
      { on = "[aria-expanded]"
      , themeableProperties =
        [ "rotate", "transition-duration", "transition-timing-function" ]
      , structuralProperties.static =
        { content = "\"\""
        , flex = "none"
        , `margin-inline-start` = "auto"
        , `inline-size` = "0.75em"
        , `block-size` = "0.75em"
        , `background-color` = "currentColor"
        , `clip-path` = "polygon(0 30%, 12% 18%, 50% 56%, 88% 18%, 100% 30%, 50% 80%)"
        , `transition-property` = "rotate"
        }
      }
    , arguments =
          P.commonAttributes
      //  { variant =
                  P.choice [ "tertiary", "secondary", "primary", "danger" ] "tertiary"
              //  { description = "Its emphasis." }
          , type =
                  P.choice [ "button", "submit", "reset" ] "button"
              //  { description = "The button's form type. Ignored when href is given." }
          , label = P.described "The text of the button. Children, if given, replace it."
          , href = P.described "Renders an anchor that goes here, instead of a button."
          , loading =
                  P.booleanWith False
              //  { description = "Marks the button busy (aria-busy), prevents activation and shows the buffering state." }
          , disabled =
                  P.booleanWith False
              //  { description = "Prevents activation and shows the disabled state." }
          }
    , details =
      [ "Because its rules select every button, the buttons inside other components, such as an accordion's triggers, are styled as Buttons too. Two kinds are left out: a Chip, which Chip styles, and the buttons LayerChart draws inside a chart, such as its legend, whose classes begin with lc- and which LayerChart styles."
      ]
    , argumentNotes = [ "Any other attribute is passed through to the element."
      ]
    , stateEffects =
      { hover = "A box-shadow ring appears."
      , focus = "The focus outline appears."
      , active = "The button scales down slightly."
      , open = "The chevron turns half a turn."
      , disabled = "It fades to half opacity; the pointer shows that it is not allowed."
      , buffering = "It desaturates while work is in progress."
      }
    , usage =
      [ ''
        [
          {"component": "Button", "data": {"label": "Cancel"}},
          {
            "component": "Button",
            "data": {"variant": "primary", "type": "submit", "label": "Save"}
          },
          {
            "component": "Button",
            "data": {"variant": "tertiary", "href": "/help", "label": "Help"}
          }
        ]''
      ]
    }
