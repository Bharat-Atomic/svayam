#lang little-opticist/book
@chapter[27]{Four Corners}

@lede{The other road: an element that cannot correct, and a beam reshaped until it can.}

@frame{
Order 4. The special rays, on the @code{x} axis first.

@reply{
@repl|{
> (push 1 (pole 4) (ray2 2 0 0 0))
(up (up 2 0) (up -8 0))
> (push 'o (pole 4) (ray2 'x 0 0 0))
(up (up x 0) (up (* -1 o (expt x 3)) 0))
> (push 'c round4 (ray2 'x 0 0 0))
(up (up x 0) (up (* -1 c (expt x 3)) 0))
}|

A cube. The same cube as @code{round4} gives. On the @code{x} axis the octupole @emph{is} @code{round4}.

But @code{(pole 4)} is legal: its Laplacian is zero, by a test in @Chapter[24]. And its strength may have either sign. Then last night was unnecessary! One octupole of negative strength against the objective, and the cube is gone.
}}

@frame{
You have tested one axis. Try a ray on neither.

@reply{
@repl|{
> (push 1 (pole 4) (ray2 1 1 0 0))
(up (up 1 1) (up 2 2))
> (push 1 round4 (ray2 1 1 0 0))
(up (up 1 1) (up -2 -2))
}|

Opposite. On the diagonal, @code{round4} pushes toward the axis and the octupole pushes away. An octupole of negative strength would cure the error along @code{x} and @code{y}, and make it worse along the diagonals.
}}

