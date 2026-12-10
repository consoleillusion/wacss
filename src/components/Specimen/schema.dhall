let P = ../prelude.dhall

in  { title = "Specimen"
    , type = "object"
    , description = "One component shown in each of its variants, side by side, each under a small label naming the variant, with a Select that puts all of them into one of the component's states."
    , categories = [ "Input" ]
    , level = "composite"
    , function = "input"
    , browser = "enhance"
    , variants = [ "tertiary" ]
    , states = [ "static" ]
    , themeableProperties = [ "gap" ]
    , values.gap = "calc(var(--space-page) * 6)"
    , structuralProperties.static =
      { display = "flex"
      , `flex-wrap` = "wrap"
      , `align-items` = "flex-start"
      }
    , parts.instance =
      { selector = "[data-specimen-instance]"
      , themeableProperties = [ "gap" ]
      , structuralProperties.static =
        { display = "grid"
        , `justify-items` = "start"
        , margin = "0"
        , `max-inline-size` = "100%"
        }
      }
    , values.instance-gap = "calc(var(--space-page) * 2)"
    , parts.label =
      { selector = "figcaption"
      , themeableProperties = [ "color", "font-size" ]
      }
    , values.label-color = "color-mix(in oklch, currentColor var(--ink-soft), transparent)"
    , values.label-font-size = "var(--font-size-small)"
    , arguments =
          P.commonAttributes
      //  { component = P.described "The title of the component to show."
          , data =
              P.object // { description = "The data every instance receives; each also receives its variant." }
          , variants =
            { type = "array"
            , description = "The variants to show, in order."
            , items = P.string
            }
          , states =
            { type = "array"
            , description = "The states the Select offers, in order, starting with static."
            , items = P.string
            }
          , channels =
              P.object // { description = "For each state, the properties its channel sets, as the generator records them." }
          , selector =
              P.described "The selector of the component's root, such as .card or button, so a state is applied to it."
          , children =
            { type = "array"
            , description = "Components every instance holds as its children, such as a Toolbar's Buttons, each given as data."
            , items = P.child
            }
          , stateLabel = P.stringWith "State" // { description = "The label of the Select." }
          }
    , required = [ "component", "variants" ]
    , details =
      [ "Choosing a state applies it to the instances beside the Select, and only to those; choosing static undoes it. Disabled, buffering and open are applied as the attributes that cause them: aria-disabled, aria-busy and aria-expanded. A page cannot make an element hovered, focused or active, so for those the element's channel properties are set inline to var(--<state>-<property>), pointing its shared slot at that state's channel token. With no state other than static, the Select is disabled."
      ]
    , related = [ "Select", "Table" ]
    , usage =
      [ ''
        {
          "component": "Specimen",
          "data": {
            "component": "Button",
            "data": {"label": "Button"},
            "variants": ["tertiary", "primary"],
            "states": ["static", "hover"],
            "channels": {"hover": ["box-shadow"]},
            "selector": "button"
          }
        }''
      ]
    }
