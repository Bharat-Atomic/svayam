#lang little-opticist/book
@chapter[26]{The Kick of a Kick}

@lede{Give the hexapoles length, and nothing becomes the one thing no round lens can do.}

@frame{
A real hexapole has length. Which chapter is that?

@reply{
@Chapter[7]. Slices: half a gap, a thin push, half a gap. What stays the same from slice to slice is the strength @emph{per unit length}, so a slice of length @code{h} pushes with @code{k} times @code{h}. The ray is what the slices hand on: an accumulator, as in @code{flow}.

@scheme|{
; thick : Number Number N Ray2 -> Ray2
; the ray after a hexapole of length len and of
; strength k per unit length, cut into n slices
(check-expect (thick 0 'L 3 ANY2) (drift 'L ANY2))
(define (thick k len n r)
  (define h (/ len n))
  ; Ray2 -> Ray2
  ; one slice: half a gap, the push, half a gap
  (define (slice r)
    (drift (/ h 2)
           (push (* k h) (pole 3) (drift (/ h 2) r))))
  ; N Ray2 -> Ray2
  ; accumulator r: the ray with `left` slices to go
  (define (go left r)
    (cond ((= left 0) r)
          (else (go (- left 1) (slice r)))))
  (go n r))
}|

A hexapole switched off is a gap.
}}

@frame{
Now the Law of Two Wrongs, with thick hexapoles. A thin one sat at one plane. A thick one fills a stretch. Rose is firm about where the telescope runs: from the @emph{middle} of the first hexapole to the @emph{middle} of the second.

@reply{
But by the time the ray reaches the telescope it has left the far face. The middle is half a length behind it.
}}

@frame{
What does @code{(drift -1/2 r)} produce?

@reply{
The ray as it was half a unit back, had it flown straight. A gap of negative length. It does not move the electron. It moves the plane at which I describe it.
}}

@frame{
Then write the corrector.

@reply{
Through the first hexapole. Back half a length, to its middle. Flip. Back half a length again, so that the second hexapole's middle is where the flip left off. Through the second, and back to its middle.

@scheme|{
; corrector : Number Number N Ray2 -> Ray2
; r is a ray at the front face of the first of
; two hexapoles (length len, strength k per unit
; length, n slices each) whose middles a
; telescope of magnification -1 images on each
; other; the result is that ray, referred to
; the middle of the second
(check-expect (corrector 'k 'L 1 (ray2 'x 'y 0 0))
              (flip (ray2 'x 'y 0 0)))
(define (corrector k len n r)
  (let* ((back (- (/ len 2)))
         (a (drift back (thick k len n r)))
         (b (drift back (flip a)))
         (c (drift back (thick k len n b))))
    c))
}|

With one slice each, the answer is the flip and nothing more. Two long wrongs make nothing.
}}

