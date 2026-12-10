let P = ../prelude.dhall

in  { title = "FilterGrid"
    , type = "object"
    , description = "A grid of items that can be narrowed by tags: one SegmentedControl for each kind of tag, each holding All and one choice for each value, above a grid in which every item is shown in its own frame. An item is shown when it matches every control."
    , categories = [ "Input" ]
    , level = "composite"
    , function = "input"
    , browser = "enhance"
    , variants = [ "tertiary" ]
    , states = [ "static" ]
    , themeableProperties = [ "gap" ]
    , values.gap = "calc(var(--space-page) * 12)"
    , structuralProperties.static = { display = "flex", `flex-direction` = "column" }
    , parts.filters =
      { selector = "[data-filter-grid-filters]"
      , themeableProperties = [ "gap" ]
      , structuralProperties.static =
        { display = "flex"
        , `flex-wrap` = "wrap"
        , `justify-content` = "center"
        }
      }
    , values.filters-gap = "calc(var(--space-page) * 6)"
    , parts.item =
      { selector = "[data-filter-grid-item]:not([hidden])"
      , themeableProperties =
        [ "background-color", "border-radius", "padding", "min-block-size" ]
      , structuralProperties.static =
        { display = "grid"
        , `grid-template-rows` = "1fr auto"
        , `place-items` = "center"
        , `min-inline-size` = "0"
        , margin = "0"
        }
      }
    , values.item-background-color = "var(--color-surface)"
    , values.item-border-radius = "var(--border-radius-corner)"
    , values.item-padding = "calc(var(--space-page) * 6)"
    , values.item-min-block-size = "calc(var(--space-page) * 40)"
    , parts.caption =
      { selector = "[data-filter-grid-item] > figcaption"
      , themeableProperties = [ "color", "font-size", "padding-block-start" ]
      , structuralProperties.static = { `justify-self` = "start" }
      }
    , values.caption-color = "color-mix(in oklch, currentColor var(--ink-soft), transparent)"
    , values.caption-font-size = "var(--font-size-small)"
    , values.caption-padding-block-start = "calc(var(--space-page) * 4)"
    , arguments =
          P.commonAttributes
      //  { filters =
            { type = "array"
            , description = "The kinds of tag to filter by, in order, each { name, label, values }: the tag's name, the control's label, and its values in order."
            , items =
              { type = "object"
              , properties =
                { name = P.described "The tag's name."
                , label = P.described "The label of the control."
                }
              }
            }
          , items =
            { type = "array"
            , description = "The items, in order, each { label, tags, component, data, children }: a label for assistive technology, the item's value for each tag, and the component shown, given as data."
            , items = P.object
            }
          , allLabel = P.stringWith "All" // { description = "The choice that shows every value." }
          }
    , required = [ "filters", "items" ]
    , details =
      [ "The items are laid out by a Grid, each in a figure on the surface, with its label as the figure's caption beneath it. Each control is a SegmentedControl with one group of Chips; it dispatches segmentedchange, and the grid sets hidden on the items that do not match. The controls combine with AND: an item is shown only when every control allows it. The items are drawn by the shared renderer, so an item that responds to input is made interactive in the browser."
      ]
    , related = [ "Grid", "SegmentedControl", "Chip" ]
    , usage =
      [ ''
        {
          "component": "FilterGrid",
          "data": {
            "filters": [{"name": "level", "label": "Level", "values": ["primitive", "composite"]}],
            "items": [
              {
                "label": "Button",
                "tags": {"level": "primitive"},
                "component": "Button",
                "data": {"label": "Button"}
              }
            ]
          }
        }''
      ]
    }
