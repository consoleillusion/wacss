let P = ../prelude.dhall

in  { title = "Badge"
    , type = "object"
    , description = "A short label that marks something: a count, a status, a score. It cannot be pressed; a short label that can is a Chip."
    , categories = [ "Display" ]
    , level = "primitive"
    , function = "display"
    , variants = [ "tertiary", "positive", "warning", "danger", "informational" ]
    , states = [ "static" ]
    , themeableProperties =
      [ "background-color", "color", "border-color", "border-width", "border-radius", "padding-block", "padding-inline", "font-size" ]
    , values.border-radius = "var(--border-radius-corner)"
    , values.border-width = "var(--border-width-hairline)"
    , values.font-size = "var(--font-size-body)"
    , values.padding-block = "var(--padding-control-block)"
    , values.padding-inline = "var(--padding-control-inline)"
    , structuralProperties.static =
      { display = "inline-flex"
      , `align-items` = "center"
      , `line-height` = "1"
      , `white-space` = "nowrap"
      , `border-style` = "solid"
      }
    , arguments =
          P.commonAttributes
      //  { label = P.described "The badge's text."
          , variant =
                  P.choice [ "tertiary", "positive", "warning", "danger", "informational" ] "tertiary"
              //  { description = "The badge's color: the surface, or an intent color, such as positive to mark something right and danger to mark it wrong." }
          }
    , required = [ "label" ]
    , details =
      [ "A badge is a span. No native element expresses a badge, so it is selected by its class. It is not interactive, so it has no state but static: nothing about it suggests it can be pressed."
      ]
    , related = [ "Chip", "Notice", "Table" ]
    , usage =
      [ ''
        [
          {"component": "Badge", "data": {"label": "New"}},
          {"component": "Badge", "data": {"label": "4/5", "variant": "positive"}}
        ]''
      ]
    }
