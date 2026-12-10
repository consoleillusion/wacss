let P = ../prelude.dhall

in  { title = "Fieldset"
    , type = "object"
    , description = "A group of related controls under one legend, such as the choices of a question. Disabled, it disables every control in it."
    , categories = [ "Input" ]
    , level = "composite"
    , function = "input"
    , element = [ "fieldset" ]
    , variants = [ "tertiary" ]
    , states = [ "static", "disabled" ]
    , themeableProperties = [ "gap", "opacity", "transition-duration", "transition-timing-function" ]
    , values.background-color = "transparent"
    , values.gap = "var(--gap-content)"
    , values.opacity = "var(--opacity-rest)"
    , values.transition-duration = "var(--duration-interaction)"
    , values.transition-timing-function = "var(--easing)"
    , structuralProperties =
      { static = { display = "grid", `transition-property` = "opacity" }
      , disabled.cursor = "not-allowed"
      }
    , parts.legend =
      { selector = "legend"
      , themeableProperties = [ "font-weight", "padding-block-end" ]
      , structuralProperties.static.padding = "0"
      }
    , values.legend-font-weight = "var(--font-weight-ui)"
    , values.legend-padding-block-end = "var(--gap-content)"
    , arguments =
          P.commonAttributes
      //  { legend = P.described "The group's name, read before each control in it."
          , disabled =
              P.booleanWith False // { description = "Disables every control in the group." }
          }
    , details =
      [ "It is the native fieldset element, whose frame the reset removes; its controls are laid out in a grid with the gap between them. Its legend is a part, set in the interface weight above the controls. Disabling the fieldset disables every control in it, as the browser does, and dims the group."
      ]
    , stateEffects.disabled = "It fades to half opacity; the pointer shows that it is not allowed."
    , related = [ "Radio", "Checkbox", "Form" ]
    , usage =
      [ ''
        {
          "component": "Fieldset",
          "data": {"legend": "Choose one"},
          "children": [{"component": "Checkbox", "data": {"label": "Send me updates"}}]
        }''
      ]
    }
