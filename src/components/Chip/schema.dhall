let P = ../prelude.dhall

in  { title = "Chip"
    , type = "object"
    , description = "A short label that can be pressed and released, as in a set of filters. A short label that cannot be pressed is a Badge."
    , categories = [ "Input" ]
    , level = "primitive"
    , function = "input"
    , browser = "hydrate"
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
    , structuralProperties =
      { static =
        { appearance = "none"
        , display = "inline-flex"
        , `align-items` = "center"
        , font = "inherit"
        , `line-height` = "1"
        , `white-space` = "nowrap"
        , cursor = "pointer"
        , `border-style` = "solid"
        , `outline-style` = "solid"
        , `transition-property` = "background-color, color, border-color, outline, box-shadow, opacity"
        }
      , disabled.cursor = "not-allowed"
      }
    , arguments =
          P.commonAttributes
      //  { label = P.described "The chip's text."
          , value = P.described "The value the chip stands for, given to its button."
          , pressed =
              P.booleanWith False // { description = "Whether the chip is pressed. Bound, so pressing it is read back." }
          , disabled =
              P.booleanWith False // { description = "Prevents the chip from being pressed and shows the disabled state." }
          }
    , required = [ "label" ]
    , details =
      [ "A chip is a button carrying aria-pressed, which says whether it is pressed; pressing it toggles it. No native element expresses a chip, so it is selected by its class, and Button's element rules exclude buttons with the chip class, so a chip is styled by Chip alone."
      , "Pressing it needs its script, which runs once the page loads. Until then, as drawn on the server, it shows its state but cannot change it."
      ]
    , stateEffects =
      { hover = "A box-shadow ring appears."
      , focus = "The focus outline appears."
      , disabled = "It fades to half opacity; the pointer shows that it is not allowed."
      }
    , related = [ "Badge", "Button" ]
    , usage =
      [ ''
        {"component": "Chip", "data": {"label": "Input", "value": "input", "pressed": true}}''
      ]
    }
