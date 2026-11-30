#lang little-opticist/book
@chapter[5]{Four Numbers}

@lede{A column, however long, boiled down to a table with two rows and two columns.}

@frame{
Yesterday you found that @code{TOY} is summed up by four numbers. Say again which.

@reply{
Where G ends up: its height and its slope. And where H ends up: its height and its slope.
}}

@frame{
Give them names. The height of G afterwards is @code{g}, and its slope is @code{dg}. The height of H afterwards is @code{h}, and its slope is @code{dh}. Arrange them so that a column of the table belongs to one ray.

@reply{

}}

@grid{
 | G | H
height | @code{g} | @code{h}
slope | @code{dg} | @code{dh}
}

For @code{TOY}, G became @code{(up -2 -1/2)} and H became @code{(up 0 -1/2)}. So the top row is −2 and 0, and the bottom row is −1/2 and −1/2.

@frame{
@code{sicm} has a kind of data for exactly such a table. You build one row by row.

@reply{
@repl|{
> (matrix-by-rows (list -2 0) (list -1/2 -1/2))
(matrix-by-rows (list -2 0) (list -1/2 -1/2))
}|

It is called a @emph{matrix}. I have heard the word and been afraid of it.
}}

@frame{
It is a table of numbers. Give it the same treatment you gave rays: a data definition, a constructor, and selectors with names.

@reply{
To take a number out there is @code{matrix-ref}, with a row and a column, both counted from zero.

@scheme|{
; A Transfer is a matrix with two rows and two
; columns:
;   (matrix-by-rows (list g h) (list dg dh))
; interpretation what a column does to every ray,
; recorded as what it does to two: G arrives at
; height g with slope dg, and H arrives at
; height h with slope dh.

(define (make-transfer g h dg dh)
  (matrix-by-rows (list g h) (list dg dh)))

(define (transfer-g t) (matrix-ref t 0 0))
(define (transfer-h t) (matrix-ref t 0 1))
(define (transfer-dg t) (matrix-ref t 1 0))
(define (transfer-dh t) (matrix-ref t 1 1))

(check-expect (transfer-h (make-transfer 1 2 3 4)) 2)
(check-expect (transfer-dg (make-transfer 1 2 3 4)) 3)
}|
}}

@frame{
Now the function that boils a column down.

@reply{
Trace G, trace H, and put the four numbers in their places.

@scheme|{
; stack->transfer : ModuleStack -> Transfer
; sums up a column by tracing G and H
(check-expect (stack->transfer TOY)
              (make-transfer -2 0 -1/2 -1/2))
(check-expect (stack->transfer TWO)
              (make-transfer 1/6 0 2 6))
(define (stack->transfer ms)
  (let ((g (trace-ray ms G))
        (h (trace-ray ms H)))
    (make-transfer (ray-x g) (ray-x h)
                   (ray-s g) (ray-s h))))
}|
}}

@frame{
What is the Transfer of a single gap of length 5? Of a single lens of power 1/3? Work them out before you ask the machine.

@reply{
A gap of 5: G stays @code{(up 1 0)}, and H becomes @code{(up 5 1)}. So 1 and 5 on top, 0 and 1 below. A lens of 1/3: G becomes @code{(up 1 -1/3)}, and H is on the axis, so it stays @code{(up 0 1)}. So 1 and 0 on top, −1/3 and 1 below.

@scheme|{
(check-expect (stack->transfer (list (make-gap 5)))
              (make-transfer 1 5 0 1))
(check-expect (stack->transfer (list (make-thin 1/3)))
              (make-transfer 1 0 -1/3 1))
}|
}}

@frame{
A Transfer is supposed to say what the column does to @emph{every} ray. How do you get that out of it?

@reply{
By the Law of Two Rays. The ray @code{(make-ray x s)} is @code{x} copies of G and @code{s} copies of H. So it comes out as @code{x} copies of where G went, plus @code{s} copies of where H went.

Its height is @code{g·x + h·s}. Its slope is @code{dg·x + dh·s}.

@scheme|{
; apply-transfer : Transfer Ray -> Ray
; the ray after the column that t sums up
(check-expect
 (apply-transfer (stack->transfer TOY) (make-ray 2 3))
 (trace-ray TOY (make-ray 2 3)))
(check-expect
 (apply-transfer (stack->transfer TWO) (make-ray 'x 's))
 (trace-ray TWO (make-ray 'x 's)))
(define (apply-transfer t r)
  (make-ray (+ (* (transfer-g t) (ray-x r))
               (* (transfer-h t) (ray-s r)))
            (+ (* (transfer-dg t) (ray-x r))
               (* (transfer-dh t) (ray-s r)))))
}|
}}

