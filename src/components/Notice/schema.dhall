let P = ../prelude.dhall

in  { title = "Notice"
    , type = "object"
    , description = "A message set apart from the page: a result, a warning, an error or a note. In an intent, its background is that intent color."
    , categories = [ "Display" ]
    , level = "primitive"
    , function = "display"
    , variants = [ "tertiary", "positive", "warning", "danger", "informational" ]
    , states = [ "static" ]
    , themeableProperties =
      [ "background-color", "color", "border-color", "border-width", "border-radius", "padding", "gap" ]
    , values.border-radius = "var(--border-radius-corner)"
    , values.border-width = "var(--border-width-hairline)"
    , values.gap = "var(--gap-content)"
    , values.padding = "var(--padding-content)"
    , structuralProperties.static =
      { display = "grid", `border-style` = "solid" }
    , arguments =
          P.commonAttributes
      //  { heading = P.described "A short first line, in bold."
          , text = P.described "The message. Other content can be given as children instead."
          , variant =
                  P.choice [ "tertiary", "positive", "warning", "danger", "informational" ] "tertiary"
              //  { description = "The notice's intent: none, on the surface, or positive, warning, danger or informational, in that color." }
          , role =
                  P.choice [ "status", "alert", "note" ] "status"
              //  { description = "How assistive technology announces it: status when it appears, alert at once, note not at all." }
          }
    , details =
      [ "A notice in an intent is drawn in that intent color, so its text, made from its background as every component's is, stays readable in both modes. Its border is made from its background too."
      ]
    , related = [ "Badge" ]
    , usage =
      [ ''
        {
          "component": "Notice",
          "data": {
            "variant": "positive",
            "heading": "Correct.",
            "text": "NETCONF uses port 830 by default."
          }
        }''
      , ''
        {
          "component": "Notice",
          "data": {
            "variant": "danger",
            "role": "alert",
            "heading": "Couldn't log in",
            "text": "Check your username and password."
          }
        }''
      ]
    }
