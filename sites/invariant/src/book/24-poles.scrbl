#lang little-opticist/book
@chapter[24]{Poles}

@lede{One function for an element that is not round, and a law about which functions can be had.}

@frame{
A thin element that is not round. The state is a Ray2. Step 2: planes and purpose.

@reply{
Thin, so one plane goes in and the same plane comes out. It keeps the height, as @code{kick} did. It changes the two slopes, by amounts that depend on where the ray crosses.
}}

@frame{
Two changes, each depending on @code{x} and @code{y}. Two functions for every element?

@reply{
The Seventh Commandment says one. Write one function for the system and derive its law.
}}

@frame{
One will do. Picture the element as a landscape laid across the column: at each point, a height. That function is the @emph{potential} of the element. The element pushes an electron downhill: it lowers each slope of the ray by its strength times the slope of the landscape in that direction. You know one thin element already. What is its landscape?

@reply{
@code{kick} lowers @code{sx} by @code{p} times @code{x} and @code{sy} by @code{p} times @code{y}. So I want a landscape whose slope along @code{x} is @code{x} and along @code{y} is @code{y}. @Chapter[9]: the slope of a square is twice the thing. Half of @code{x} squared plus half of @code{y} squared. A bowl. And @Chapter[17] gave me @code{partial} for the slope of a function along one slot of a tuple.

@scheme|{
; A Potential is a function: Across -> Number
; interpretation the height, at each point across
; the column, of the landscape of a thin element.

; bowl : Across -> Number
; half the square of the distance from the axis
(check-expect (bowl (up 3 4)) 25/2)
(define (bowl a)
  (/ (+ (square (ref a 0)) (square (ref a 1))) 2))

; push : Number Potential Ray2 -> Ray2
; the ray after a thin element of strength k
; whose potential is V
(check-expect (push 1/2 bowl (ray2 2 0 0 0))
              (ray2 2 0 -1 0))
(check-expect (push 'p bowl ANY2) (kick 'p ANY2))
(define (push k V r)
  (let ((at (ray-x r)))
    (make-ray
     at
     (- (ray-s r)
        (* k (up (((partial 0) V) at)
                 (((partial 1) V) at)))))))
}|

The second example passes with nothing chosen. A thin lens is a push down a bowl.
}}

@law["The Law of the Push."]{
A thin element keeps the height. It lowers the slopes by its strength times the slopes of its potential at that height.
}

@frame{
Now the one law of nature this part of the book asks you to trust. Take a landscape. At a point, find the slope of its slope along @code{x}, and the slope of its slope along @code{y}. Add them. The sum is called the @emph{Laplacian} of the landscape there.

@reply{
@scheme|{
; laplacian : Potential -> Potential
; at each point: the slope of the slope of V along
; x, plus the slope of the slope of V along y
(check-expect ((laplacian bowl) (up 3 4)) 2)
(define ((laplacian V) a)
  (+ (((partial 0) ((partial 0) V)) a)
     (((partial 1) ((partial 1) V)) a)))
}|
}}

@law["The Law of Empty Space."]{
Where nothing changes in time and there is no charge, the potential of a thin element has Laplacian zero at every point.
}

@frame{
Which lines of @Chapter[22] are those? And what does the law say of your bowl?

@reply{
Static and empty. And the bowl's Laplacian is 2, everywhere. My oldest function is against the law!
}}

@frame{
As a push, it is. No thin element in empty space pushes every ray toward the axis. How does a round magnetic lens focus? @Chapter[11].

@reply{
Not by pushing inward. It pushes the electron around the axis, and the circling in the field pulls it in. The field is used twice, and we watched from a turntable. @code{kick} is what that looks like from the turntable. It was never a push down a landscape.
}}

@frame{
So nothing you build tonight is a round lens. One more landscape that is against the law. Suppose a shop sold thin elements to order. What would you order to cure spherical aberration?

@reply{
A round landscape whose push grows as the cube of the distance from the axis, like the miss in @Chapter[19], with a strength of whichever sign cancels. The slope of a fourth power is a cube.

@scheme|{
; round4 : Across -> Number
; a quarter of the fourth power of the distance
; from the axis
(check-expect (round4 (up 3 4)) 625/4)
(check-expect (push 1 round4 (ray2 2 0 0 0))
              (ray2 2 0 -8 0))
(check-expect ((laplacian round4) (up 'x 'y))
              (* 4 (+ (square 'x) (square 'y))))
(define (round4 a)
  (square (bowl a)))
}|

At height 2 it lowers the slope by 8: the cube. But its Laplacian is four times the square of the distance. Zero on the axis and nowhere else. The shop cannot make it.
}}

