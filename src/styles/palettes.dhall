-- The color configuration of wacss: the top of its color hierarchy. The token generator
-- writes the color tokens from it, the book writes its Palettes chapter from it, and the demo
-- lists its palettes. Nothing else holds a color value.
--
--   palettes — the palettes wacss ships, the first the default. A palette is named after its
--              accent, and is every color derived from that accent: its decor colors, with
--              the intent colors, which every palette shares.
--              name        lowercase; data-palette="<name>" selects it
--              kanji       its name in Japanese, written down the right of its pages in the book
--              hue         the accent's oklch hue in degrees, the prima of the palette
--              description what the palette is named for and how its colors read
--   decor    — the decor colors, base, surface, accent and pop, which every palette has, made
--              from its hue. Each has a use, a turn of the hue (0 keeps the palette's hue) and a
--              lightness and chroma in each mode, the same in every palette.
--   intent   — the intent colors: positive, warning, danger and informational, the intent of
--              what they mark. Each keeps its own hue and use, the same in every palette, mixed
--              with a small share of the prima's complement so it stays distinct from a palette
--              whose prima lies near it. All share one lightness, chroma and mix in each mode.

let Tone = { lightness : Double, chroma : Double }

let Palette = { name : Text, kanji : Text, hue : Natural, description : Text }

let Decor = { name : Text, use : Text, turn : Natural, light : Tone, dark : Tone }

let Intent = { name : Text, hue : Natural, use : Text }

in  { palettes =
          [ { name = "kinari"
            , kanji = "生成"
            , hue = 85
            , description =
                "Unbleached cloth: the natural white of raw silk and cotton, and the warm tan of undyed thread. Quiet and warm, a page that reads like paper."
            }
          , { name = "matcha"
            , kanji = "抹茶"
            , hue = 125
            , description =
                "Whisked tea: the soft green of powdered tea, deepening toward koicha, the thick tea of the ceremony. Calm and grounded, the green of a still afternoon."
            }
          , { name = "aizome"
            , kanji = "藍染"
            , hue = 250
            , description =
                "Indigo dyeing: cloth dipped again and again in the indigo vat, from a faded wash to the deepest kon. Cool and steady, the blue of workwear and night."
            }
          , { name = "sakura"
            , kanji = "桜"
            , hue = 0
            , description =
                "Cherry blossom: the pink of petals in early spring, from the pale bloom to the rose at its heart. Gentle and bright, a page with the warmth of flowers."
            }
          ]
        : List Palette
-- The colors show the emphasized elements in order
-- base, surface, accent, pop
    , decor =
          [ { name = "base"
            , use = "Least emphasized. The background of the page. Close to neutral, with a trace of the palette's hue."
            , turn = 0
            , light = { lightness = 0.975, chroma = 0.003 }
            , dark = { lightness = 0.18, chroma = 0.0012 }
            }
          , { name = "surface"
            , use = "Focus areas such as raised surfaces, cards, panels and inputs: a step lighter than the base in both modes. A raised panel reads as lifted toward the light. In both light and dark modes it should be slightly lighter than the surface, as light indicates focus."
            , turn = 0
            , light = { lightness = 0.995, chroma = 0.002 }
            , dark = { lightness = 0.215, chroma = 0.0015 }
            }
          , { name = "accent"
            , use = "For components that are meant to draw focus. The color the palette is named for, deep in light mode and light in dark, so it stands clear of the page: the focus ring, a checked control, a selected segment and a link in code. The secondary variant takes a soft wash of it, not the color itself."
            , turn = 0
            , light = { lightness = 0.40, chroma = 0.085 }
            , dark = { lightness = 0.8, chroma = 0.075 }
            }
          , { name = "pop"
            , use = "For components that are meant to be the primary focus. The second accent, for critical emphasis: the fill of the primary variant, for calls to action, and of selected text."
            , turn = 0
            , light = { lightness = 0.37, chroma = 0.11 }
            , dark = { lightness = 0.86, chroma = 0.085 }
            }
          ]
        : List Decor
    , intent =
      { colors =
            [ { name = "positive", hue = 147, use = "Success, confirmation" }
            , { name = "warning", hue = 57, use = "Caution, reversible risk" }
            , { name = "danger", hue = 30, use = "Destructive or failed" }
            , { name = "informational", hue = 270, use = "Neutral notice" }
            ]
          : List Intent
      , light = { lightness = 0.4, chroma = 0.09 } : Tone
      , dark = { lightness = 0.3, chroma = 0.09 } : Tone
      , mix = 10
      }
    }
