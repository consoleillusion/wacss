let P = ../prelude.dhall

in  { title = "NumberInput"
    , type = "object"
    , description = "A number, typed or stepped. A native input with its label."
    , categories = [ "Input" ]
    , level = "primitive"
    , function = "input"
    , element = [ "input[type=number]" ]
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
    , structuralProperties = P.controlStructure
    , arguments =
          P.fieldAttributes
      //  P.fieldArguments
      //  { type = P.choice [ "number" ] "number" // { description = "Always number." }
          , min = P.number // { description = "The smallest value accepted." }
          , max = P.number // { description = "The largest value accepted." } , step = P.described "The step between values, or any."
          }
    , details =
      [ "Its label is above it and any help below, arranged by the stack layout helper."
      ]
    , stateEffects =
      { hover = "A box-shadow ring appears."
      , focus = "The focus outline appears."
      , disabled = "It fades to half opacity; the pointer shows that it is not allowed."
      }
    , usage = [ "<NumberInput label=\"Quantity\" name=\"quantity\" value={3} min={1} max={9} />"
      ]
    }