@frame{
One slice is a thin hexapole at its own middle. Two slices.

@reply{
@repl|{
> (ref (ray-s (corrector 'k 'L 2 (ray2 'x 0 0 0))) 0)
(+
 ...
 (* 1/16 (expt L 7) (expt k 4) (expt x 5))
 (* -1/2 (expt L 3) (expt k 2) (expt x 3)))
}|

Thirteen terms, and I have cut eleven. It is not nothing! The lowest term is minus a half, times @code{k} squared, times @code{L} cubed, times the @emph{cube} of the height.
}}

@frame{
You want one number out of thirteen terms: what multiplies the cube. In @Chapter[20] you measured a coefficient with @code{D}.

@reply{
The slope of the cube is three squares. The slope of that is six times the thing. The slope of that is 6. So the slope of the slope of the slope at 0, over 6, is the number on the cube.

@scheme|{
; cubic-part : [Number -> Number] -> Number
; the number that multiplies the cube in f near 0
(check-expect (cubic-part cube) 1)
(check-expect
 (cubic-part
  (lambda (x) (+ (* 5 x) (* 7 (cube x)) (expt x 5))))
 7)
(define (cubic-part f)
  (/ ((D (D (D f))) 0) 6))

; corrector-c : Number Number N -> Number
; the cubic part of the slope with which a level
; ray leaves a corrector, per cube of the height
; at which it went in
(check-expect (corrector-c 'k 'L 2)
              (* -1/2 (square 'k) (cube 'L)))
(define (corrector-c k len n)
  (cubic-part
   (lambda (x)
     (ref (ray-s (corrector k len n (ray2 x 0 0 0)))
          0))))
}|
}}

@frame{
Unit strength, unit length. Double the slices, and keep the numbers exact.

@reply{
@repl|{
> (map (lambda (n) (corrector-c 1 1 n)) (list 1 2 4 8))
(list 0 -1/2 -5/8 -21/32)
}|
}}

@frame{
The Fifth Commandment. Before sixteen slices: what must it be?

@reply{
The push sits at the middle of each slice, as in @Chapter[7], so the order is 2: each doubling should quarter the step. The steps were 1/2, then 1/8, then 1/32. They quarter. The next is 1/128. So: minus 85/128.

@repl|{
> (corrector-c 1 1 16)
-85/128
}|
}}

@frame{
And if it goes on that way for ever?

@reply{
The steps still to come add up to a third of the last one. A third of 1/128 is 1/384. And 85/128 is 255/384. One more makes 256/384.

Two thirds. Exactly.

@scheme|{
(check-expect
 (map (lambda (n) (corrector-c 1 1 n))
      (list 1 2 3 4 8 16))
 (map (lambda (n) (* -2/3 (- 1 (/ 1 (square n)))))
      (list 1 2 3 4 8 16)))
}|
}}

@frame{
Rose's textbook reaches that number with integrals. In his letters it is minus 6, times the square of his strength, times the cube of the length, and his strength is a third of our @code{k}.

@reply{
Six ninths. His integral and my slices agree on two thirds.
}}

@frame{
Now the sign. The ray went in at height @code{x}, above the axis. Where is it, and which way does the cubic part send it?

@reply{
After the flip it is at −@code{x}, below the axis. Its slope is negative. Below and sinking: @emph{away} from the axis, and growing as the cube of the height. A round lens's error pushed outer rays @emph{toward} the axis: @code{(push c round4 r)} with @code{c} positive. This has the other sign. Is it round? I have only tried rays on the @code{x} axis.
}}

@frame{
Then try one on neither axis, against @code{round4} itself.

@reply{
@scheme|{
(check-within
 (corrector 1. 1. 64 (ray2 .006 .008 0 0))
 (push -2/3 round4 (flip (ray2 .006 .008 0 0)))
 1e-9)
}|

It passes. To a gentle ray, two long hexapoles and a telescope are a flip and a push down @code{round4}, with strength @emph{minus} two thirds.

@code{round4}. The landscape the shop cannot make!
}}

@law["The Law of the Kick of a Kick."]{
Two hexapoles of length L and strength k per unit length, the middle of one imaged on the middle of the other with magnification −1, give a gentle ray a half turn and a round cubic push away from the axis, of strength two thirds of k squared times L cubed.
}

@frame{
One slice gave nothing and two gave a half. What can two slices do that one cannot?

@reply{
In two, the first push changes the slope, the gap turns that into a change of height, and the second push acts on a ray the first has moved. The extra is @code{k} times what @code{k} did. The kick of a kick.
}}

@frame{
Why does the telescope not cancel that as well?

@reply{
The plain push is a square: the same at @code{x} and at −@code{x}. That is what the pair cancels. The kick of a kick is a cube, and a cube reverses with @code{x}, as everything a lens does. The two hexapoles add: a third each. And @code{k} is squared, so the push is outward whichever way the current runs. A round lens uses its field twice and can only focus. This uses its field twice and can only do the opposite.
}}

@frame{
Now use it. A round lens with its error is a thin lens followed by a push down @code{round4}. @Chapter[21]'s Objective is data. This is a function.

@reply{
@scheme|{
; objective : Number Number Ray2 -> Ray2
; the ray after a thin lens of power p that has
; a round cubic error of strength c
(check-expect (objective 'p 0 ANY2) (kick 'p ANY2))
(define (objective p c r)
  (push c round4 (kick p r)))

; k-for : Number Number -> Number
; the strength per unit length at which two
; hexapoles of length len cancel a round cubic
; error of strength c
(check-expect (k-for 2/3 1) 1)
(define (k-for c len)
  (sqrt (/ (* 3/2 c) (cube len))))

; off-axis : Across -> Number
; the distance of a point from the axis
(check-expect (off-axis (up 3 4)) 5)
(define (off-axis a)
  (sqrt (+ (square (ref a 0)) (square (ref a 1)))))

; lands : Number Ray2 -> Across
; where a level ray lands, 1 beyond an objective
; of power 1 and error 1, after a corrector of
; length 1 and strength k in 64 slices
(define (lands k r)
  (ray-x
   (drift 1 (objective 1 1 (corrector k 1. 64 r)))))

; widest : Number Number -> Number
; the greatest distance from the axis at which
; any of twelve level rays lands, sent in round
; a ring of radius rr
(define (widest k rr)
  (apply max
         (map (lambda (r) (off-axis (lands k r)))
              (ring rr 12))))
}|

Hexapoles off, then on.

@repl|{
> (map (lambda (rr) (widest 0 rr))
       (list .01 .02 .05 .1))
(list 9.99...e-7 8.00...e-6 0.000125... 0.00100...)
> (map (lambda (rr) (widest (k-for 1 1) rr))
       (list .01 .02 .05 .1))
(list 2.81...e-10 3.15...e-9 1.47...e-7 4.00...e-6)
}|

Switched off: the cube of the ring, as Scherzer requires. Switched on: at the ring of one tenth the spot is 250 times smaller.
}}

@frame{
Scherzer's Law said: cannot be zero, cannot be negative.

@reply{
For a ScherzerLens. This is static, empty and one-way, and it is not round. I broke one assumption, on purpose and by name, and the cube has gone.
}}

@frame{
Has everything gone? Look round the ring of one tenth.

@reply{
@repl|{
> (map (lambda (r) (off-axis (lands (k-for 1 1) r)))
       (ring .1 6))
(list
 4.25...e-7 1.13...e-6 4.25...e-7
 1.13...e-6 4.25...e-7 1.13...e-6)
}|

Not round. Two numbers, said three times: the third of a turn, which is all a hexapole ever promised. And what is left grows faster than a cube: eleven-fold from .01 to .02, where a cube would be eight.
}}

@frame{
Correction is a trade: one large round error for smaller ones of higher order and other shapes. Rose lists what remains: a spherical aberration of the fifth order, a coma of the objective, and whatever the builder's hands introduce. Move a hexapole sideways by @code{e}. What does the beam meet?

@reply{
The same landscape, with its centre at @code{e}.

@scheme|{
; shifted : Potential Number -> Potential
; the landscape V, moved a distance e along x
(check-expect ((shifted bowl 3) (up 3 0)) 0)
(define ((shifted V e) a)
  (V (- a (up e 0))))

(check-expect
 (push 'k (shifted (pole 3) 'e) ANY2)
 (push 'k (pole 3)
       (push (* -2 'k 'e) (pole 2)
             (push (* 'k 'e 'e) (pole 1) ANY2))))
}|

A misplaced hexapole is a hexapole, a quadrupole of strength 2@code{k}@code{e}, and an element of order 1 that pushes every ray alike. Order 3 has leaked down into orders 2 and 1.
}}

@frame{
And a stray quadrupole draws a point out into a line. That is why this took fifty years. Rose: the fields must hold steady to better than one part in ten million, the magnification of −1 cannot be met by machining, and the alignment is done by a computer.

@reply{
So the door marked @emph{round} was open from 1947. What was missing was a way to stand still in it.
}}

@snack{Tea. You have earned the strong kind.}

@exercises{
@ex{26.1} Measure the cubic part along @code{y}: send in @code{(ray2 0 y 0 0)} and take the @code{y} slope, with symbols for @code{k} and @code{L} and two slices. Then send in @code{(ray2 (* 3/5 t) (* 4/5 t) 0 0)} and take both slopes. What do the answers say about the word “round” in the law?

@ex{26.2} Rose warns against running the telescope from face to face. Design @code{face-to-face}, which is @code{corrector} without the three negative gaps. With one slice and symbols, what has survived in the @emph{height}? Tabulate its cubic part for 1, 2, 4 and 8 slices, exactly. What does it close in on, and what is wrong with the sign?

@ex{26.3} The 64 slices of @code{lands} are worth a little less than two thirds. Compute @code{(+ 1 (corrector-c (k-for 1 1) 1 64))}. How much of the spot at the ring of one hundredth is that leftover cube? Divide @code{k} by the root of one less 1/64², tabulate @code{widest} again, and say what power of the ring the remainder follows now.
}
