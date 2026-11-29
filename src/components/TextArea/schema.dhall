let P = ../prelude.dhall

in  { title = "TextArea"
    , type = "object"
    , description = "Text entered over several lines. A native textarea with its label."
    , categories = [ "Input" ]
    , level = "primitive"
    , function = "input"
    , element = [ "textarea" ]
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
      , "line-height"
      ]
    , structuralProperties = P.controlStructure // { static = P.controlStructure.static // { resize = "vertical" } }
    , arguments =
          P.fieldAttributes
      //  P.fieldArguments
      //  { rows = P.integerWith 4 // { description = "The number of lines shown." }
          , placeholder = P.described "Text shown while the field is empty."
          , maxlength = P.integer // { description = "The most characters accepted." }
          }
    , details =
      [ "Its label is above it and any help below, arranged by the stack layout helper. It can be resized vertically."
      ]
    , stateEffects =
      { hover = "A box-shadow ring appears."
      , focus = "The focus outline appears."
      , disabled = "It fades to half opacity; the pointer shows that it is not allowed."
      }
    , usage = [ "<TextArea label=\"Message\" name=\"message\" rows={4} />"
      ]
    }
