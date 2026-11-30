#lang little-opticist/book
@chapter[25]{Three Corners}

@lede{The hexapole squares. Alone it ruins an image. Twice, it does nothing at all.}

@frame{
Order 3. The special rays: a level ray on the @code{x} axis, one unit out. Then two units out.

@reply{
@repl|{
> (push 1 (pole 3) (ray2 1 0 0 0))
(up (up 1 0) (up -1 0))
> (push 1 (pole 3) (ray2 2 0 0 0))
(up (up 2 0) (up -4 0))
}|

Minus one, and minus four.

I have typed those two answers before.
}}

@frame{
Where?

@reply{
@Chapter[4]. @code{(bad-kick 1 (make-ray 1 0))} was @code{(up 1 -1)}, and at height 2 it was @code{(up 2 -4)}. The lens that lowered the slope by the @emph{square} of the height. You made it up to show what a lens must never do.

@repl|{
> (push 'p (pole 3) (ray2 'x 0 's 0))
(up (up x 0) (up (+ (* -1 p (expt x 2)) s) 0))
}|

On the @code{x} axis the hexapole @emph{is} @code{bad-kick}.
}}

@frame{
I said its name was in @Chapter[19].

@reply{
@Chapter[19] had its family name: aberration. Here is the thing itself, and people build it on purpose?
}}

@frame{
They do. Say what is bad about it, as a test. The Law of Two Rays: the trace of a scaled ray is the scaled trace.

@reply{
@sketch|{
(check-expect
 (push 1 (pole 3) (* 2 (ray2 1 0 0 0)))
 (* 2 (push 1 (pole 3) (ray2 1 0 0 0))))
}|

@sketch|{
FAILED: (push 1 (pole 3) (* 2 (ray2 1 0 0 0)))
  actual:   (up (up 2 0) (up -4 0))
  expected: (up (up 2 0) (up -2 0))
}|

It fails. I doubled the ray and the slope went to four times, not twice.
}}

@frame{
One ray, one scale. Choose neither.

@reply{
@repl|{
> (push 'k (pole 3) (* 'c (ray2 'x 0 0 0)))
(up
 (up (* c x) 0)
 (up (* -1 (expt c 2) k (expt x 2)) 0))
> (* 'c (push 'k (pole 3) (ray2 'x 0 0 0)))
(up (up (* c x) 0) (up (* -1 c k (expt x 2)) 0))
}|

@code{c} squared on one side and @code{c} on the other. They agree when @code{c} is 0 or 1, and for no other scale.
}}

@frame{
The Eighth Commandment.

@reply{
An aberration is a departure from the Law of Two Rays. This element is nothing else. It has no power, no focus, no table of four numbers. G and H tell me nothing about a third ray.
}}

@frame{
Then use a symbol for the whole ray.

@reply{
@repl|{
> (push 'k (pole 3) ANY2)
(up
 (up x y)
 (up
  (+ (* -1 k (expt x 2)) (* k (expt y 2)) sx)
  (+ (* 2 k x y) sy)))
}|

@code{sx} is lowered by @code{k} times @code{x} squared less @code{y} squared. @code{sy} is raised by @code{k} times twice @code{x} @code{y}. Every term is a product of two heights. A ray on the @code{y} axis is pushed along @code{x}: sideways, out of its plane. @Chapter[23] was written for that ray.
}}

@frame{
Step 4: the symmetry of the field is the shape of the answer. Walk round the axis and count.

@reply{
Six poles: hill, valley, hill, valley, hill, valley. A third of a turn carries a hill onto the next hill. So the Round Test should pass for a third of a turn. The sine of a third of a turn is not a fraction, so @code{check-within}.

@scheme|{
(define THIRD (* 2/3 pi))

(check-within
 (turn THIRD (push 1 (pole 3) (ray2 1 2 3 4)))
 (push 1 (pole 3) (turn THIRD (ray2 1 2 3 4)))
 1e-12)
}|

It passes.
}}

@frame{
And a half turn? Send in the level ray at −1.

@reply{
@repl|{
> (push 1 (pole 3) (ray2 -1 0 0 0))
(up (up -1 0) (up -1 0))
}|

The ray at 1 was pushed down, toward the axis. The ray at −1 is pushed down too: away from it. A lens pushes rays a half turn apart opposite ways. The hexapole pushes them the same way. A half turn carries hill onto valley.
}}

@frame{
Give the half turn a name. You will want it.

@reply{
@scheme|{
; flip : Ray2 -> Ray2
; the ray, turned a half turn about the axis:
; every one of its four numbers reversed
(check-expect (flip (ray2 1 2 3 4)) (ray2 -1 -2 -3 -4))
(check-expect (flip ANY2) (quarter (quarter ANY2)))
(define (flip r) (* -1 r))

(check-expect (flip (push 'k (pole 3) ANY2))
              (push (- 'k) (pole 3) (flip ANY2)))
}|

A half turn makes a hexapole into its opposite, as a quarter turn did to the quadrupole.
}}

@frame{
Keep that last test in view. Now let the hexapole loose on an image. A lens of power 1 brings level rays to a point, 1 beyond it. Press a thin hexapole against the lens, and send in a ring of level rays.

@reply{
A ring is a Beam, from @Chapter[15], and @code{turn} will place the rays.

@scheme|{
; spoiled : Number Ray2 -> Across
; where a ray lands, 1 beyond a lens of power 1
; with a thin hexapole of strength k against it
(check-expect (spoiled 0 (ray2 'x 'y 0 0)) (up 0 0))
(define (spoiled k r)
  (ray-x (drift 1 (kick 1 (push k (pole 3) r)))))

; ring : Number N -> Beam
; n level rays, evenly spaced round a ring of
; radius rr about the axis
(check-expect (car (ring 1/10 6)) (ray2 1/10 0 0 0))
(define (ring rr n)
  (build-list
   n
   (lambda (i)
     (turn (* 2 pi (/ i n)) (ray2 rr 0 0 0)))))
}|

@repl|{
> (map (lambda (r) (spoiled 1 r)) (ring 1/10 6))
(list
 (up -1/100 0)
 (up 0.00499... 0.00866...)
 (up 0.00500... -0.00866...)
 (up -0.01000... ...)
 (up 0.00499... 0.00866...)
 (up 0.00499... -0.00866...))
}|

Six rays went in. Three points came out: the fourth ray lands where the first did, the fifth with the second, the sixth with the third. Rays a half turn apart land together. Three corners of a triangle, where there should have been one point.
}}

@frame{
Each corner is 1/100 from the axis. Compare the disease: a round error of the same strength, at the same ring.

@reply{
@repl|{
> (ray-x
   (drift 1 (kick 1 (push 1 round4 (ray2 1/10 0 0 0)))))
(up -1/1000 0)
}|

A thousandth. The round error goes as the cube of the ring and the hexapole as the square. For a small ring a square is larger than a cube. The cure does ten times the harm of the disease.
}}

@frame{
So one hexapole is worse than none. Now the test you were told to keep in view. Suppose that, between two identical hexapoles, every ray were given a half turn.

@reply{
The second hexapole would meet each ray on the opposite side of the axis, and push it the same way as the first did. But the ray's slope has been reversed in between, so “the same way” is now against the first push.

It would undo it. But I cannot turn a beam half round the axis.
}}

@frame{
You have done so in every chapter since the second. What is the magnification of the toy?

@reply{
−2. Upside down! An image with a negative magnification is the object given a half turn, and resized. I need a magnification of exactly −1, and the slopes reversed as well as the heights.
}}

@frame{
Exercise 3.2 called a pair of lenses with a shared focus a telescope. Take two equal lenses of focal length @code{f}, with @code{f} before, 2@code{f} between, and @code{f} after.

@reply{
@scheme|{
; unit-telescope : Number -> ModuleStack
; two lenses of focal length f: a gap f, a lens,
; a gap 2f, a lens, a gap f
(check-expect (stack-length (unit-telescope 3)) 12)
(define (unit-telescope f)
  (list (make-gap f) (make-thin (/ 1 f))
        (make-gap (* 2 f))
        (make-thin (/ 1 f)) (make-gap f)))

(check-expect (stack->transfer (unit-telescope 'f))
              (make-transfer -1 0 0 -1))
(check-expect (trace-ray (unit-telescope 'f) ANY2)
              (flip ANY2))
}|

Its table is −1, 0, 0, −1, for every @code{f}. On a Ray2 it is @code{flip}, exactly. Four focal lengths of column, to do what @code{(* -1 r)} does in none.
}}

@frame{
On the bench its two lenses are round magnetic ones with opposite currents, so that the turn of @Chapter[14] cancels. Now put a hexapole at each end.

@reply{
@scheme|{
(check-expect
 (push 'k (pole 3)
       (trace-ray (unit-telescope 'f)
                  (push 'k (pole 3) ANY2)))
 (flip ANY2))
(check-expect
 (push 'k (pole 3) (flip (push 'k (pole 3) ANY2)))
 (flip ANY2))
}|

Both pass. Hexapole, telescope, hexapole is the telescope alone. There is no @code{k} left in it!
}}

@frame{
For which strengths, and which rays?

@reply{
Every strength. Every ray. The second hexapole undoes the first, and what is left is the half turn.
}}

@law["The Law of Two Wrongs."]{
Two identical thin hexapoles, with a telescope of magnification −1 between them, are that telescope and nothing more.
}

@frame{
What have you built tonight?

@reply{
Two hexapoles, two lenses and three gaps, which together do what the lenses and gaps do without the hexapoles. Nothing.
}}

@frame{
Are you sure?

@reply{
Exactly nothing. With a @code{check-expect}.
}}

@frame{
Tomorrow the hexapoles get length. A thin hexapole is as much a fiction as a thin lens.

@reply{
And will two long wrongs also make nothing?
}}

@frame{
Sleep on it.
}

@exercises{
@ex{25.1} Move the screen. Land twelve rays of the ring of radius 1/10 a distance 8/10 beyond the lens of @code{spoiled} instead of 1, with @code{k} = 1. List the twelve distances from the axis. Which turn about the axis carries the figure onto itself? How many corners has it?

@ex{25.2} A sixth of a turn carries each hill of the hexapole onto a valley. Show with @code{check-within}, for one ray, that turning a hexapole a sixth of a turn makes it its opposite, in the manner of the test for @code{flip}.

@ex{25.3} Three wrong designs. Predict what each is equal to, then check with symbols. Two identical hexapoles with no telescope between them. Two hexapoles with the telescope, the second with its current reversed. Two identical @emph{quadrupoles} with the telescope. Which orders of pole cancel in identical pairs across a @code{flip}?

@ex{25.4} @emph{In your mind, then check.} Three identical thin hexapoles, with a @code{flip} between the first and second and another between the second and third. What is left?
}
