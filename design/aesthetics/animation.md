# Animation
<!--raw-typst <animation> -->
In wacss, movement is always a reply. Nothing animates until a person
does something, and the same action always produces the same movement.
The mechanism behind every state is described in
[channels](#channels) and the color changes in
[palettes](#palettes:states); this chapter covers motion itself.

## What moves
<!--raw-typst <animation:what> -->
| When a person… | …this moves |
| --- | --- |
| presses a control | it sinks slightly, to `--scale-active` of its size, and returns on release |
| rests the pointer on a control | a ring moves out from its edge as it fades in |
| drags an item of a sortable list | the item follows the pointer and the others glide aside; let go, it settles into place |
| opens or closes an accordion section | its body slides open or closed as its chevron turns half a turn |

Every other state response is a change of shadow, size, weight, opacity
or saturation, and it eases in over the same duration, so a ring fades in
rather than switches on. Opacity, shadow, transform and filter are
animated, and the height of a section as it opens or closes; nothing else
in the layout moves.

## Timing
<!--raw-typst <animation:timing> -->
<!--raw-typst
#let (base, unit) = measure("--duration-base")
-->
<!--raw-typst
#let (ratio, _) = measure("--duration-ratio")
-->
<!--raw-typst
#let (turns, _) = measure("--turn-ratio")
-->
<!--raw-typst
#let ms(x) = str(calc.round(x)) + " " + unit
-->
Four durations are derived from one base of <!--raw-typst #ms(base) --> (`--duration-base`)
and a ratio of <!--raw-typst #str(ratio) --> (`--duration-ratio`).
`--duration-interaction`, <!--raw-typst #ms(base) -->, is used for every direct response to
input: quick enough to feel immediate, long enough to be seen.
`--duration-surface`, <!--raw-typst #ms(base * ratio) -->, is for surfaces that appear or move.
`--duration-reveal`, <!--raw-typst #ms(base * calc.pow(ratio, 3)) -->, is for disclosures large enough that
the eye should follow them. `--duration-turn`, <!--raw-typst #str(calc.round(turns)) --> base durations
(<!--raw-typst #str(calc.round(base * turns / 1000)) --> s, from the L1 `--turn-ratio`), is one full turn of something that
turns, such as a Globe; it is `--duration-turn`, which a turning component gives its `animation-duration`.

Something that turns does so while its `animation-play-state` is
`running`, its own default. A Globe's hover state draws a box-shadow ring,
as any other interactive component's does; it does not start or stop the
turn. Every change of speed is a transition like any other: a Globe that
speeds up or slows down does so over the base duration and along
`--easing`, as its colors change. A component whose motion is drawn by a
script reads these from its own computed style, so its tokens govern it.
The shipped channels give states their own properties; a library user may
declare a different channel for a turn
([choosing your own channels](#channels:choosing)).

## Easing
<!--raw-typst <animation:easing> -->
Every transition uses `--easing`, `cubic-bezier(0.2, 0, 0, 1)`: an
ease-out curve that gathers itself for an instant, moves, and settles
gently, the way a physical object comes to rest. It spreads the change
across the whole duration, so a color or a shadow is seen to move rather
than to jump. There is no
bounce, no overshoot and no constant-speed movement. A second curve,
`--easing-ambient`, eases in and out for the rare movement that is not a
direct reply to input.

## What never moves
<!--raw-typst <animation:never> -->
There are no looping effects, no parallax, no carousels that advance on
their own, and no video that plays itself. The single state not triggered
directly by a person is `buffering`, and it reports work they asked for.
Motion never carries information that is unavailable without it, and a
reduced-motion preference removes it entirely
([reset](#helpers:reset)).
