# States
<!--raw-typst <states> -->
A state is a condition a component can be in. For each property in the
state's channel, a rule sets the component's L3 slot for that property to
`var(--<state>-<property>)`. There are no state tokens and no state in an L3
token name. The shipped defaults give each state exactly one channel, one
CSS property it owns (each variant has two); a library user can change that in `channel.scss`
([choosing your own channels](#channels:choosing)).

## The vocabulary
<!--raw-typst <states:vocabulary> -->
<!--raw-typst
#table(
  columns: 3,
  [State], [Selector, placed inside `:where(…)`], [Meaning],
  ..vocabulary.states.map(st => (
    raw(st.name),
    if st.selector == "" { none } else if st.pointer { raw(":is(<interactive>)" + st.selector) } else { raw(st.selector) },
    st.meaning,
  )).flatten(),
)
-->

`<interactive>` is the elements a person can act on:
<!--raw-typst #raw(vocabulary.interactive) -->. The pointer states,
<!--raw-typst #listed(vocabulary.states.filter(st => st.pointer).map(st => raw(st.name))) -->, apply only to them, so nothing that cannot be used ever
looks as if it could. A component that is not interactive, such as a
Badge, declares no pointer states at all; a label that can be pressed is a
different component, a Chip. An element that has its own
interaction, such as a globe that can be turned, is made focusable with
`tabindex` and so is interactive. `focus` needs no such limit, because
only these elements take focus.

`static` means no particular condition. A pair of opposites such as open
and closed is a single state: the absence of `open` is `static`. Selectors
prefer native pseudo-classes, then ARIA attributes, then the `data-*`
attributes bits-ui sets. Wrapping them in `:where()` gives every state rule
the same specificity as the base rule of its component.

## The default channels
<!--raw-typst <states:channels> -->
| State | Channel token | Property | What the rule sets the slot to |
| --- | --- | --- | --- |
| `static` | none | none | The L3 base value |
| `hover` | `--hover-box-shadow` | `box-shadow` | Two shadows: a gap in the page's color, then a ring |
| `focus` | `--focus-outline` | `outline` | `var(--outline-width-focus) solid var(--ring)` |
| `active` | `--active-transform` | `transform` | `scale(var(--scale-active))` |
| `open` | `--open-rotate` | `rotate` | `0.5turn` |
| `current` | `--current-font-weight` | `font-weight` | `var(--font-weight-heading)` |
| `disabled` | `--disabled-opacity` | `opacity` | `var(--opacity-disabled)` |
| `buffering` | `--buffering-filter` | `filter` | `saturate(50%)` |

`buffering` is what used to be called `loading`: a component waiting for
work to finish, marked with `aria-busy="true"`, desaturates. A component's
`loading` argument may set that attribute, but the styling state is
`buffering`. There is no `pressed` styling state: `aria-pressed` describes a
toggle's condition without changing a channel.

The hover ring is a shadow and the focus ring is an outline, different
properties chosen so that a control can be hovered and focused at the same
time without either ring undoing the other
([focus and hover](#channels:ring)). Text that stands for the current page
reads heavier; disabled content fades. None of these states changes layout.

The states, their selectors and their order are defined in
`src/components/vocabulary.dhall`, which the generator and this table both
read. A component lists the states it supports. The
order above is also the order in which state rules are written, so if two
states that are true at once were given the same property, the later one
would win. Orthogonal channels make that unnecessary.
