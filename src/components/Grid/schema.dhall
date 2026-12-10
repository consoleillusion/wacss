let P = ../prelude.dhall

in  { title = "Grid"
    , type = "object"
    , description = "A layout of equal cells: as many to a row as the space allows, each at least a given width, the rest wrapping onto the next row. It holds other components, given as data, and lays them out."
    , categories = [ "Display" ]
    , level = "block"
    , function = "display"
    , variants = [ "tertiary" ]
    , states = [ "static" ]
    , themeableProperties = [ "gap", "grid-template-columns" ]
    , values.gap = "calc(var(--space-page) * 14)"
    , values.grid-template-columns = "repeat(auto-fit, minmax(min(var(--grid-min, 16rem), 100%), 1fr))"
    , structuralProperties.static = { display = "grid" }
    , arguments =
          P.commonAttributes
      //  { items =
            { type = "array"
            , description = "The components to lay out, in order, each given as data."
            , items = P.child
            }
          , minItemWidth =
              P.stringWith "16rem" // { description = "The narrowest a cell may be, such as 20rem." }
          }
    , required = [] : List Text
    , details =
      [ "Its cells are its items, drawn by the shared renderer, or its children. The narrowest width is set on its root as --grid-min, which does not inherit, so a Grid inside another keeps its own. Any element with the class grid is laid out as a Grid."
      ]
    , related = [ "FilterGrid", "Section" ]
    , usage =
      [ ''
        {
          "component": "Grid",
          "data": {
            "minItemWidth": "20rem",
            "items": [
              {"component": "Stat", "data": {"value": "12", "label": "Years"}},
              {"component": "Stat", "data": {"value": "4.9", "label": "Rating"}}
            ]
          }
        }''
      ]
    }
