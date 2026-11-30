#lang little-opticist/book
@chapter[23]{Two Directions}

@lede{A ray gets a second direction, and the old functions do not notice.}

@frame{
We are breaking @emph{round}. The recipe for a piece of optics, from the top. Step 1.

@reply{
State: what must be written down about an electron to know where it goes next. Since @Chapter[1] that has been a height above the axis and a slope.
}}

@frame{
Above. In which direction is “above”?

@reply{
Up the page. I drew the axis across the page, and every ray I ever traced stayed in the page.
}}

@frame{
And an electron that leaves the axis toward you, out of the page?

@reply{
I never traced one. Not one, in twenty-two chapters.
}}

@frame{
You did not need to. A round lens bends a ray that is in the page. Which way?

@reply{
Toward the axis or away from it. Never out of the page: a round lens has no left and no right to prefer. On the turntable of @Chapter[11], the ray stays in its plane.
}}

@frame{
And the electron that left toward you?

@reply{
Turn the apparatus a quarter turn and it is the first electron. A round lens cannot tell the difference. So one plane through the axis stood for all of them.
}}

@frame{
That was an invariant, used for twenty-two chapters without a name. Roundness is what let two numbers be enough. Now the field has a left and a right.

@reply{
Then a ray can be pushed out of its plane. I must know where it is in both directions across the column, and how fast it climbs in both. Four numbers. A tuple of four: @code{(up x y sx sy)}.
}}

@frame{
Before you type it. What does @code{ray-x} produce for that tuple?

@reply{
Field 0, which is @code{x}. And @code{ray-s} produces field 1, which is now @code{y}. A height where a slope should be. Every function since @Chapter[1] would read the wrong field.
}}

@frame{
Then keep the shape. A Ray has two fields, a height and a slope.

@reply{
Let each field be two numbers. A tuple of two tuples.

@scheme|{
; An Across is a tuple: (up Number Number)
; interpretation two numbers measured across the
; column: the first along x, the second along y,
; which is a quarter turn from x.

; A Ray2 is a Ray whose fields are Acrosses:
;   (up (up x y) (up sx sy))
; interpretation an electron crossing a plane at
; x along one direction and y along the other;
; it climbs sx along x and sy along y for each
; unit it flies along the axis.

; ray2 : Number Number Number Number -> Ray2
(check-expect (ray-x (ray2 3 4 1/2 0)) (up 3 4))
(check-expect (ray-s (ray2 3 4 1/2 0)) (up 1/2 0))
(define (ray2 x y sx sy)
  (make-ray (up x y) (up sx sy)))
}|
}}

@frame{
Where is @code{(ray2 3 4 0 0)}?

@reply{
Level. Three along @code{x} and four along @code{y}: five from the axis.
}}

@frame{
And @code{(ray2 0 0 1 0)}?

@reply{
On the axis, climbing along @code{x}. That is the old H, lying in the page.
}}

@frame{
Send a Ray2 across a gap.

@reply{
I must rewrite @code{drift}. Two heights to move, two slopes to keep. I shall call it @code{drift2}, and then @code{kick2}, and @code{through2}, and…
}}

@frame{
Run the old one first.

@reply{
On a Ray2? Its signature says Ray.
}}

