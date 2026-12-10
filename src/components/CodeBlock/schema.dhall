let P = ../prelude.dhall

in  { title = "CodeBlock"
    , type = "object"
    , description = "A block of code, highlighted, with a button that copies it."
    , categories = [ "Display" ]
    , level = "composite"
    , function = "display"
    , browser = "enhance"
    , variants = [ "tertiary" ]
    , states = [ "static" ]
    , themeableProperties =
      [ "background-color"
      , "color"
      , "border-color"
      , "border-width"
      , "border-radius"
      , "padding-block"
      , "padding-inline"
      , "font-size"
      ]
    , values.border-width = "var(--border-width-container)"
    , values.border-radius = "var(--border-radius-corner)"
    , values.font-size = "var(--font-size-body)"
    , values.padding-block = "var(--padding-control-block)"
    , values.padding-inline = "var(--padding-control-inline)"
    , structuralProperties.static =
      { display = "flex"
      , `flex-direction` = "column"
      , gap = "0.5em"
      , `min-inline-size` = "0"
      , `border-style` = "solid"
      , `--syntax-foreground` = "currentColor"
      , `--syntax-background` = "transparent"
      , `--syntax-token-keyword` = "var(--color-accent)"
      , `--syntax-token-string` = "color-mix(in oklab, var(--color-positive) 45%, currentColor)"
      , `--syntax-token-string-expression` = "color-mix(in oklab, var(--color-positive) 45%, currentColor)"
      , `--syntax-token-constant` = "color-mix(in oklab, var(--color-informational) 45%, currentColor)"
      , `--syntax-token-function` = "color-mix(in oklab, var(--color-warning) 45%, currentColor)"
      , `--syntax-token-parameter` = "currentColor"
      , `--syntax-token-punctuation` = "color-mix(in oklch, currentColor 68%, transparent)"
      , `--syntax-token-comment` = "color-mix(in oklch, currentColor 68%, transparent)"
      , `--syntax-token-link` = "var(--color-accent)"
      , `--syntax-token-inserted` = "color-mix(in oklab, var(--color-positive) 45%, currentColor)"
      , `--syntax-token-deleted` = "color-mix(in oklab, var(--color-danger) 45%, currentColor)"
      , `--syntax-token-changed` = "color-mix(in oklab, var(--color-warning) 45%, currentColor)"
      }
    , arguments =
          P.commonAttributes
      //  { code = P.described "The code shown."
          , lang =
                  P.choice [ "css", "html", "js", "json", "sh", "ts" ] "json"
              //  { description = "The language it is written in, which decides its highlighting." }
          , label = P.described "A short name shown above the code. Without it, the language is shown."
          , copy =
              P.booleanWith True // { description = "Whether a button copies the code." }
          }
    , required = [ "code" ]
    , details =
      [ "Its code is highlighted on the server by Shiki, with its JavaScript regular-expression engine, so the colors are in the page before any JavaScript runs. Shiki's css-variables theme marks each part of the code with one of its variables, such as --syntax-token-keyword. CodeBlock sets these on its own root, from the palette's colors and its own text, so the highlighting follows the palette and the mode."
      , "Above the code, the spread layout helper places the label at one end and the copy button, a tertiary Button, at the other. Pressing the button copies the code as it was given and says Copied for a moment; this, and only this, needs JavaScript, and CodeBlock.client.ts provides it. Shiki itself never reaches the browser."
      ]
    , usage =
      [ ''
        {
          "component": "CodeBlock",
          "data": {"lang": "ts", "code": "const greeting = \"Hello\";"}
        }''
      ]
    }
