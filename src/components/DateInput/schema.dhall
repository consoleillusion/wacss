let P = ../prelude.dhall

in  { title = "DateInput"
    , type = "object"
    , description = "A date, a time, or both, chosen with the browser's own picker. A native input with its label."
    , categories = [ "Input" ]
    , level = "primitive"
    , function = "input"
    , element = [ "input[type=date]", "input[type=time]", "input[type=datetime-local]" ]
    , variants = [ "tertiary" ]
    , states = [ "static", "hover", "focus", "disabled" ]
    , themeableProperties =
      [ "background-color"
      , "color"
      , "border-color"
      , "border-width"
      , "border-radius"
      , "padding-block"
      , "padding-inline"
      , "font-size"
      , "outline"
      , "box-shadow"
      , "opacity"
      , "transition-duration"
      , "transition-timing-function"
      ]
    , values.border-radius = "var(--border-radius-corner)"
    , values.border-width = "var(--border-width-hairline)"
    , values.box-shadow = "var(--box-shadow-rest)"
    , values.font-size = "var(--font-size-body)"
    , values.opacity = "var(--opacity-rest)"
    , values.outline = "var(--outline-rest)"
    , values.padding-block = "var(--padding-control-block)"
    , values.padding-inline = "var(--padding-control-inline)"
    , values.transition-duration = "var(--duration-interaction)"
    , values.transition-timing-function = "var(--easing)"
    , structuralProperties = P.controlStructure
    , arguments =
          P.fieldAttributes
      //  P.fieldArguments
      //  { type =
                  P.choice [ "date", "time", "datetime-local" ] "date"
              //  { description = "Whether a date, a time, or both are chosen." }
          , min = P.described "The earliest value accepted."
          , max = P.described "The latest value accepted."
          }
    , details =
      [ "Its label is above it and any help below, arranged by the stack layout helper."
      ]
    , stateEffects =
      { hover = "A box-shadow ring appears."
      , focus = "The focus outline appears."
      , disabled = "It fades to half opacity; the pointer shows that it is not allowed."
      }
    , usage =
      [ ''
        {
          "component": "DateInput",
          "data": {"label": "Arrival", "type": "date", "name": "arrival"}
        }''
      ]
    }
