-- Shared building blocks for every component schema.dhall.
-- A schema starts with:  let P = ../prelude.dhall in { ... }

let string = { type = "string" }

let boolean = { type = "boolean" }

let number = { type = "number" }

let integer = { type = "integer" }

let object = { type = "object", additionalProperties = True }

let stringWith = \(default : Text) -> { type = "string", default }

let booleanWith = \(default : Bool) -> { type = "boolean", default }

let numberWith = \(default : Double) -> { type = "number", default }

let integerWith = \(default : Natural) -> { type = "integer", default }

let choice =
      \(enum : List Text) ->
      \(default : Text) ->
        { type = "string", enum, default }

let described = \(description : Text) -> { type = "string", description }

let child =
      { type = "object"
      , description = "Another component, given as data: its title and the data it receives."
      , properties = { component = string, data = object }
      , required = [ "component" ]
      }

let commonAttributes =
      { id = described "Passed to the root element."
      , class = described "Added to the root element, for layout helpers."
      }

let fieldAttributes =
      commonAttributes // { id = described "Passed to the control, which the label names." }

let chartArguments =
      { data =
        { type = "array"
        , description = "The rows of data, each an object."
        , items = { type = "object" }
        }
      , label = described "The text that names the chart to assistive technology."
      }

let chartStructure =
      { display = "block"
      , position = "relative"
      , `inline-size` = "100%"
      , `aspect-ratio` = "16 / 9"
      , `--chart-1` = "var(--color-accent)"
      , `--chart-2` = "var(--color-informational)"
      , `--chart-3` = "var(--color-positive)"
      , `--chart-4` = "var(--color-warning)"
      , `--chart-5` = "var(--color-danger)"
      , `--chart-6` = "var(--color-pop)"
      , `--color-primary` = "var(--chart-1)"
      , `--color-surface-content` = "currentColor"
      , `--color-surface-100` = "var(--color-surface)"
      , `--color-surface-200` = "var(--color-base)"
      , `--color-surface-300` = "color-mix(in oklch, currentColor 20%, transparent)"
      }

let controlStateEffects =
      { hover = "The hover ring is drawn with box-shadow."
      , focus = "The focus ring is drawn with the outline, orthogonally to hover."
      , disabled = "It fades; the pointer shows that it is not allowed."
      }

let controlProperties =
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

let controlStructure =
      { static =
        { font = "inherit"
        , `border-style` = "solid"
        , `outline-style` = "solid"
        , `transition-property` = "background-color, outline, box-shadow, opacity"
        }
      , disabled.cursor = "not-allowed"
      }

let fieldArguments =
      { label = described "Text naming the field."
      , help = described "A sentence of guidance shown below the field."
      , name = described "The form field's name."
      , value = described "The field's value."
      , required =
              booleanWith False
          //  { description = "Marks the field as one that must be filled in." }
      , disabled =
          booleanWith False // { description = "Prevents input and shows the disabled state." }
      }

in  { string
    , boolean
    , number
    , integer
    , object
    , stringWith
    , booleanWith
    , numberWith
    , integerWith
    , choice
    , described
    , child
    , commonAttributes
    , fieldAttributes
    , controlStateEffects
    , chartArguments
    , chartStructure
    , controlProperties
    , controlStructure
    , fieldArguments
    }
