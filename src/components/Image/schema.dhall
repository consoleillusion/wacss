let P = ../prelude.dhall

in  { title = "Image"
    , type = "object"
    , description = "A picture: a native image, sized to the space it is given. It is the component a Card's figure expects when that figure holds a photograph."
    , categories = [ "Display" ]
    , level = "primitive"
    , function = "display"
    , variants = [ "tertiary" ]
    , states = [ "static" ]
    , themeableProperties =
      [ "background-color"
      , "border-color"
      , "border-width"
      , "border-radius"
      , "box-shadow"
      , "max-inline-size"
      , "aspect-ratio"
      , "object-fit"
      , "opacity"
      , "filter"
      , "transition-duration"
      , "transition-timing-function"
      ]
    , values.aspect-ratio = "var(--aspect-ratio-media)"
    , values.border-radius = "var(--border-radius-corner)"
    , values.border-width = "var(--border-width-hairline)"
    , values.box-shadow = "var(--box-shadow-rest)"
    , values.filter = "var(--filter-rest)"
    , values.max-inline-size = "var(--measure)"
    , values.object-fit = "cover"
    , values.opacity = "var(--opacity-rest)"
    , values.transition-duration = "var(--duration-interaction)"
    , values.transition-timing-function = "var(--easing)"
    , structuralProperties.static =
      { display = "block"
      , `inline-size` = "100%"
      , `border-style` = "solid"
      , `overflow` = "hidden"
      , `transition-property` = "box-shadow, opacity, filter"
      }
    , arguments =
          P.commonAttributes
      //  { src = P.described "The picture's address."
          , alt = P.described "Alternative text describing the picture; an empty string marks it decorative."
          , width = P.integer // { description = "The picture's intrinsic width, in pixels." }
          , height = P.integer // { description = "The picture's intrinsic height, in pixels." }
          , loading =
                  P.choice [ "lazy", "eager" ] "lazy"
              //  { description = "Whether the browser waits until the picture is near the page." }
          , decoding =
                  P.choice [ "async", "sync", "auto" ] "async"
              //  { description = "How the browser decodes the picture." }
          }
    , required = [ "src", "alt" ]
    , details =
      [ "The image fills its width and keeps its aspect ratio, cropping with object-fit when its frame is a different shape. Its aspect ratio is the L2 default --aspect-ratio-media, so a consumer can change it once for every picture; its object-fit is its own value, cover."
      ]
    , related = [ "Card", "Hero" ]
    , usage =
      [ ''
        {
          "component": "Image",
          "data": {"src": "/massage.jpg", "alt": "A massage treatment in progress"}
        }''
      ]
    }
