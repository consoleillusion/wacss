let P = ../prelude.dhall

in  { title = "ThemeSwitcher"
    , type = "object"
    , description = "The controls that choose how a site looks: a Select for the theme, a Select for the palette and a ModeToggle for light or dark. Each choice is set on the html element and remembered between visits."
    , categories = [ "Input" ]
    , level = "composite"
    , function = "input"
    , browser = "enhance"
    , variants = [ "tertiary" ]
    , states = [ "static" ]
    , themeableProperties = [ "gap" ]
    , values.gap = "var(--gap-content)"
    , structuralProperties.static =
      { display = "flex"
      , `flex-wrap` = "wrap"
      , `align-items` = "center"
      }
    , arguments =
          P.commonAttributes
      //  { themes =
            { type = "array"
            , description = "The themes to offer, in order, each { name, palette }: its name, set as data-theme, and the palette it uses unless another is chosen."
            , items =
              { type = "object"
              , properties =
                { name = P.described "The theme's name."
                , palette = P.described "The theme's default palette."
                }
              }
            }
          , palettes =
            { type = "array"
            , description = "The palettes to offer, in order, each set as data-palette."
            , items = P.string
            }
          , themeLabel = P.stringWith "Theme" // { description = "The label of the theme Select." }
          , paletteLabel =
              P.stringWith "Palette" // { description = "The label of the palette Select." }
          }
    , required = [ "themes", "palettes" ]
    , details =
      [ "Choosing a theme sets data-theme and drops a palette chosen before, so the theme's own palette is shown; choosing a palette sets data-palette. The theme, the palette and the mode are stored under wacss:theme, wacss:palette and wacss:mode. A short script inside the component restores them as soon as it is read, before the rest of the page is drawn, and only while the remembered theme and palette are still among those offered."
      ]
    , related = [ "ModeToggle", "Select", "NavBar" ]
    , usage =
      [ ''
        {
          "component": "ThemeSwitcher",
          "data": {
            "themes": [{"name": "wa", "palette": "kinari"}, {"name": "hon", "palette": "aizome"}],
            "palettes": ["kinari", "aizome", "sakura"]
          }
        }''
      ]
    }
