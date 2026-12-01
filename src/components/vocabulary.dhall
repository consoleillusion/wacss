-- The shared vocabulary of every component schema, read by the generator, the book and the demo.
--   variants   — every variant, in order, with what it is for; the first, tertiary, is the default
--                and takes the surface fill
--   states     — every state, in the order its rules are written (a later state wins), with
--                its selector, placed inside :where(…), whether it is a pointer state, which
--                applies only to the interactive elements, and what it means
--   interactive — the elements a person can act on
--   colorProperties — the CSS properties whose values come from the component's own background
--   derived    — the color properties a component makes from its own background, and how:
--                {background} stands for that background token. Text is near-white or near-black,
--                at 0.9 opacity, whichever reads better on the background; an underline is the
--                text; a border is the background moved 15% of the way to its inverse.
--   levels     — how much a component contains, from a leaf to a full-width band
--   functions  — what a component is for, reduced to display, input and action
--   categories — the kinds of component a schema's categories are chosen from, each with what
--                makes a component one of them
--
-- Variant and state effects live in src/styles/channel.scss. The defaults give each condition
-- one CSS property there; a library user can choose other channels by editing that file.

{ variants =
      [ { name = "tertiary", meaning = "The quiet default. The surface fill; no variant class." }
      , { name = "secondary", meaning = "A soft wash of the accent on the surface." }
      , { name = "primary", meaning = "The main action or emphasis in a region; the pop fill." }
      , { name = "positive", meaning = "Success or confirmation, in the positive color." }
      , { name = "warning", meaning = "Caution; a risk that can be undone, in the warning color." }
      , { name = "danger", meaning = "Destructive or failed, in the danger color." }
      , { name = "informational", meaning = "A neutral notice, in the informational color." }
      ]
    , states =
      [ { name = "static", selector = "", pointer = False, meaning = "No particular condition; the default." }
      , { name = "hover", selector = ":hover", pointer = True, meaning = "The pointer is over it; the hover ring is drawn." }
      , { name = "focus", selector = ":focus-visible", pointer = False, meaning = "It has keyboard focus; the focus outline is drawn." }
      , { name = "active", selector = ":active", pointer = True, meaning = "It is being pressed." }
      , { name = "open", selector = "[aria-expanded=\"true\"], [data-state=\"open\"]", pointer = False, meaning = "What it discloses is shown; its chevron turns." }
      , { name = "current", selector = "[aria-current=\"page\"], [aria-current=\"true\"]", pointer = False, meaning = "It stands for the page or item the reader is on, in heavier text." }
      , { name = "disabled", selector = ":disabled, [aria-disabled=\"true\"], [data-disabled]", pointer = False, meaning = "It cannot be used; it fades." }
      , { name = "buffering", selector = "[aria-busy=\"true\"]", pointer = False, meaning = "It is waiting for work to finish; it desaturates." }
      ]
    , interactive = "a[href], button, input, select, textarea, summary, [tabindex]"
    , colorProperties =
      [ "background-color"
      , "accent-color"
      , "fill"
      , "color"
      , "caret-color"
      , "stroke"
      , "border-color"
      , "text-decoration-color"
      , "column-rule-color"
      ]
    , derived =
      { color = "oklch(from {background} clamp(0.02, calc((0.5 - l) * 1000 + 0.5), 0.98) 0 0 / 0.9)"
      , `text-decoration-color` = "currentColor"
      , `border-color` = "oklch(from {background} calc(l + (1 - 2 * l) * 0.15) c h)"
      }
    , levels =
      [ { name = "primitive"
        , description = "Contains no other component. A button or a link is primitive."
        }
      , { name = "composite"
        , description = "Contains other components. A card or a testimonial is composite."
        }
      , { name = "block"
        , description = "A full-width composite section of a page, such as a Grid, Footer or NavBar."
        }
      ]
    , functions =
      [ { name = "display"
        , description = "Presents information that is not being entered. A card displays, even when it contains actions."
        }
      , { name = "input"
        , description = "Takes information from a person without sending it. Typing, choosing and configuring are inputs."
        }
      , { name = "action"
        , description = "Executes or submits something. A form is an action, even when it contains inputs."
        }
      ]
    , categories =
      [ { name = "Action"
        , description = "Does something when it is used: runs a command, or changes what the page shows."
        }
      , { name = "Display"
        , description = "A pattern for displaying or arranging information, such as a card, a table or a badge. It shows information; it does not change it."
        }
      , { name = "Input"
        , description = "Lets a person enter information or configure it: choose, type, set, order or filter. A control that configures what is shown, such as a chip, is an input, not a display."
        }
      , { name = "Navigation"
        , description = "Takes a person to another place: another page, or another part of the same one."
        }
      ]
    }