@frame{
That is Scherzer's theorem, seen from the side. Keep @code{round4}. The rest of this part of the book is a search for it, made out of things the shop can make. Now mend the bowl.

@reply{
Its Laplacian is 1 from the @code{x} half and 1 from the @code{y} half. Subtract the @code{y} half instead of adding it: 1 less 1. Half of @code{x} squared minus half of @code{y} squared. A saddle.
}}

@frame{
And a legal landscape that goes as the cube?

@reply{
A third of @code{x} cubed has slope of slope twice @code{x}. I need minus twice @code{x} from the @code{y} direction, and @code{x} times @code{y} squared has that with the sign turned. A third of @code{x} cubed, minus @code{x} times @code{y} squared.
}}

@frame{
And one that goes as the seventh power?

@reply{
I refuse to guess a seventh power by hand.
}}

@frame{
Then build the machine that guesses. @Chapter[23] turned an Across: @code{x} of @code{(up (cos t) (sin t))} plus @code{y} of the same thing a quarter turn on. Put any Across @code{(up a b)} where the cosine and sine were.

@reply{
@code{x} of @code{(up a b)} plus @code{y} of @code{(up (- b) a)}. That is a rule for multiplying one Across by another, as if each were a single number.
}}

@frame{
Multiply @code{(up x y)} by itself, @code{n} times over. @code{n} is a natural number, so you know the template.

@reply{
Two clauses. Multiplied by itself no times, it is the Across that changes nothing when I multiply by it: @code{(up 1 0)}. Otherwise, @code{(up x y)} times the answer for one fewer.

@scheme|{
; w-power : Number Number N -> Across
; (up x y) multiplied by itself n times, where
; (up a b) times (up x y) is
; (up (- (* a x) (* b y)) (+ (* b x) (* a y)))
(check-expect (w-power 3 4 0) (up 1 0))
(check-expect (w-power 3 4 1) (up 3 4))
(check-expect (w-power 3 4 2) (up -7 24))
(check-expect (w-power 0 1 2) (up -1 0))
(define (w-power x y n)
  (cond ((= n 0) (up 1 0))
        (else
         (let ((w (w-power x y (- n 1))))
           (up (- (* x (ref w 0)) (* y (ref w 1)))
               (+ (* x (ref w 1)) (* y (ref w 0))))))))
}|

@repl|{
> (w-power 'x 'y 2)
(up (+ (expt x 2) (* -1 (expt y 2))) (* 2 x y))
> (w-power 'x 'y 3)
(up
 (+ (expt x 3) (* -3 x (expt y 2)))
 (+ (* 3 (expt x 2) y) (* -1 (expt y 3))))
}|

The first number of the square is twice my saddle. The first number of the cube is three times my cubic. The machine guesses what I guessed!
}}

@frame{
Then the first number of the @code{n}th power, over @code{n}, is your landscape of order @code{n}.

@reply{
@scheme|{
; pole : N -> Potential
; the potential of a pole-lens of order n: the
; first number of (up x y) to the power n, over n
; assume: n is at least 1
(check-expect ((pole 2) (up 'x 'y))
              (/ (- (square 'x) (square 'y)) 2))
(define ((pole n) a)
  (/ (ref (w-power (ref a 0) (ref a 1) n) 0) n))

(check-expect ((laplacian (pole 2)) (up 'x 'y)) 0)
(check-expect ((laplacian (pole 3)) (up 'x 'y)) 0)
(check-expect ((laplacian (pole 4)) (up 'x 'y)) 0)
(check-expect ((laplacian (pole 7)) (up 'x 'y)) 0)
}|

@repl|{
> ((pole 7) (up 'x 'y))
(+
 (* 1/7 (expt x 7))
 (* -3 (expt x 5) (expt y 2))
 (* 5 (expt x 3) (expt y 4))
 (* -1 x (expt y 6)))
}|

Orders 2, 3, 4 and 7 obey the Law of Empty Space at every point. And there is the seventh power I refused to guess.
}}

