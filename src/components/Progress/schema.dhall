let P = ../prelude.dhall

in  { title = "Progress"
    , type = "object"
    , description = "How far a task has come: a native progress bar, with a label above it and a line of text below. Its bar takes the accent, or an intent color."
    , categories = [ "Display" ]
    , level = "primitive"
    , function = "display"
    , element = [ "progress" ]
    , variants = [ "tertiary", "secondary", "positive", "warning", "danger", "informational" ]
    , states = [ "static" ]
    , themeableProperties = [ "accent-color", "block-size" ]
    , values.block-size = "calc(var(--space) * 2)"
    , values.accent-color = "var(--color-accent)"
    , structuralProperties.static = { `inline-size` = "100%", margin = "0" }
    , arguments =
          P.commonAttributes
      //  { label = P.described "Text naming what is measured, above the bar."
          , value = P.number // { description = "How much is done. Leave it out for a bar that shows only that work is going on." }
          , max = P.numberWith 1.0 // { description = "How much there is to do." }
          , text = P.described "A line below the bar, such as 7 correct of 9 answered."
          , variant =
                  P.choice [ "tertiary", "secondary", "positive", "warning", "danger", "informational" ] "tertiary"
              //  { description = "The bar's color: the accent, or an intent color." }
          }
    , details =
      [ "It is the native progress element, colored through accent-color, so it is drawn by the browser and announced as a progress bar. Its height is a component token, at twice the space step."
      ]
    , related = [ "Stat" ]
    , usage =
      [ ''
        {
          "component": "Progress",
          "data": {"label": "Quiz", "value": 9, "max": 20, "text": "7 correct of 9 answered"}
        }''
      ]
    }
