let P = ../prelude.dhall

in  { title = "Rating"
    , type = "object"
    , description = "A score out of five drawn as stars, with an optional label beside it, such as the score and how many reviews it comes from. It sums up reviews above or beside the testimonials they come from."
    , categories = [ "Display" ]
    , level = "primitive"
    , function = "display"
    , variants = [ "tertiary" ]
    , states = [ "static" ]
    , themeableProperties = [ "font-size" ]
    , values.font-size = "var(--font-size-body)"
    , structuralProperties.static = { display = "block" }
    , parts.stars =
      { selector = "[data-rating-stars]"
      , themeableProperties = [ "color", "font-size" ]
      }
    , parts.label =
      { selector = "[data-rating-label]"
      , themeableProperties = [ "color", "font-size" ]
      }
    , values.stars-color = "var(--color-accent)"
    , values.stars-font-size = "var(--font-size-body)"
    , values.label-color = "color-mix(in oklch, currentColor var(--ink-soft), transparent)"
    , values.label-font-size = "var(--font-size-small)"
    , arguments =
          P.commonAttributes
      //  { value =
                  P.numberWith 5.0
              //  { description = "The score out of five. The stars show it rounded to the nearest whole star; the label can give it exactly."
                 }
          , label = P.described "Text beside the stars, such as the exact score and the number of reviews."
          }
    , required = [ "value" ]
    , details =
      [ "The stars are drawn with star characters in the accent, not an image: they scale with the text and are announced as a score out of five. The label follows them on the same line, after a space, smaller and softer than the text around it. The rating is a line of text, so it follows the alignment of the text around it."
      ]
    , related = [ "Testimonial", "Stat" ]
    , usage =
      [ ''
        {"component": "Rating", "data": {"value": 5, "label": "5.0 · 115 Google reviews"}}''
      ]
    }
