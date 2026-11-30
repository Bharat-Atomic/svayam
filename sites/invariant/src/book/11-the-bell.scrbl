#lang little-opticist/book
@chapter[11]{The Bell}

@lede{A lens with no edges, traced by brute force, lands on a suspiciously tidy number.}

@frame{
It is time you knew what is inside an electron lens. A coil of wire, a few hundred turns, wrapped around the column. An iron jacket around the coil, with a narrow slot cut in it facing the axis. When current flows in the coil, a magnetic field leaks out of the slot into the hole down the middle, where the electrons fly.

@reply{
And the field bends the electrons toward the axis, as a @code{thin} does?
}}

@frame{
Not directly, and that is the odd part. Here is the first law of nature I shall ask you to take on trust. @emph{A magnetic field pushes a moving electron sideways: across its motion and across the field, never along its motion.}

@reply{
If the push is never along the motion, the electron can be steered but never sped up or slowed down.
}}

@frame{
You have named an invariant before computing anything: the speed of an electron in a magnetic lens never changes. Keep it; @Chapter[20] needs it. Now: on the axis the field points along the axis. An electron flying exactly along the axis…

@reply{
…moves along the field, so there is no “across”, and no push. It goes straight. Like a ray through the middle of a @code{thin}.
}}

@frame{
An electron off the axis, where the field lines are spreading out of the slot, is pushed @emph{around} the axis. It starts to circle. Once it is circling, it is moving across the main field, and that pushes it @emph{inward}.

@reply{
Two steps. The field makes it circle, and the circling in the field pulls it in. So the field gets used twice.
}}

@frame{
Which is why the stiffness is a square. Here is the second law I ask you to trust. The last chapter of this book says where to find its proof.
}

@law["The Law of the Round Lens, second half."]{
Seen from a turntable that turns about the axis at the right rate, an electron in a round magnetic lens obeys the lens law with stiffness k times k, where k at each z is the field on the axis there, times the electron's charge, over twice its momentum.
}

@frame{


@reply{
A stronger field makes @code{k} bigger and the lens stiffer. A faster electron has more momentum, so @code{k} is smaller, and it is harder to bend. That sounds right. But what is the turntable doing there?
}}

@frame{
The electron circles the axis while it is pulled in. If you watch from a turntable that keeps pace with the circling, all that is left to see is the motion toward and away from the axis. That is our @code{x}. Until @Chapter[14] we shall ride the turntable and not look down.

@reply{
So all I need, to trace a ray, is how the field on the axis varies with @code{z}.
}}

@frame{
In 1941 Walter Glaser proposed a formula for it. The field is strongest at the middle of the slot, and falls away on both sides like this: the peak field, divided by one plus the square of @code{z/a}. The length @code{a} is called the @emph{half-width}.

@reply{
At @code{z = a} that is the peak divided by two. So @code{a} is how far from the middle you must go for the field to fall to half.
}}

@frame{
We shall measure every length in half-widths, so that @code{a} is 1. Then @code{k} at @code{z} is some number divided by @code{(+ 1 (square z))}. Write the number as the square root of @code{q}, and call @code{q} the @emph{strength} of the lens.

@reply{
A function that consumes a strength and produces a function of @code{z}.

@scheme|{
; bell : Number -> [Number -> Number]
; k along the axis of a Glaser lens of strength q,
; centred at 0, with z in half-widths
(check-expect ((bell 4) 0) 2)
(check-expect ((bell 4) 1) 1)
(check-expect ((bell 4) -3) 1/5)
(define (bell q)
  (lambda (z) (/ (sqrt q) (+ 1 (square z)))))
}|
}}

