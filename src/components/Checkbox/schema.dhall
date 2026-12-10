let P = ../prelude.dhall

in  { title = "Checkbox"
    , type = "object"
    , description = "A choice that is on or off. A native checkbox with its label beside it; its tick takes the accent."
    , categories = [ "Input" ]
    , level = "primitive"
    , function = "input"
    , element = [ "input[type=checkbox]" ]
    , variants = [ "tertiary", "secondary" ]
    , states = [ "static", "hover", "focus", "disabled" ]
    , themeableProperties =
      [ "accent-color"
      , "outline"
      , "box-shadow"
      , "opacity"
      , "transition-duration"
      , "transition-timing-function"
      ]
    , values.box-shadow = "var(--box-shadow-rest)"
    , values.opacity = "var(--opacity-rest)"
    , values.outline = "var(--outline-rest)"
    , values.transition-duration = "var(--duration-interaction)"
    , values.transition-timing-function = "var(--easing)"
    , values.accent-color = "var(--color-accent)"
    , structuralProperties =
      { static =
        { margin = "0"
        , `inline-size` = "1.1em"
        , `block-size` = "1.1em"
        , cursor = "pointer"
        , `outline-style` = "solid"
        , `transition-property` = "outline, box-shadow, opacity"
        }
      , disabled.cursor = "not-allowed"
      }
    , arguments =
          P.fieldAttributes
      //  P.fieldArguments
      //  { checked = P.booleanWith False // { description = "Whether the box is ticked." } }
    , details =
      [ "Its label is beside it, arranged by the cluster layout helper, and any help below it. The tick takes the accent through accent-color."
      ]
    , stateEffects =
      { hover = "A box-shadow ring appears."
      , focus = "The focus outline appears."
      , disabled = "It fades to half opacity; the pointer shows that it is not allowed."
      }
    , usage =
      [ ''
        {
          "component": "Checkbox",
          "data": {"label": "Send me updates", "name": "updates", "checked": true}
        }''
      ]
    }
