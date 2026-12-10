let P = ../prelude.dhall

in  { title = "SegmentedControl"
    , type = "object"
    , description = "A row of groups of Chips, each group holding one choice: a compact control for filtering or switching views."
    , categories = [ "Input" ]
    , level = "composite"
    , function = "input"
    , browser = "hydrate"
    , variants = [ "tertiary" ]
    , states = [ "static" ]
    , themeableProperties =
      [ "background-color"
      , "color"
      , "border-color"
      , "border-width"
      , "border-radius"
      , "padding-block"
      , "padding-inline"
      , "gap"
      ]
    , values.border-width = "var(--border-width-container)"
    , values.border-radius = "var(--border-radius-corner)"
    , values.gap = "var(--gap-content)"
    , values.group-gap = "var(--gap-content)"
    , values.option-font-size = "var(--font-size-body)"
    , values.option-padding-block = "var(--padding-control-block)"
    , values.option-padding-inline = "var(--padding-control-inline)"
    , values.padding-block = "var(--padding-control-block)"
    , values.padding-inline = "var(--padding-control-inline)"
    , structuralProperties.static =
      { display = "inline-flex"
      , `flex-wrap` = "wrap"
      , `align-items` = "center"
      , `border-style` = "solid"
      }
    , parts =
      { group =
        { selector = "div"
        , themeableProperties = [ "gap" ]
        , structuralProperties.static = { display = "flex", `align-items` = "center" }
        }
      , option =
        { selector = ".chip"
        , themeableProperties =
          [ "background-color"
          , "color"
          , "border-color"
          , "border-radius"
          , "padding-block"
          , "padding-inline"
          , "font-size"
          ]
        }
      , selection =
        { selector = ".chip[aria-pressed=\"true\"]"
        , themeableProperties =
          [ "background-color", "color", "border-color", "border-radius", "font-weight" ]
        }
      }
    , values =
      { option-background-color = "var(--segmented-control-background-color)"
      , option-border-color = "transparent"
      , option-border-radius = "0"
      , selection-background-color = "var(--color-accent)"
      , selection-border-color = "var(--color-accent)"
      , selection-border-radius = "0"
      , selection-font-weight = "var(--font-weight-ui)"
      }
    , arguments =
          P.commonAttributes
      //  { label =
              P.described "The name of the whole control, for assistive technology."
          , groups =
            { type = "array"
            , description = "The groups of choices: { name, label, value, options }, each option { label, value }. Bound in Svelte, so each group's chosen value is read back."
            , items =
              { type = "object"
              , properties =
                { name = P.described "The group's key, reported when its choice changes."
                , label = P.described "The group's name, for assistive technology."
                , value = P.described "The chosen value; the first option when it is absent."
                , options =
                  { type = "array"
                  , description = "The choices, in order."
                  , items =
                    { type = "object"
                    , properties =
                      { label = P.described "The option's visible text."
                      , value = P.described "The value the option stands for."
                      }
                    , required = [ "label", "value" ]
                    }
                  }
                }
              , required = [ "name", "label", "options" ]
              }
            }
          , onchange =
            { type = "function"
            , description = "Called with { name, value } when one group's choice changes."
            }
          }
    , required = [ "groups" ]
    , details =
      [ "Each group contains Chips, so one option in it is pressed at a time. Choosing another releases the first; the groups do not affect one another. The whole control and each group name themselves for assistive technology."
      , "It needs its script, which runs once the page loads. Choosing an option calls onchange with its group's name and value, and dispatches a bubbling segmentedchange event with the same detail, so either can drive a filter or a view."
      , "The left and right arrow keys, Home and End, move within a group and choose the option they move to; Tab moves between groups."
      ]
    , related = [ "Chip", "Radio", "Toolbar" ]
    , usage =
      [ ''
        {
          "component": "SegmentedControl",
          "data": {
            "label": "Filter components",
            "groups": [
              {
                "name": "level",
                "label": "Level",
                "options": [{"label": "All", "value": "all"}, {"label": "Primitive", "value": "primitive"}]
              }
            ]
          }
        }''
      ]
    }
