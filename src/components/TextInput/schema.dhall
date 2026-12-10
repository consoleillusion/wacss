let P = ../prelude.dhall

in  { title = "TextInput"
    , type = "object"
    , description = "Text entered on one line: text, email, url, password, tel or search. A native input with its label."
    , categories = [ "Input" ]
    , level = "primitive"
    , function = "input"
    , element = [ "input:not([type])", "input[type=text]", "input[type=email]", "input[type=url]", "input[type=password]", "input[type=tel]", "input[type=search]" ]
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
                  P.choice [ "text", "email", "url", "password", "tel", "search" ] "text"
              //  { description = "The kind of text, which sets the keyboard and the browser's checks." }
          , placeholder = P.described "Text shown while the field is empty."
          , minlength = P.integer // { description = "The fewest characters accepted." }
          , maxlength = P.integer // { description = "The most characters accepted." }
          , pattern = P.described "A regular expression the value must match."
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
          "component": "TextInput",
          "data": {"label": "Email", "type": "email", "name": "email", "required": true}
        }''
      ]
    }
