let P = ../prelude.dhall

in  { title = "ColorInput"
    , type = "object"
    , description = "A color, chosen with the browser's own picker. A native color input with its label."
    , categories = [ "Input" ]
    , level = "primitive"
    , function = "input"
    , element = [ "input[type=color]" ]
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
    , structuralProperties =
        P.controlStructure
      // { static =
              P.controlStructure.static
            // { `inline-size` = "3em", `block-size` = "2em", cursor = "pointer" }
         }
    , arguments = P.fieldAttributes // P.fieldArguments
    , details =
      [ "Its label is above it and any help below, arranged by the stack layout helper."
      ]
    , stateEffects =
      { hover = "A box-shadow ring appears."
      , focus = "The focus outline appears."
      , disabled = "It fades to half opacity; the pointer shows that it is not allowed."
      }
    , usage = [ "<ColorInput label=\"Color\" name=\"color\" value=\"#c23a22\" />"
      ]
    }