@frame{
Read your definition aloud, one row at a time.

@reply{
The new height: go along the top row of the table, multiply each number by the matching field of the ray, and add. The new slope: the same with the bottom row.
}}

@frame{
Now ask the machine to multiply the table by the ray, with plain @code{*}.

@reply{
@repl|{
> (* (stack->transfer TOY) (make-ray 2 3))
(up -4 -5/2)
> (apply-transfer (stack->transfer TOY) (make-ray 2 3))
(up -4 -5/2)
}|

The same. The language's @code{*} already does what I just wrote.
}}

@frame{
“Each row, times the tuple, added up” is what mathematicians mean by multiplying a matrix and a tuple. They invented it for exactly this purpose: to apply a rule like the Law of Two Rays. So you may forget the frightening word. A matrix is a table that remembers where G and H went, and multiplying by it is using the Law.

@scheme|{
(check-expect
 (* (stack->transfer TWO) (make-ray 'x 's))
 (apply-transfer (stack->transfer TWO)
                 (make-ray 'x 's)))
}|
}

@frame{
In @Chapter[3] you called the column a program and @code{trace-ray} its interpreter. What is @code{stack->transfer}?

@reply{
A compiler. It runs the program twice, on G and on H, and afterwards any ray costs four multiplications, however long the column was.
}}

@frame{
Now learn to read the compiled column. @code{(stack->transfer TOY)} has −2 and 0 on top. What does it mean that @code{h} is 0?

@reply{
The height that comes out is @code{g·x + h·s}. If @code{h} is 0, the @code{s} drops out: the slope the ray started with does not matter. Every ray from the same point lands at the same height.

That is what an image @emph{is}.
}}

@frame{
And what does @code{g} mean then?

@reply{
A ray that starts at height @code{x} lands at height @code{g·x}. So @code{g} is the magnification: −2 for @code{TOY}, 1/6 for @code{TWO}.
}}

@law["The Law of the Image."]{
A column forms an image where h is zero. There, g is the magnification.
}

@frame{
Make the law into two small functions.

@reply{
@scheme|{
; image? : Transfer -> Boolean
; does the column that t sums up form an image
; at its last plane?
(check-expect (image? (stack->transfer TOY)) #t)
(check-expect
 (image? (stack->transfer (list (make-gap 5)))) #f)
(define (image? t)
  (= (transfer-h t) 0))

; magnification : Transfer -> Number
; assume: (image? t)
(check-expect (magnification (stack->transfer TOY)) -2)
(check-expect (magnification (stack->transfer TWO)) 1/6)
(define (magnification t)
  (transfer-g t))
}|
}}

@frame{
Compile a column whose parts are not chosen: a gap @code{u}, a lens of power @code{p}, a gap @code{v}.

@reply{
@repl|{
> (stack->transfer
   (list (make-gap 'u) (make-thin 'p) (make-gap 'v)))
(matrix-by-rows
 (list (+ 1 (* -1 p v)) (+ (* -1 p u v) u v))
 (list (* -1 p) (+ 1 (* -1 p u))))
}|

The @code{h} in the top right is @code{u + v − p·u·v}. I have seen that before: it is what multiplied @code{s} in @Chapter[2].
}}

@frame{
And the Law of the Image says?

@reply{
An image forms when that is zero. The thin lens formula again, and this time I did not have to notice that every term had an @code{s} in it. The table kept the @code{s} part separate for me.
}}

@frame{
That is what a good data definition does. And the bottom right?

@reply{
@code{dh}: the slope with which H arrives. A ray from the axis with slope @code{s} arrives with slope @code{dh·s}. For @code{TOY} it is −1/2, and for @code{TWO} it is 6.

Each time it is one over the magnification, as in @Chapter[2].
}}

@frame{
Tomorrow you prove it.
}

@exercises{
@ex{5.1} Design @code{focus-gap}. A column does not quite form an image at its last plane: its @code{h} is not 0. @code{focus-gap} consumes its Transfer and produces the length of the extra gap that must follow so that an image forms. (Trace H by hand through the extra gap first.)

@sketch|{
(check-expect
 (focus-gap (stack->transfer
             (list (make-gap 3) (make-thin 1/2))))
 6)
}|

When is there no such gap? Compare exercise 1.1.

@ex{5.2} In the symbolic Transfer of gap, lens, gap, the magnification is @code{1 − p·v}. Use the thin lens formula to show, on paper, that at an image this equals @code{−v/u}. Then check with @code{u} = 3, @code{v} = 6.

@ex{5.3} @emph{In your mind.} A Transfer has @code{dg} equal to 0. What does the column do to level rays? What did exercise 3.2 call such a column?

@ex{5.4} What Transfer does the empty column @code{'()} have? Predict, then ask. What does multiplying by it do to a ray?
}
