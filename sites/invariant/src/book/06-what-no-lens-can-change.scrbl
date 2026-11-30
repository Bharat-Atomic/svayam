#lang little-opticist/book
@chapter[6]{What No Lens Can Change}

@lede{One number that every column agrees on, and what it forbids.}

@frame{
Twice now you have seen heights multiplied by some number and slopes by one over it. I promised you would prove it. Here is a quantity to compute, for @code{TOY} and for @code{TWO}: @code{g} times @code{dh}, minus @code{h} times @code{dg}.

@reply{
For @code{TOY} the table is −2, 0 over −1/2, −1/2. So (−2)·(−1/2) − 0·(−1/2), which is 1.

For @code{TWO} it is 1/6, 0 over 2, 6. So (1/6)·6 − 0·2. Also 1.
}}

@frame{
Along one diagonal of the table, multiply; along the other, multiply; subtract. That quantity has a name, the @emph{determinant}, and @code{sicm} knows it.

@reply{
@repl|{
> (determinant (stack->transfer TOY))
1
> (determinant (stack->transfer TWO))
1
}|

One, both times. With two different microscopes.
}}

@frame{
Coincidence?

@reply{
I have learned not to say so. Let me try the smallest columns there are: one gap, one lens. And let me not choose their sizes.

@repl|{
> (stack->transfer (list (make-gap 'd)))
(matrix-by-rows (list 1 d) (list 0 1))
> (determinant (stack->transfer (list (make-gap 'd))))
1
> (stack->transfer (list (make-thin 'p)))
(matrix-by-rows (list 1 0) (list (* -1 p) 1))
> (determinant (stack->transfer (list (make-thin 'p))))
1
}|

For the gap: 1·1 − d·0. For the lens: 1·1 − 0·(−p). Each kind of module has determinant 1 by itself, whatever its length or power.
}}

@frame{
So the single modules are settled. What is left to understand?

@reply{
What happens to the determinant when one column follows another.
}}

@frame{
Then first: what is the Transfer of one column followed by another? Suppose @code{t1} sums up the first and @code{t2} the second. Where does G end up?

@reply{
The first column sends G to the ray @code{(make-ray g1 dg1)}: the left-hand column of the table @code{t1}. That ray then goes through the second column, and @code{t2} knows what the second column does to any ray. The same for H, with the right-hand column of @code{t1}.

@scheme|{
; then : Transfer Transfer -> Transfer
; the transfer of the column summed up by t1,
; followed by the column summed up by t2
(check-expect
 (then (stack->transfer TOY) (stack->transfer TWO))
 (stack->transfer (append TOY TWO)))
(define (then t1 t2)
  (let ((g (apply-transfer
            t2 (make-ray (transfer-g t1)
                         (transfer-dg t1))))
        (h (apply-transfer
            t2 (make-ray (transfer-h t1)
                         (transfer-dh t1)))))
    (make-transfer (ray-x g) (ray-x h)
                   (ray-s g) (ray-s h))))
}|
}}

@frame{
In @Chapter[5] the system's @code{*} turned out to be your @code{apply-transfer}. Try multiplying two Transfers.

@reply{
@repl|{
> (then (stack->transfer TOY) (stack->transfer TWO))
(matrix-by-rows (list -1/3 0) (list -7 -3))
> (* (stack->transfer TOY) (stack->transfer TWO))
(matrix-by-rows (list -1/3 0) (list -13/12 -3))
> (* (stack->transfer TWO) (stack->transfer TOY))
(matrix-by-rows (list -1/3 0) (list -7 -3))
}|

The first product is close, but its bottom-left number is wrong. It is @code{then} only when I write the @emph{second} column on the left.
}}

@frame{
Why would anyone want that order?

@reply{
Because of how it is used. @code{(* t2 (* t1 ray))}: the Transfer nearest the ray acts first. It is the nested parentheses of @Chapter[3] all over again, read from the inside.

@scheme|{
(check-expect
 (* (stack->transfer TWO) (stack->transfer TOY))
 (then (stack->transfer TOY) (stack->transfer TWO)))
}|
}}

@frame{
So the order matters for Transfers, as it did for columns. Now the question you asked: what does @code{then} do to determinants? Try numbers first.

@reply{
@repl|{
> (determinant (make-transfer 2 3 5 7))
-1
> (determinant (make-transfer 1/2 4 -1 9))
17/2
> (determinant (then (make-transfer 2 3 5 7)
                     (make-transfer 1/2 4 -1 9)))
-17/2
}|

Minus one times seventeen halves is minus seventeen halves. The determinants @emph{multiplied}.
}}

@frame{
For those two tables. The First Commandment.

@reply{
Two tables of unchosen numbers: eight symbols.

@scheme|{
(define T1 (make-transfer 'a 'b 'c 'd))
(define T2 (make-transfer 'e 'f 'g 'h))

(check-expect (determinant (then T1 T2))
              (* (determinant T1) (determinant T2)))
}|

It passes. For every pair of tables there is.
}}

@frame{
If you multiply that out with pencil and paper, eight terms appear, four of them cancel in pairs, and the four that are left are the product of the two determinants. Do it once in your life; it is exercise 6.1. The machine has just done it for you.

Now put the pieces together.

@reply{
Every single module has determinant 1. Following one column by another multiplies the determinants. A column is one module after another. One times one times one…

Every column of gaps and thin lenses has determinant exactly 1. However many modules, whatever their sizes.
}}

@frame{
Try a column with five unchosen parts.

@reply{
@scheme|{
(check-expect
 (determinant
  (stack->transfer
   (list (make-gap 'a) (make-thin 'p) (make-gap 'b)
         (make-thin 'q) (make-gap 'c))))
 1)
}|

@repl|{
> (transfer-h
   (stack->transfer
    (list (make-gap 'a) (make-thin 'p) (make-gap 'b)
          (make-thin 'q) (make-gap 'c))))
(+ (* a b c p q) (* -1 a b p) (* -1 a c p)
   (* -1 a c q) (* -1 b c q) a b c)
}|

The four numbers in that table are each a tangle like this one. And the determinant of the whole tangle is 1.
}}

@law["The Law of the Determinant."]{
For every column, g times dh minus h times dg is exactly 1.
}

@frame{
Now prove your promise from @Chapter[2].

@reply{
At an image, @code{h} is 0. So the law says @code{g·dh − 0 = 1}. So @code{dh} is @code{1/g}.

The slopes are multiplied by one over the magnification. Always. In every column that will ever be built out of gaps and thin lenses.
}}

@frame{
Say it as a designer would hear it.

@reply{
If I build a column that makes the image of the source a hundred times smaller, the electrons arrive at angles a hundred times steeper. No arrangement of lenses can make a spot both smaller and gentler.
}}

@frame{
That is called the Lagrange–Helmholtz relation, and it is the first thing a column designer runs into. Notice how you found it. You did not solve a problem about one microscope. You found a quantity that no module can change, and so no microscope can.

@reply{
In HtDP, when I wrote a function with an accumulator, I had to write down what stayed true about it at every step. An accumulator invariant.
}}

@frame{
The ray is the accumulator. The Transfer is what has been accumulated. And this is its invariant: a thing that stays true however long the fold runs.
}

@law["The Third Commandment."]{
Name the invariant before you compute. What nothing can change tells you more than what something happens to do.
}

@frame{
Which was more work in these last three chapters: the programs, or the thinking?

@reply{
The programs were selectors and some multiplication. The thinking was noticing that nothing was squared.
}}

@snack{This is a good place to stop for the evening.}

@exercises{
@ex{6.1} With pencil and paper, write out the four numbers of @code{(then T1 T2)} in terms of the eight symbols, and show that its determinant is the product of the two determinants. Then ask the machine for @code{(then T1 T2)} and compare with your four.

@ex{6.2} @emph{In your mind.} A column has magnification −1/20. An electron leaves the source at a slope of 1/1000. At what slope does it arrive? If an aperture in front of the target only admits slopes up to 1/100, what is the steepest slope at the source that gets through?

@ex{6.3} The telescope of exercise 3.2 does not form an image, so @code{h} is not 0. What does the Law of the Determinant say about it instead? (Look at which of its four numbers @emph{is} 0.)

@ex{6.4} Could a column ever have a Transfer with @code{g} = 2, @code{h} = 0, @code{dg} = 0, @code{dh} = 2: twice as big, and twice as steep? Could it have @code{g} = 2, @code{h} = 0, @code{dg} = 5, @code{dh} = 1/2?
}