@frame{
Run it.

@reply{
@repl|{
> (drift 2 (ray2 3 4 1/2 0))
(up (up 4 4) (up 1/2 0))
> (drift 'd (ray2 'x 'y 'sx 'sy))
(up (up (+ (* d sx) x) (+ (* d sy) y)) (up sx sy))
}|

It moved @code{x} by @code{d} times @code{sx} and @code{y} by @code{d} times @code{sy}, and it kept both slopes. That is the function I was about to write!
}}

@frame{
Why did it work? Read its body.

@reply{
@code{(+ (ray-x r) (* d (ray-s r)))}. The height, plus @code{d} times the slope. The height is now a tuple and the slope is a tuple, and @Chapter[0] said @code{+} and @code{*} go through tuples. @code{drift} never asked what a height was. It added one, and it scaled a slope.
}}

@frame{
And @code{kick}?

@reply{
@repl|{
> (kick 'p (ray2 'x 'y 'sx 'sy))
(up (up x y) (up (+ (* -1 p x) sx) (+ (* -1 p y) sy)))
}|

Both heights kept. Each slope lowered by @code{p} times its own height. Toward the axis, from every side.
}}

@frame{
How many functions have you rewritten?

@reply{
None.
}}

@frame{
Are you sure?

@reply{
@code{through} calls @code{drift} and @code{kick}. @code{trace-ray} calls @code{through}. @code{slice-lens} builds a list for @code{trace-ray}. None of them looks inside a height.

@repl|{
> (trace-ray TOY (ray2 0 0 'sx 'sy))
(up (up 0 0) (up (* -1/2 sx) (* -1/2 sy)))
> (drift (/ 1 'p) (kick 'p (ray2 'x 'y 0 0)))
(up (up 0 0) (up (* -1 p x) (* -1 p y)))
}|

The toy of @Chapter[2] forms its image for rays that leave the axis in any direction. And a lens of power @code{p} brings every level ray, from anywhere in the plane, to one point on the axis.

@scheme|{
(define ANY2 (ray2 'x 'y 'sx 'sy))

(check-expect
 (ray-x (trace-ray TOY (ray2 0 0 'sx 'sy)))
 (up 0 0))
(check-expect
 (ray-x (drift (/ 1 'p) (kick 'p (ray2 'x 'y 0 0))))
 (up 0 0))
}|

I sat down tonight to write a second ray tracer. I already had it.
}}

@frame{
Now the condition itself. @Chapter[22] wrote: “round: a turn about the axis changes nothing.” That is a purpose statement. Make it a test. Begin with a quarter turn, @code{x} toward @code{y}. Where does the Across @code{(up 1 0)} go?

@reply{
One along @code{x} becomes one along @code{y}: @code{(up 0 1)}. And @code{(up 0 1)} goes on round to @code{(up -1 0)}. So @code{(up x y)} goes to @code{(up (- y) x)}.

@scheme|{
; quarter-across : Across -> Across
; a, turned a quarter turn about the axis
(check-expect (quarter-across (up 1 0)) (up 0 1))
(check-expect (quarter-across (up 0 1)) (up -1 0))
(check-expect (quarter-across (up 3 4)) (up -4 3))
(define (quarter-across a)
  (up (- (ref a 1)) (ref a 0)))

; quarter : Ray2 -> Ray2
; the ray, turned a quarter turn about the axis
(check-expect (quarter (ray2 1 0 0 2))
              (ray2 0 1 -2 0))
(define (quarter r)
  (make-ray (quarter-across (ray-x r))
            (quarter-across (ray-s r))))
}|

The height turns and the slope turns with it.
}}

@frame{
Now say “a quarter turn changes nothing” about a lens, as two expressions that must be equal.

@reply{
Turn the ray and then send it through the lens. Or send it through the lens and then turn what comes out. If the lens cannot tell one direction from another, the two agree.

@scheme|{
(check-expect (kick 'p (quarter ANY2))
              (quarter (kick 'p ANY2)))
(check-expect (drift 'd (quarter ANY2))
              (quarter (drift 'd ANY2)))
}|

They pass. For every power, every gap, every ray.
}}

@frame{
A quarter turn is one angle. Round means every angle. Where does @code{(up 1 0)} go when it is turned through an angle @code{t}?

@reply{
@Chapter[12] measured angles so that a half turn is π. One along @code{x}, turned through @code{t}, is @code{(cos t)} along @code{x} and @code{(sin t)} along @code{y}.
}}

@frame{
And @code{(up 0 1)}?

@reply{
It starts a quarter turn ahead and stays a quarter turn ahead: @code{(quarter-across (up (cos t) (sin t)))}. Minus the sine along @code{x}, and the cosine along @code{y}.
}}

@frame{
And every other Across?

@reply{
@code{(up x y)} is @code{x} of the first and @code{y} of the second. So it goes to @code{x} of where the first went plus @code{y} of where the second went. Two arrows tell all. It is @Chapter[4] again.

@scheme|{
; turn-across : Number Across -> Across
; a, turned through the angle t about the axis
(check-expect (turn-across 0 (up 3 4)) (up 3 4))
(check-within (turn-across (/ pi 2) (up 3 4))
              (quarter-across (up 3 4))
              1e-12)
(define (turn-across t a)
  (+ (* (ref a 0) (up (cos t) (sin t)))
     (* (ref a 1) (up (- (sin t)) (cos t)))))

; turn : Number Ray2 -> Ray2
; the ray, turned through the angle t about the axis
(check-within (turn (/ pi 2) (ray2 1 0 0 2))
              (quarter (ray2 1 0 0 2))
              1e-12)
(define (turn t r)
  (make-ray (turn-across t (ray-x r))
            (turn-across t (ray-s r))))
}|
}}

@frame{
Now the test, with nothing chosen. Not even the angle.

@reply{
@scheme|{
(check-expect (kick 'p (turn 't ANY2))
              (turn 't (kick 'p ANY2)))
(check-expect (drift 'd (turn 't ANY2))
              (turn 't (drift 'd ANY2)))
(check-expect
 (trace-ray ANY-COLUMN (turn 't ANY2))
 (turn 't (trace-ray ANY-COLUMN ANY2)))
}|

All three pass. A lens is round. A gap is round. A column of gaps and lenses is round. For every angle there is.
}}

@law["The Round Test."]{
An element is round when turning the ray and then applying the element gives the same ray as applying the element and then turning. For every ray and every angle.
}

@frame{
Step 3 of the optics recipe: the special rays. In @Chapter[4] two rays told all. How many now?

@reply{
A Ray2 is four numbers, so four rays: G along @code{x}, G along @code{y}, H along @code{x}, H along @code{y}. And each comes out as four numbers. A column that is not round needs a table of sixteen.
}}

@frame{
And a round one?

@reply{
Trace G and H along @code{x}. The Round Test gives me the other two: they are the same rays a quarter turn on, so they come out a quarter turn on. Four numbers again.
}}

@frame{
The symmetry of the field is the shape of the answer. What was roundness worth?

@reply{
Twelve numbers out of sixteen.
}}

@frame{
Everything you own passes the Round Test. Tomorrow you build something that fails it, on purpose and by name.
}

@exercises{
@ex{23.1} @emph{In your mind, then check.} Where is @code{(drift 4 (ray2 1 0 -1/4 1/2))}? This ray reaches @code{x} = 0. Is it on the axis there? Design @code{crossing2}, which consumes a Ray2 and produces the distance it must fly to reach the axis, or @code{#f} if it never does. A ray that passes the axis without meeting it is called @emph{skew}. @Chapter[1] had none. Why not?

@ex{23.2} State as a @code{check-expect} with a symbolic angle that turning a ray through @code{t} and then through minus @code{t} gives the ray back. Then show that four quarter turns do nothing, and that two quarter turns are @code{(* -1 r)}.

@ex{23.3} A piece of a glass cylinder focuses along @code{x} and leaves @code{y} alone. Design @code{cylinder}, which consumes a power and a Ray2. Show that it fails the Round Test for a quarter turn: print both sides for the ray @code{(ray2 'x 'y 0 0)} and say where they differ.

@ex{23.4} Trace the four special rays through @code{TOY} and write its table of sixteen numbers. How many of the sixteen are zero? How many different numbers are there among the rest?
}
