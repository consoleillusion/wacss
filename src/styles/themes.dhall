-- The theme configuration of wacss: the top of its theme hierarchy. The token generator writes
-- a data-theme rule and the font faces from it, the book writes its Themes chapter from it, and
-- the demo lists its themes.
--
-- A theme is every style of wacss together: a default palette, the fonts, and the few L1 and L2
-- tokens that give it its character. Everything else is derived from those tokens, so a theme
-- sets only the levers in `levers` and never a component token.
--
--   themes  — the themes wacss ships, the first the default. The default theme sets no token:
--             its values are the primitives and semantic tokens themselves, and it uses the
--             system's fonts. Every other theme bundles open-source fonts.
--             name        lowercase; data-theme="<name>" selects it
--             kanji       its name in Japanese
--             description what the theme is like and what it suits
--             palette     the palette it uses unless data-palette chooses another
--             tokens      the levers it sets, each a token name and a value: only quantized L1
--                         values and the few L2 defaults in `levers`, never a token named for
--                         or used by one component
--             fonts       the font files it bundles, from src/fonts
--   levers  — the tokens a theme sets, each with what it changes. Each applies across the
--             library; a value for one component is component customization, not a theme.

let Token = { name : Text, value : Text }

let Font =
      { family : Text, file : Text, weight : Text, style : Text, license : Text }

let Theme =
      { name : Text
      , kanji : Text
      , description : Text
      , palette : Text
      , tokens : List Token
      , fonts : List Font
      }

let Lever = { name : Text, changes : Text }

let ofl = "SIL Open Font License 1.1"

in  { themes =
          [ { name = "wa"
            , kanji = "和"
            , description =
                "Harmony: the default. Square corners, hairline borders on controls only, a restrained type scale and the system's own fonts, so a page looks native and loads nothing."
            , palette = "kinari"
            , tokens = [] : List Token
            , fonts = [] : List Font
            }
          , { name = "maru"
            , kanji = "丸"
            , description =
                "Round: soft corners, generous spacing and cards raised by a gentle shadow, set in Nunito. Friendly and approachable, for salons, cafés and services for families."
            , palette = "sakura"
            , tokens =
              [ { name = "--font-family-body", value = "\"Nunito\", system-ui, sans-serif" }
              , { name = "--font-family-heading", value = "\"Nunito\", system-ui, sans-serif" }
              , { name = "--border-radius-step", value = "0.25" }
              , { name = "--space-step", value = "0.3" }
              , { name = "--font-size-ratio", value = "1.25" }
              , { name = "--font-weight-step", value = "150" }
              , { name = "--box-shadow-container", value = "var(--shadow-overlay)" }
              , { name = "--container-inset", value = "6" }
              , { name = "--duration-base", value = "300ms" }
              ]
            , fonts =
              [ { family = "Nunito", file = "nunito/nunito-latin-wght-normal.woff2", weight = "200 1000", style = "normal", license = ofl }
              ]
            }
          , { name = "hon"
            , kanji = "本"
            , description =
                "Book: an editorial theme. Fraunces headings over Source Serif 4 text, a wide type scale with tightened headings, and square corners. Considered and literary, for studios, practices and anyone who writes."
            , palette = "aizome"
            , tokens =
              [ { name = "--font-family-body", value = "\"Source Serif 4\", Georgia, serif" }
              , { name = "--font-family-heading", value = "\"Fraunces\", Georgia, serif" }
              , { name = "--font-size-ratio", value = "1.333" }
              , { name = "--font-weight-step", value = "50" }
              , { name = "--letter-spacing-heading", value = "-0.015em" }
              , { name = "--line-height-base", value = "1.6" }
              ]
            , fonts =
              [ { family = "Fraunces", file = "fraunces/fraunces-latin-wght-normal.woff2", weight = "100 900", style = "normal", license = ofl }
              , { family = "Source Serif 4", file = "source-serif-4/source-serif-4-latin-wght-normal.woff2", weight = "200 900", style = "normal", license = ofl }
              , { family = "Source Serif 4", file = "source-serif-4/source-serif-4-latin-wght-italic.woff2", weight = "200 900", style = "italic", license = ofl }
              ]
            }
          , { name = "kaku"
            , kanji = "角"
            , description =
                "Corner: a bold theme. Space Grotesk in heavy weights, two-pixel borders on controls, tight headings and quick motion. Confident and graphic, for trades, gyms and studios that want to stand out."
            , palette = "matcha"
            , tokens =
              [ { name = "--font-family-body", value = "\"Space Grotesk\", system-ui, sans-serif" }
              , { name = "--font-family-heading", value = "\"Space Grotesk\", system-ui, sans-serif" }
              , { name = "--border-width-base", value = "2px" }
              , { name = "--font-size-ratio", value = "1.25" }
              , { name = "--font-weight-step", value = "150" }
              , { name = "--letter-spacing-heading", value = "-0.03em" }
              , { name = "--duration-base", value = "160ms" }
              ]
            , fonts =
              [ { family = "Space Grotesk", file = "space-grotesk/space-grotesk-latin-wght-normal.woff2", weight = "300 700", style = "normal", license = ofl }
              ]
            }
          ]
        : List Theme
    , levers =
          [ { name = "--font-family-body", changes = "The font of text and controls." }
          , { name = "--font-family-heading", changes = "The font of headings." }
          , { name = "--font-size-ratio", changes = "How much larger each step of the type scale is: the distance between body, heading and display sizes." }
          , { name = "--font-weight-step", changes = "How much heavier interface text and headings are than body text." }
          , { name = "--letter-spacing-heading", changes = "The tracking of headings; negative tightens large type." }
          , { name = "--letter-spacing-eyebrow", changes = "The tracking of eyebrows; positive spaces small capitals." }
          , { name = "--text-transform-eyebrow", changes = "Whether eyebrows are set in capitals: none, or uppercase." }
          , { name = "--line-height-base", changes = "The leading of body text." }
          , { name = "--border-radius-step", changes = "How round every corner is." }
          , { name = "--border-width-base", changes = "The weight of every border and ring." }
          , { name = "--border-width-container", changes = "Whether blocks and composites have a border: zero, or a width." }
          , { name = "--box-shadow-container", changes = "Whether containers with a surface of their own are raised by a shadow." }
          , { name = "--container-inset", changes = "How far a container's content sits inside its edge, in steps of the page's base space." }
          , { name = "--space-step", changes = "How far apart things sit." }
          , { name = "--duration-base", changes = "How quickly everything moves." }
          ]
        : List Lever
    }