@frame{
Order 2. Walk once round the axis at distance 1 and read the landscape.

@reply{
@repl|{
> (map (pole 2)
       (list (up 1 0) (up 0 1) (up -1 0) (up 0 -1)))
(list 1/2 -1/2 1/2 -1/2)
}|

Hill, valley, hill, valley.
}}

@frame{
Four poles: a @emph{quadrupole}. Order 3 has six and is a hexapole. Order 4 has eight and is an octupole. What does the quadrupole do to a ray?

@reply{
@repl|{
> (push 'p (pole 2) ANY2)
(up (up x y) (up (+ (* -1 p x) sx) (+ (* p y) sy)))
}|

Along @code{x} it lowers the slope by @code{p} times @code{x}, like a lens. Along @code{y} it @emph{raises} the slope by @code{p} times @code{y}. It focuses one direction and spreads the other.
}}

@frame{
The Round Test, with a quarter turn.

@reply{
A quarter turn carries a hill onto a valley. It should fail, and turn the quadrupole into its opposite.

@scheme|{
(check-expect
 (quarter (push 'p (pole 2) ANY2))
 (push (- 'p) (pole 2) (quarter ANY2)))
(check-expect
 (quarter (quarter (push 'p (pole 2) ANY2)))
 (push 'p (pole 2) (quarter (quarter ANY2))))
}|

A quarter turn reverses it. A half turn changes nothing. The quadrupole is not round. It is half-round.
}}

@frame{
Where do level rays go after it?

@reply{
@repl|{
> (drift (/ 1 'p) (push 'p (pole 2) (ray2 'x 'y 0 0)))
(up (up 0 (* 2 y)) (up (* -1 p x) (* p y)))
}|

At the distance 1/@code{p}, every @code{x} is 0 and every @code{y} has doubled. A round beam goes in. A line comes out, twice as long as the beam was wide.
}}

@frame{
A line focus. Half a lens. Follow one quadrupole with its opposite, a distance @code{d} on.

@reply{
@repl|{
> (push (- 'p) (pole 2)
        (drift 'd (push 'p (pole 2) (ray2 'x 'y 0 0))))
(up
 (up (+ (* -1 d p x) x) (+ (* d p y) y))
 (up (* -1 d (expt p 2) x) (* -1 d (expt p 2) y)))
}|

Both slopes are lowered, by the same amount: @code{d} times @code{p} squared. One focuses, one spreads, and together they focus both ways!
}}

@frame{
Why does the focusing win?

@reply{
Along @code{x} the ray is bent in first, so it meets the spreading quadrupole nearer the axis, where the push is weaker. Along @code{y} it is spread first, and meets the focusing one further out, where the push is stronger. Each time the second push acts on what the first has moved. And @code{p} is squared: swap the two and the pair still focuses.
}}

@frame{
Remember the phrase “acts on what the first has moved”. It is the whole of @Chapter[26]. The pair is not a round lens: exercise 24.2 finds two different foci. But two elements that the shop can make have done, between them, what neither can.
}

@snack{Something with four corners. A paratha, cut twice.}

@exercises{
@ex{24.1} The second number of @code{w-power} is a legal landscape too. Design @code{skew-pole}, like @code{pole} but with the second number, and show with symbols that its Laplacian is zero for orders 2 and 3. Then show with @code{check-within}, for one ray of your choice, that a push down @code{(skew-pole 2)} is a push down @code{(pole 2)} turned an eighth of a turn: turn the ray back by π/4, push, and turn it forward again.

@ex{24.2} In the crossed pair, take @code{p} = 1/2 and @code{d} = 1. How far beyond the second quadrupole do level rays cross the axis in @code{x}? In @code{y}? Trace @code{(ray2 'x 'y 0 0)} to each of the two distances and describe what the beam looks like at each.

@ex{24.3} Which of these landscapes can the shop make? @code{x} times @code{y}. @code{x} squared. @code{x} squared plus @code{y} squared. @code{x} to the fourth less @code{y} to the fourth. @code{x} cubed less three @code{x} @code{y} squared. Predict, then ask @code{laplacian}.

@ex{24.4} What does @code{(push 'k (pole 1) ANY2)} do? How many poles has it? What would you use it for?
}
