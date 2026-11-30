#lang little-opticist/book
@interlude[#:tag "the-endless-column"]{The Endless Column}

@lede{A gap and a lens, and then the same again, for ever. One cell says what becomes of the ray.}

@frame{
A @emph{cell} is a gap followed by a thin lens. Build one, and compile it.

@reply{
@scheme|{
; forever-cell : Number Number -> ModuleStack
; a gap of length d, then a thin lens of power p
(check-expect (forever-cell 1 1/2)
              (list (make-gap 1) (make-thin 1/2)))
(define (forever-cell d p)
  (list (make-gap d) (make-thin p)))

(define GENTLE (stack->transfer (forever-cell 1 1/2)))

(check-expect GENTLE (make-transfer 1 1 -1/2 1/2))
(check-expect (determinant GENTLE) 1)
}|
}}

@frame{
Now the same cell again, and again. Design @code{cells}: the Transfer of @code{n} of them. What kind of data is @code{n}?

@reply{
A natural number: 0, or one more than a natural number. No cells leave G and H as they are: 1 and 0 on top, 0 and 1 below. And @code{n} cells are one cell, @code{then} the other @code{n − 1}.

@scheme|{
; cells : N Transfer -> Transfer
; sums up n copies, end to end, of the column that
; t sums up
(check-expect (cells 0 GENTLE) (make-transfer 1 0 0 1))
(check-expect (cells 2 GENTLE) (then GENTLE GENTLE))
(define (cells n t)
  (cond
    ((= n 0) (make-transfer 1 0 0 1))
    (else (then t (cells (- n 1) t)))))
}|
}}

@frame{
The column I want has no last cell. Make me the list of the rays in it: after no cells, after one, after two, and so on.

@reply{
I cannot. A list is @code{'()} or a @code{cons}, and whatever I build stops.
}}

@frame{
What will you ever ask of that list?

@reply{
Its item number @code{n}, for some @code{n} I name. A function of @code{n} answers that.

@scheme|{
; A [Forever X] is a function: N -> X
; interpretation an endless list of X, given by the
; rule for its item number n, counted from 0.

; forever : Transfer Ray -> [Forever Ray]
; the ray r after n of the cells that t sums up
(check-expect ((forever GENTLE (make-ray 1 0)) 0)
              (make-ray 1 0))
(check-expect ((forever GENTLE (make-ray 1 0)) 2)
              (make-ray 1/2 -3/4))
(define ((forever t r) n)
  (apply-transfer (cells n t) r))
}|
}}

@frame{
Some languages build an endless list by promising each item and computing it when asked. Did you need that?

@reply{
No. A function already waits to be asked.
}}

@frame{
A level ray at height 1 enters. Where is it after 1, 10, 100 and 1000 cells? A journey: inexact numbers.

@reply{
@repl|{
> (map (forever GENTLE (make-ray 1. 0))
       (list 1 10 100 1000))
(list
 (up 1.0 -0.5)
 (up 0.8925... -0.6123...)
 (up -1.0062... 0.0126...)
 (up 1.0491... -0.1263...))
}|

After a thousand lenses it is about as far from the axis as when it started. It wanders, and it stays.
}}

@frame{
Now make the lens ten times as strong: power 5. Before you run it: what becomes of the ray?

@reply{
A stronger lens holds the beam closer to the axis. It stays, and it stays smaller.

@scheme|{
(define STRONG (stack->transfer (forever-cell 1 5)))
}|

@repl|{
> (map (forever STRONG (make-ray 1. 0))
       (list 1 10 100 1000))
(list
 (up 1.0 -5.0)
 (up -9349.0 33825.0)
 (up -3.877...e+41 1.402...e+42)
 (up -inf.0 +inf.0))
}|

I was wrong. After ten cells it is nine thousand units out. After a thousand the machine has run out of numbers.
}}

@frame{
Which step of the recipe comes before running?

@reply{
The examples, by hand. Gap: @code{(up 1 0)}. Lens of power 5: @code{(up 1 -5)}. Gap: @code{(up -4 -5)}. Lens: @code{(up -4 15)}. One more gap puts it at 11. Each lens throws it across the axis, further out than it came. Two cells by hand would have told me, and I asked for a thousand by machine.
}}

@frame{
One cell holds a ray and the other throws it out. Add the two corners of the table that lie on the diagonal from @code{g} to @code{dh}, and halve.

@reply{
@scheme|{
; half-corner-sum : Transfer -> Number
; half of g plus dh
(check-expect (half-corner-sum GENTLE) 3/4)
(check-expect (half-corner-sum STRONG) -3/2)
(define (half-corner-sum t)
  (/ (+ (transfer-g t) (transfer-dh t)) 2))
}|
}}

@frame{
@Chapter[8]. The uniform lens of stiffness 1 and length @code{len}: what is its half corner sum? And that of @code{n} such lenses, end to end?

@reply{
Its @code{g} and its @code{dh} are both @code{(cos len)}, so @code{(cos len)}. And @code{n} of them are one lens of length @code{n} times @code{len}: @code{(cos (* n len))}. A cosine, so between −1 and 1 however many there are.
}}

@frame{
@code{(acos c)} is the length between 0 and π whose cosine is @code{c}. Which length of uniform lens has the 3/4 of @code{GENTLE}?

@reply{
@scheme|{
; forever-angle : Transfer -> Number
; the length of uniform lens of stiffness 1 with the
; half corner sum of t
; assume: that half corner sum is between -1 and 1
(check-within (forever-angle GENTLE) .7227 1e-4)
(define (forever-angle t)
  (acos (half-corner-sum t)))
}|
}}

@frame{
@code{GENTLE} is not that lens. The two tables share one number. Here is a theorem about every table whose determinant is 1: if two of them share that number once, their repetitions share it for ever. Test it.

@reply{
@scheme|{
(check-within (half-corner-sum (cells 3 GENTLE))
              (cos (* 3 (forever-angle GENTLE)))
              1e-12)
(check-within (half-corner-sum (cells 50 GENTLE))
              (cos (* 50 (forever-angle GENTLE)))
              1e-9)
}|

They pass. The half corner sums of @code{GENTLE}, repeated, march along a cosine. And @code{STRONG} has −3/2, and nothing has a cosine of −3/2.
}}

@frame{
A cell whose half corner sum lies between −1 and 1 is @emph{stable}. Now do not choose the gap or the power.

@reply{
@scheme|{
(check-expect
 (half-corner-sum
  (stack->transfer (forever-cell 'd 'p)))
 (- 1 (* 1/2 'p 'd)))
}|

One, less half of @code{p} times @code{d}. That lies between −1 and 1 when @code{p} times @code{d} lies between 0 and 4. For @code{GENTLE} the product is 1/2. For @code{STRONG} it is 5. I could have refused @code{STRONG} without running it.
}}

@frame{
“It stays” was a claim about a thousand cells. For ever is longer. Name the invariant: what does one cell leave unchanged?

@reply{
The determinant. But that is a fact about the table, and I need a fact about the ray.
}}

@frame{
Here is a function of the ray. Test whether one cell changes it.

@scheme|{
; forever-kept : Number Number -> [Ray -> Number]
; for the cell of gap d and power p: a number that
; a ray has, and that the cell does not change
(check-expect
 ((forever-kept 'd 'p)
  (apply-transfer
   (stack->transfer (forever-cell 'd 'p))
   (make-ray 'x 's)))
 ((forever-kept 'd 'p) (make-ray 'x 's)))
(define ((forever-kept d p) r)
  (+ (* p (square (ray-x r)))
     (* p d (ray-x r) (ray-s r))
     (* d (square (ray-s r)))))
}|

@reply{
It passes with four symbols. Every ray, every gap, every power: one cell leaves that number alone. So two cells do, and a thousand, and all of them.
}}

@frame{
For @code{GENTLE}, how does a number that never changes keep the ray near the axis?

@reply{
It is a sum of two squares.

@scheme|{
(check-expect ((forever-kept 1 1/2) (make-ray 1 0)) 1/2)
(check-expect
 ((forever-kept 1 1/2) (make-ray 'x 's))
 (+ (* 7/16 (square 'x))
    (square (+ 's (* 1/4 'x)))))
}|

Neither square can be negative. So 7/16 of the height squared can never exceed the 1/2 that my ray came in with. Its height stays within the square root of 8/7, which is 1.069, for ever. The largest the machine showed me was 1.049.
}}

@frame{
And @code{STRONG}?

@reply{
@scheme|{
(check-expect
 ((forever-kept 1 5) (make-ray 'x 's))
 (- (square (+ 's (* 5/2 'x)))
    (* 5/4 (square 'x))))
}|

A @emph{difference} of squares. Both may grow as large as they like, so long as they grow together. The number is kept, and it holds nothing in.
}}

@frame{
You have settled a column with no end. How many cells did you run?

@reply{
One, with symbols in it. I never built the endless column. I asked what one cell leaves unchanged.
}}

@frame{
You have made that move before.

@reply{
With @code{Y}. I described one step, and something that stayed the same from step to step did the rest. There it was a function, handed to itself. Here it is a number, handed on unchanged.
}}

@frame{
Keep the move in mind. Near the end of this book it is made once more, and that time on the book.

@reply{
On the book?
}}

@frame{
Finish your tea first.
}

@exercises{
@bold{8x.1} A cell with a gap of 1 and a lens of power 1. Compute its half corner sum and its angle. After how many cells does every ray return to where it began? State your answer as a @code{check-expect} on @code{cells}, with exact numbers. Do the same for power 2 and for power 3.

@bold{8x.2} The edges. Run @code{(forever (stack->transfer (forever-cell 1 4)) (make-ray 1 0))} at 1, 2, 3, 10, 100 and 1000. Does the ray stay? Does it explode? Then the other edge: a cell with no lens at all. What do the two edges have in common?

@bold{8x.3} One slice of the uniform lens is a cell: @code{(slice-lens always-1 0 'w 1)}. Find its half corner sum with the symbol. For which widths @code{w} is the sliced lens stable? Then choose @code{w} = 1/4 and compute the cell's angle. The true lens turns its wave by exactly 1/4 in that length. Which of @Chapter[7]'s errors have you just measured?
}
