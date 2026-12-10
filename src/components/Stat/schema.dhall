let P = ../prelude.dhall

in  { title = "Stat"
    , type = "object"
    , description = "A number that matters, large, with a label beneath saying what it counts."
    , categories = [ "Display" ]
    , level = "primitive"
    , function = "display"
    , variants = [ "tertiary" ]
    , states = [ "static" ]
    , themeableProperties = [ "gap", "font-size" ]
    , values.font-size = "var(--font-size-body)"
    , structuralProperties.static = { display = "grid", `justify-items` = "start" }
    , parts.value =
      { selector = "data"
      , themeableProperties = [ "font-size", "font-weight", "line-height" ]
      }
    , values =
      { background-color = "transparent"
      , value-font-size = "var(--font-size-heading)"
      , value-font-weight = "var(--font-weight-heading)"
      , value-line-height = "var(--line-height-heading)"
      , gap = "0"
      }
    , arguments =
          P.commonAttributes
      //  { value = { description = "The number, or a short value such as 80%.", type = [ "number", "string" ] }
          , label = P.described "What the number counts, such as answers or correct."
          }
    , required = [ "value", "label" ]
    , details =
      [ "The number is a data element, its part value, at the heading size and weight; the label is beneath it in the body size. A row of Stats is arranged by the cluster layout helper."
      ]
    , related = [ "Progress", "Table" ]
    , usage =
      [ ''
        {
          "component": "Grid",
          "data": {
            "items": [
              {"component": "Stat", "data": {"value": "123", "label": "answers"}},
              {"component": "Stat", "data": {"value": "80%", "label": "correct"}}
            ]
          }
        }''
      ]
    }