@frame{
You will write that shape, a @code{define} whose body is a @code{lambda}, a great many times. This dialect has a shorthand for it: put the two sets of arguments in the header, nested the way you would call the function. Write the stiffness that way.

@reply{
I call it as @code{((bell-kk 3) 0)}, so the header is @code{((bell-kk q) z)}.

@scheme|{
; bell-kk : Number -> [Number -> Number]
; the stiffness of the same lens: k times k
(check-expect ((bell-kk 3) 0) 3)
(check-expect ((bell-kk 3) 1) 3/4)
(check-expect ((bell-kk 3) -4) 3/289)
(define ((bell-kk q) z)
  (/ q (square (+ 1 (square z)))))
}|

It means exactly what the @code{lambda} form means. And I gave the stiffness its own function, so that it stays exact when @code{q} is 3. The square root of 3 is not a fraction.
}}

@frame{
The Fourth Commandment, anticipated. Why is it called a bell?

@reply{
High in the middle, sloping away on both sides, never quite reaching zero.

Never reaching zero! @code{((bell-kk 3) -4)} is 3/289. Small, but the lens is still there. Where does this lens end?
}}

@frame{
Nowhere. That is the first way in which it is more honest than a @code{thin}. Real fields have no edges. So where shall we put the object?

@reply{
Anywhere, I suppose. The ray starts wherever I start it, and the law takes care of the rest. Far enough out that the lens is weak there.
}}

@frame{
Put it at −4, with strength 3, because a theorem lives there. You will want @code{state-advancer}. What is the knob?

@reply{
The strength.

@scheme|{
; glaser-law : Number -> Law
; the law of a Glaser lens of strength q
(check-expect ((glaser-law 3) (up 1 2 5))
              (up 1 5 -3/2))
(define (glaser-law q)
  (lens-law (bell-kk q)))

; glaser-ray : Number State Number -> State
; the state at the place z of the ray that starts
; as the state y, in a Glaser lens of strength q
(define (glaser-ray q y z)
  (if (= z (state-z y))
      y
      ((state-advancer glaser-law q)
       y (- z (state-z y)) 1e-13)))
}|

@code{state-advancer} wants to know how @emph{far} to go, so I subtract where I am from where I want to be.
}}

@frame{
Let me see the axial ray, from −4, in the lens of strength 3.

@reply{
@scheme|{
; h-traced : Number -> Number
; the height at z of the axial ray from -4,
; in the Glaser lens of strength 3
(define (h-traced z)
  (state-x (glaser-ray 3 (up -4 0 1) z)))

; g-traced : Number -> Number
; the same for the field ray
(define (g-traced z)
  (state-x (glaser-ray 3 (up -4 1 0) z)))
}|

@repl|{
> (map h-traced (list -4 -3 -2 -1 0 1))
(list
 0
 0.99705...
 1.95237...
 2.57247...
 0.97014...
 -2.57247...)
}|

It leaves the axis at slope 1 and at first hardly notices the lens: after one unit it is at .997, where a straight line would be at 1. Then it bends over, and between 0 and 1 it plunges through the axis.
}}

@figure["bell.svg"]{Above: the stiffness of the Glaser lens of strength 3. Below: the axial ray h and the field ray g from an object at −4. Where h returns to the axis, there is the image.}

@frame{
Where H crosses the axis, there is the image. Find the crossing.

@reply{
I can try values.

@repl|{
> (h-traced .2)
0.1997736...
> (h-traced .3)
-0.1997840... 
}|

Positive at .2, negative at .3. This is HtDP's root finder: halve the interval, and keep the half across which the sign changes.

@scheme|{
(define TOL 1e-12)

; find-zero : [Number -> Number] Number Number
;             -> Number
; a place between lo and hi where f crosses zero
; assume: (f lo) and (f hi) have opposite signs
; generative: look at the middle; the crossing is
; in the half whose ends still differ in sign
; termination: the interval halves at every step,
; so it is soon narrower than TOL
(check-within (find-zero sin 3 4) pi 1e-9)
(check-within
 (find-zero (lambda (z) (- (square z) 2)) 1 2)
 (sqrt 2)
 1e-9)
(define (find-zero f lo hi)
  ; Number Number Number -> Number
  ; accumulator flo: the value of f at lo
  (define (go lo flo hi)
    (let ((mid (/ (+ lo hi) 2)))
      (cond
        ((< (- hi lo) TOL) mid)
        (else
         (let ((fmid (f mid)))
           (if (<= (* flo fmid) 0)
               (go lo flo mid)
               (go mid fmid hi)))))))
  (go (exact->inexact lo) (f lo) (exact->inexact hi)))
}|

@repl|{
> (find-zero h-traced 0 1)
0.2499999999995... 
}|

A quarter, to twelve places. And twelve places is all I asked of @code{find-zero}: that is @code{TOL}.
}}

