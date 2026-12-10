let P = ../prelude.dhall

let soft = "color-mix(in oklch, currentColor var(--ink-soft), transparent)"

let faint = "color-mix(in oklch, currentColor 20%, transparent)"

in  { title = "TokenGraph"
    , type = "object"
    , description = "The token hierarchy behind one component, drawn as a graph: every token it depends on, each below the tokens it references, with an editor that changes a token on the page as you type."
    , categories = [ "Input" ]
    , level = "composite"
    , function = "input"
    , browser = "render"
    , variants = [ "tertiary" ]
    , states = [ "static" ]
    , themeableProperties = [ "gap" ]
    , values.gap = "calc(var(--space-page) * 4)"
    , structuralProperties.static = { display = "flex", `flex-direction` = "column" }
    , parts.canvas =
      { selector = "[data-token-graph-canvas]"
      , themeableProperties = [ "block-size", "border-width", "border-color", "border-radius" ]
      , structuralProperties.static =
        { position = "relative"
        , overflow = "hidden"
        , `border-style` = "solid"
        , `--xy-background-color` = "var(--color-base)"
        , `--xy-background-pattern-color` = faint
        , `--xy-edge-stroke` = faint
        , `--xy-controls-button-background-color` = "var(--color-surface)"
        , `--xy-controls-button-background-color-hover` =
            "color-mix(in oklab, var(--color-surface), var(--interaction) var(--mix-hover))"
        , `--xy-controls-button-color` = "currentColor"
        , `--xy-controls-button-color-hover` = "currentColor"
        , `--xy-controls-button-border-color` = faint
        , `--xy-attribution-background-color` = "var(--color-base)"
        , `--xy-handle-background-color` = faint
        , `--xy-handle-border-color` = faint
        }
      }
    , values.canvas-block-size = "min(75vh, 48rem)"
    , values.canvas-border-width = "var(--border-width-hairline)"
    , values.canvas-border-color = faint
    , values.canvas-border-radius = "var(--border-radius-corner)"
    , parts.lines =
      { selector = "svg"
      , themeableProperties = [] : List Text
      , structuralProperties.static = { `max-inline-size` = "none" }
      }
    , parts.edge =
      { selector = ".svelte-flow__edge-path"
      , themeableProperties = [ "stroke", "stroke-width" ]
      , structuralProperties.static = { `vector-effect` = "non-scaling-stroke" }
      }
    , values.edge-stroke = faint
    , values.edge-stroke-width = "1.5px"
    , parts.edge-affects =
      { selector = ".svelte-flow__edge.affects .svelte-flow__edge-path"
      , themeableProperties = [ "stroke", "stroke-width" ]
      }
    , values.edge-affects-stroke = "var(--color-accent)"
    , values.edge-affects-stroke-width = "2.5px"
    , parts.edge-affected-by =
      { selector = ".svelte-flow__edge.affected-by .svelte-flow__edge-path"
      , themeableProperties = [ "stroke", "stroke-width" ]
      }
    , values.edge-affected-by-stroke = "var(--color-pop)"
    , values.edge-affected-by-stroke-width = "2.5px"
    , parts.edge-indirect =
      { selector = ".svelte-flow__edge.indirect .svelte-flow__edge-path"
      , themeableProperties = [ "stroke" ]
      }
    , values.edge-indirect-stroke = soft
    , parts.edge-unrelated =
      { selector = ".svelte-flow__edge.unrelated .svelte-flow__edge-path"
      , themeableProperties = [ "opacity" ]
      }
    , values.edge-unrelated-opacity = "0.08"
    , parts.editor =
      { selector = "[data-token-graph-editor]"
      , themeableProperties =
        [ "background-color", "border-width", "border-color", "border-radius", "padding", "gap", "box-shadow", "inline-size" ]
      , structuralProperties.static =
        { position = "absolute"
        , `inset-block-start` = "1rem"
        , `inset-inline-end` = "1rem"
        , `z-index` = "10"
        , display = "flex"
        , `flex-direction` = "column"
        , `border-style` = "solid"
        , `overflow-wrap` = "anywhere"
        }
      }
    , values.editor-background-color = "var(--color-surface)"
    , values.editor-border-width = "var(--border-width-hairline)"
    , values.editor-border-color = faint
    , values.editor-border-radius = "var(--border-radius-corner)"
    , values.editor-padding = "calc(var(--space-page) * 4)"
    , values.editor-gap = "calc(var(--space-page) * 2)"
    , values.editor-box-shadow = "var(--shadow-overlay)"
    , values.editor-inline-size = "min(28rem, 90%)"
    , parts.node =
      { selector = "[data-token-node]"
      , themeableProperties =
        [ "background-color", "border-width", "border-color", "border-radius", "padding-block", "padding-inline", "font-size", "opacity" ]
      , structuralProperties.static =
        { display = "grid"
        , `inline-size` = "340px"
        , `border-style` = "solid"
        }
      }
    , values.node-background-color = "var(--color-surface)"
    , values.node-border-width = "var(--border-width-hairline)"
    , values.node-border-color = faint
    , values.node-border-radius = "var(--border-radius-corner)"
    , values.node-padding-block = "0.4rem"
    , values.node-padding-inline = "0.6rem"
    , values.node-font-size = "var(--font-size-small)"
    , values.node-opacity = "1"
    , parts.node-value =
      { selector = "[data-token-node] span"
      , themeableProperties = [ "color" ]
      , structuralProperties.static =
        { `white-space` = "nowrap"
        , overflow = "hidden"
        , `text-overflow` = "ellipsis"
        }
      }
    , values.node-value-color = soft
    , parts.node-edited =
      { selector = "[data-token-node][data-edited]"
      , themeableProperties = [ "border-color" ]
      }
    , values.node-edited-border-color = "var(--color-accent)"
    , parts.node-picked =
      { selector = "[data-token-node][data-relation=\"picked\"]"
      , themeableProperties = [ "outline" ]
      }
    , values.node-picked-outline = "var(--outline-width-focus) solid currentColor"
    , parts.node-affects =
      { selector = "[data-token-node][data-relation=\"affects\"]"
      , themeableProperties = [ "background-color", "border-color" ]
      }
    , values.node-affects-background-color = "color-mix(in oklab, var(--color-accent) 35%, var(--color-surface))"
    , values.node-affects-border-color = "var(--color-accent)"
    , parts.node-affected-by =
      { selector = "[data-token-node][data-relation=\"affected-by\"]"
      , themeableProperties = [ "background-color", "border-color" ]
      }
    , values.node-affected-by-background-color = "color-mix(in oklab, var(--color-pop) 35%, var(--color-surface))"
    , values.node-affected-by-border-color = "var(--color-pop)"
    , parts.node-indirect =
      { selector = "[data-token-node][data-relation=\"indirect\"]"
      , themeableProperties = [ "border-color" ]
      }
    , values.node-indirect-border-color = soft
    , parts.node-unrelated =
      { selector = "[data-token-node][data-relation=\"unrelated\"]"
      , themeableProperties = [ "opacity" ]
      }
    , values.node-unrelated-opacity = "0.25"
    , arguments =
          P.commonAttributes
      //  { component = P.described "The title of the component whose tokens are drawn."
          , tokens = P.described "The address of tokens.json, which the binary writes beside the stylesheet, at /wacss/tokens.json."
          , pathPrefix =
              P.stringWith "/component/" // { description = "Where each component's page is: this followed by its name in kebab case." }
          }
    , required = [ "component", "tokens" ]
    , details =
      [ "It reads the tokens from tokens.json in the browser and draws them with Svelte Flow, every token one layer below the deepest token it references. Selecting a token highlights the tokens it affects in the accent, the tokens that affect it in the pop and indirect relations in the muted text color, and opens an editor; an edit is set on the html element, so every component on the page changes as you type. A Select opens another component's page; the component's tokens, or all tokens, can be copied with the edits as a :root block, and the edits can be reset."
      ]
    , related = [ "Specimen", "Select" ]
    , usage =
      [ ''
        {
          "component": "TokenGraph",
          "data": {"component": "Button", "tokens": "/wacss/tokens.json"}
        }''
      ]
    }