@frame{
Count the poles, and say which turns it passes.

@reply{
Eight poles: four hills and four valleys. A quarter turn carries hill to hill. An eighth of a turn carries hill to valley, and should make the octupole its opposite.

@scheme|{
(check-expect (quarter (push 'o (pole 4) ANY2))
              (push 'o (pole 4) (quarter ANY2)))
(check-within
 (turn (/ pi 4) (push 1 (pole 4) (ray2 1 2 3 4)))
 (push -1 (pole 4) (turn (/ pi 4) (ray2 1 2 3 4)))
 1e-12)
}|

Both pass. Four corners where it helps and four where it harms.
}}

@frame{
How much of the octupole is round? You need a definition before a number. What is true of a round landscape, all the way round a ring about the axis?

@reply{
It has one height. A landscape that is not round goes up and down as I walk the ring. Its round part is what is left when the ups and downs are evened out: the average round the ring. And @Chapter[14] adds up a function.

@scheme|{
; ring-mean : Potential -> Number
; the average height of V round the ring of
; radius 1 about the axis
(check-within (ring-mean bowl) 1/2 1e-10)
(check-within (ring-mean round4) 1/4 1e-10)
(define (ring-mean V)
  (/ (definite-integral
       (lambda (t) (V (up (cos t) (sin t))))
       0 (* 2 pi) 1e-12)
     (* 2 pi)))

(check-within (ring-mean (pole 4)) 0 1e-10)
}|

The octupole averages to nothing. Is that all?
}}

@frame{
That is all. The hills and the valleys cancel. It can move the error round the ring and cannot take any away. Your colleagues have that as a theorem, and its name is @code{octupole_alone_cannot_correct}. Now make the measurement a formula. Average @code{x}⁴ round the ring, and @code{x}²@code{y}².

@reply{
@repl|{
> (ring-mean (lambda (a) (expt (ref a 0) 4)))
0.37499999999999994
> (ring-mean
   (lambda (a) (* (square (ref a 0)) (square (ref a 1)))))
0.12500000000000003
}|

They smell like fractions. Three eighths and one eighth. And @code{y}⁴ is @code{x}⁴ a quarter turn on, so three eighths again.
}}

@frame{
And @code{x}² + @code{y}², squared, averages to what?

@reply{
It is 1 everywhere on the ring, so 1. Then the round part of such a quartic, counted in units of that one, is three eighths of the outer two numbers plus an eighth of the middle one.

@scheme|{
; iso : Number Number Number -> Number
; the round part of c40 x^4 + c22 x^2 y^2 + c04 y^4:
; how many times (x^2 + y^2)^2 it holds, on
; average round a ring
(check-expect (iso 1 2 1) 1)
(check-expect (iso 1 -6 1) 0)
(define (iso c40 c22 c04)
  (+ (* 3/8 (+ c40 c04)) (* 1/8 c22)))
}|

1, 2, 1 is @code{x}² + @code{y}² squared, and it holds itself once. 1, −6, 1 is four times @code{(pole 4)}. Nothing.
}}

@frame{
Your colleagues call that formula @code{iso_quartic}. So the octupole offers a beam no round part. Read that sentence for its assumption. Which beam?

@reply{
One that meets the octupole as it will meet the objective: a ray bound for the point @code{x}, @code{y} of the objective crosses the octupole at @code{x}, @code{y}.
}}

@frame{
Who promised that?

@reply{
Nobody. A quadrupole squeezes a beam along @code{x} and spreads it along @code{y}. After one, a ray bound for @code{x}, @code{y} is at @code{a} times @code{x} and @code{b} times @code{y}, for some @code{a} and @code{b} that the quadrupoles set.
}}

@frame{
Then say what landscape such a beam meets.

@reply{
@scheme|{
; stretched : Potential Number Number -> Potential
; the landscape V as it is met by a beam that
; has been stretched a-fold along x and b-fold
; along y
(check-expect ((stretched bowl 2 3) (up 1 1)) 13/2)
(define ((stretched V a b) at)
  (V (up (* a (ref at 0)) (* b (ref at 1)))))
}|

@repl|{
> (* 4 ((stretched (pole 4) 'a 'b) (up 'x 'y)))
(+
 (* (expt a 4) (expt x 4))
 (* -6 (expt a 2) (expt b 2) (expt x 2) (expt y 2))
 (* (expt b 4) (expt y 4)))
}|

The three numbers are @code{a}⁴, −6@code{a}²@code{b}² and @code{b}⁴. No longer 1, −6, 1.
}}

@frame{
Its round part.

@reply{
@repl|{
> (iso (expt 'a 4)
       (* -6 (square 'a) (square 'b))
       (expt 'b 4))
(+
 (* 3/8 (expt a 4))
 (* -3/4 (expt a 2) (expt b 2))
 (* 3/8 (expt b 4)))
}|

Three eighths of @code{a}⁴ − 2@code{a}²@code{b}² + @code{b}⁴. That is a square!

@scheme|{
(check-expect
 (iso (expt 'a 4)
      (* -6 (square 'a) (square 'b))
      (expt 'b 4))
 (* 3/8 (square (- (square 'a) (square 'b)))))
}|

Zero when @code{a} equals @code{b}, which is the round beam and the theorem. Greater than zero for every other beam.
}}

@frame{
Greater than zero. A sum of squares again?

@reply{
One square. But it is multiplied by the octupole's strength, and I choose the sign of that. A stretched beam finds a round part in an octupole, of whichever sign I like.
}}

@law["The Law of the Stretched Beam."]{
An octupole met by a round beam has no round part. Met by a beam stretched a-fold one way and b-fold the other, its round part is three eighths of the square of a² − b², times its strength, and the strength may have either sign.
}

@frame{
One thing should trouble you. @code{(pole 4)} has Laplacian zero. Its round part, for a stretched beam, is a multiple of @code{round4}. And @code{round4} is against the law.

@reply{
@repl|{
> ((laplacian (stretched (pole 4) 2 1)) (up 'x 'y))
(+ (* 36 (expt x 2)) (* -9 (expt y 2)))
}|

Not zero. The octupole obeys the law where it stands. The beam does not meet it as it stands. The law binds the element. It says nothing about the shape in which the beam arrives.
}}

@frame{
That is the whole trick. Be clear which part of it you have built. You have computed what a stretched beam meets. That the image answers in proportion, your colleagues have proved: in a column of quadrupoles and octupoles that forms a sharp image, the round cubic coefficient of the image is a straight line in the octupole's strength. If the line is not level, some strength makes the coefficient zero, and another makes it negative.

@reply{
And the line is level when the octupole finds no round part: when @code{a} equals @code{b}. No quadrupoles, no slope.
}}

@frame{
The stretched octupole is not all round. What else does it hold?

@reply{
Whatever @code{iso} evened out: parts with corners. They average to nothing round the ring and still smear the image.
}}

@frame{
Rose says the least that will do is three octupoles. Two sit where the quadrupoles have drawn the beam out into a line: one line along @code{x}, one along @code{y}. The third sits where the beam is round. Take the lines to be @code{A} long for a beam 1 wide.

@reply{
On the first line @code{a} is @code{A} and @code{b} is 0. On the second, the other way round. Give both the strength @code{o}. Between them they hold @code{o} @code{A}⁴ over 4, times @code{x}⁴ plus @code{y}⁴, and that has four corners in it. The third, where the beam is round, must take out the corners and nothing else.

@scheme|{
(check-expect
 (+ (* 'o ((stretched (pole 4) 'A 0) (up 'x 'y)))
    (* 'o ((stretched (pole 4) 0 'A) (up 'x 'y)))
    (* -1/4 'o (expt 'A 4) ((pole 4) (up 'x 'y))))
 (* 3/4 'o (expt 'A 4) (round4 (up 'x 'y))))
}|

It passes. Three octupoles, each of them legal, and the beam meets @code{round4}: all of it round, with a strength of either sign. The landscape the shop could not make, made of three it can.
}}

@frame{
Two roads, then. On the hexapole road the round part goes as @code{k} squared. On this one?

@reply{
As @code{o} itself. A square has one sign, and last night it was the useful one. A straight line has both.
}}

@frame{
Rose notes that hexapoles ask less of their power supplies than a round lens does, while the quadrupoles of this road must be held extremely steady. Why would that be?

@reply{
A quadrupole is half a lens. If its current drifts, the focus moves. A hexapole's first effect is a square, and the pair cancels that.
}}

@frame{
But this road reaches one thing the other cannot. Scherzer's sum for colour is positive, and Rose adds: unless the column holds an electric quadrupole. Quadrupoles of crossed electric and magnetic fields, set at the line images, can make faster electrons focus sooner.

@reply{
@Chapter[20] ended with a filter that throws electrons away. Here is a cure that keeps them.
}}

@frame{
It is the older road. Scherzer proposed correctors that are not round, and Glaser's book of 1952 records that Seeliger had tried them. Krivanek, Dellby and Lupini made this one work in 1999. Four years earlier Zach and Haider had built a corrector of quadrupoles for a scanning electron microscope: the kind your colleagues study. Their corpus has the theorem under a blunt name.

@reply{
@code{scherzer_fails_without_symmetry}. @Chapter[19] said: cannot be zero, cannot be negative. Tonight both are on the menu.
}}

@frame{
Before you order. In @Chapter[21], at the best angle, the four blurs were .71, .35, .88 and 1.08 nanometres. Which was spherical?

@reply{
The .35. The smallest of the four.

Six evenings, to remove the smallest number on the list?
}}

@frame{
At that angle. How was the angle chosen?

@reply{
With Cs in the budget. Take Cs out and the best angle is another angle. A wider one. And then diffraction falls, and colour rises…

I cannot do that in my head.
}}

@frame{
Nobody can. What does the budget of @Chapter[21] become when its spherical term can be set to nothing, and would your colleagues' column be the better for it? That is @Chapter[28]: The Corrected Probe.

@reply{
@code{probe} consumes an Optics. I shall have to decide what a corrected Optics is.
}}

@frame{
Data first.
}

@snack{Tea, and whatever has four corners.}

@exercises{
@ex{27.1} Compute @code{ring-mean} of @code{(pole n)} for @code{n} from 1 to 6. Then explain all six answers at once, without a sum, using the turn that makes each pole its opposite.

@ex{27.2} Find 3/8 and 1/8 with no sum at all. Call the average of @code{x}⁴ round the ring @code{m} and the average of @code{x}²@code{y}² @code{w}. One fact comes from @code{x}² + @code{y}² squared, which is 1 on the ring. The other comes from the octupole, which an eighth of a turn reverses. Solve for @code{m} and @code{w}.

@ex{27.3} A quadrupole has no round part either. Work out @code{(ring-mean (stretched (pole 2) a b))} from the averages of @code{x}² and of @code{y}², then check with numbers. Which round landscape of @Chapter[24] does a stretched quadrupole hold, and for which beams? @Chapter[24] built this without knowing it. Where?

@ex{27.4} Leave out the third octupole. State with symbols what the two on the lines hold between them, as so much @code{round4} and so much @code{(pole 4)}. Then put a single octupole on one line: what does @code{(iso (expt 'A 4) 0 0)} say is round, and what is wrong with the rest?
}