@frame{
And the magnification is the height of G there.

@reply{
@repl|{
> (g-traced 1/4)
-0.249999999999...
> (glaser-ray 3 (up -4 0 1) 1/4)
(up 0.25 ... -3.99999999999...)
}|

The image is at .25. The magnification is −.25. The axial ray arrives with slope −4, and a height I shall call zero.
}}

@frame{
Check the Law of the Determinant.

@reply{
@code{g·dh − h·dg} is (−1/4)·(−4) − 0·something. One. Good. But is the law even supposed to hold here? This is not a column of gaps and thin lenses.
}}

@frame{
Isn't it?

@reply{
I could slice it! @code{slice-lens} takes any stiffness function. Then it @emph{is} a column, and the law holds exactly, however many slices I use. So it holds for the true lens, which the slices close in on.

@scheme|{
(check-expect
 (determinant
  (stack->transfer (slice-lens (bell-kk 3) -4 1/4 8)))
 1)
}|
}}

@frame{
And that is why I had you keep the stiffness exact. Now look at your three numbers again. What do you notice about them?

@reply{
They came out of a professional stepper grinding through a field with no edges. They ought to be ugly. But they are 1/4, −1/4 and −4, as far as I can see.

They are inexact numbers, but they smell like fractions.
}}

@frame{
When an inexact number smells like a fraction, a theorem is hiding nearby. Record what you found, to as many places as you trust, and tomorrow we go looking for it.

@reply{
@scheme|{
(check-within (find-zero h-traced 0 1) 1/4 1e-10)
(check-within (g-traced 1/4) -1/4 1e-10)
(check-within (glaser-ray 3 (up -4 0 1) 1/4)
              (up 1/4 0 -4)
              1e-10)
}|
}}

@frame{
One question before you sleep. Strength 3: is that a lot? For electrons that have been accelerated through ten thousand volts, in a lens whose half-width is two millimetres, it means a peak field of about 0.59 tesla.

@reply{
I do not know what a tesla feels like.
}}

@frame{
A fridge magnet is a hundredth of that at its surface. The magnet in a loudspeaker is about one. So this is a strong lens, as lenses go, but one that people build every day. You will compute that number yourself in @Chapter[21].
}

@exercises{
@ex{11.1} Weaken the lens to strength 3/2, with the object still at −4. Find the image and the magnification. You should get an image at .77786897543 and a magnification of −.30727264603; both numbers are certified by the proof corpus. Do these smell like fractions?

@ex{11.2} Trace H through the lens of strength 3 with slices instead: @code{(slice-lens (bell-kk 3) -4. .25 n)} for @code{n} = 100, 200 and 400. The ray should land at height 0. State the order of the method before you look (the Fifth Commandment), then measure it.

@ex{11.3} @emph{In your mind, then on the machine.} If you raise the strength above 3, does the image move toward the lens or away from it? Use @code{find-zero} on a function of @code{q} to find the strength at which the image falls exactly at the centre of the lens, @code{z} = 0.

@ex{11.4} The level ray G enters from far away: start it at −40 instead of −4, in the lens of strength 3, and find where it first crosses the axis. Move the start to −400. Does the crossing move? What would you call that plane?

@ex{11.5} Look at what you traced. (@code{#:samples 60} asks for sixty points on each curve; every point is a journey.)

@look|{
> (require (only-in plot plot function x-axis))
> (plot
   (list (function h-traced -4 1.5 #:samples 60)
         (function g-traced -4 1.5 #:samples 60
                   #:style 'long-dash)
         (x-axis))
   #:y-min -3 #:y-max 3)
}|
}
