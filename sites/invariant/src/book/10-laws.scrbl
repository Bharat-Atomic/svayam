#lang little-opticist/book
@chapter[10]{Laws}

@lede{A law says how fast things change here. A stepper turns that into where things are over there.}

@frame{
Yesterday's sentence, “the slope of the slope is minus the stiffness times the height”, tells you about a ray at one place. Suppose you know the ray at one place. What exactly must you know, to carry on from there?

@reply{
Its height and its slope, as always. And @emph{where} I am: the stiffness may be different at different @code{z}.
}}

@frame{
Three numbers. Make them a tuple.

@reply{
@scheme|{
; A State is a tuple: (up Number Number Number)
; interpretation (up z x s): at the place z along
; the axis, a ray is x above the axis and climbs
; with slope s.

(define (state-z y) (ref y 0))
(define (state-x y) (ref y 1))
(define (state-s y) (ref y 2))
}|

It is a Ray that remembers where it is.
}}

@frame{
Now, for each of the three numbers, say how fast it grows as the electron moves along the axis. Per unit of @code{z}: how much does @code{z} grow?

@reply{
By one. Obviously.
}}

@frame{
Obvious things have to be said to machines. How much does @code{x} grow?

@reply{
By the slope: @code{s}. That is what slope means.
}}

@frame{
And @code{s}?

@reply{
Yesterday's sentence: by minus the stiffness times @code{x}.
}}

@frame{
Three numbers going in, three rates coming out. A function of that kind is called a @emph{law}.

@reply{
@scheme|{
; A Law is a function: State -> State
; interpretation given the state at one place,
; how fast each of its numbers is growing there,
; per unit of distance along the axis.

; lens-law : [Number -> Number] -> Law
; the law of a lens whose stiffness at z is (kk z)
(check-expect ((lens-law always-4) (up 0 3 5))
              (up 1 5 -12))
(define (lens-law kk)
  (lambda (y)
    (up 1
        (state-s y)
        (- (* (kk (state-z y)) (state-x y))))))
}|

At height 3 with slope 5 in a lens of stiffness 4: the place grows at 1, the height at 5, and the slope at −12.
}}

@frame{
A law tells you the rates @emph{here}. You want the state @emph{over there}, a short step @code{dz} further on. What is the simplest thing to do?

@reply{
Believe the rates for the whole step. Each number moves by @code{dz} times its rate.
}}

@frame{
The state is a tuple and the rates are a tuple.

@reply{
And tuples can be scaled and added! Scale the rates by @code{dz} and add them to the state.

@scheme|{
; euler-step : Law Number State -> State
; the state a step dz further on, trusting the
; rates at the start for the whole step
(check-expect
 (euler-step (lens-law always-4) 1/10 (up 0 3 5))
 (up 1/10 7/2 19/5))
(define (euler-step law dz y)
  (+ y (* dz (law y))))
}|

One line.
}}

@frame{
That step is named after Leonhard Euler. Take one step with nothing chosen: an unchosen state, an unchosen stiffness, an unchosen @code{dz}.

@reply{
@repl|{
> (euler-step (lens-law (lambda (z) 'kk))
              'dz
              (up 'z 'x 's))
(up (+ dz z) (+ (* dz s) x) (+ (* -1 dz kk x) s))
}|

The place moves on by @code{dz}. The height grows by @code{dz} times the slope…

That is a drift of length @code{dz}! And the slope is lowered by @code{dz·kk} times the height: a kick of power @code{dz·kk}. An Euler step is made of a gap and a thin lens.
}}

@frame{
A slice, nearly. What is the difference from the slices of @Chapter[7]?

@reply{
My slices did half a gap, then the kick, then half a gap. Here the drift and the kick are both worked out from the ray as it was at the @emph{start} of the step.
}}

@frame{
We shall see what that costs. To go a long way, take many steps. How many is a natural number, so you know the template.

@reply{
And the state is an accumulator again.

@scheme|{
; flow : [Law Number State -> State]
;        Law State Number N -> State
; the state at the place z1, starting from the
; state y, in n steps of the given stepper
(define (flow step law y z1 n)
  (define dz (/ (- z1 (state-z y)) n))
  ; N State -> State
  ; accumulator y: the state with `left` steps to go
  (define (go left y)
    (cond ((= left 0) y)
          (else (go (- left 1) (step law dz y)))))
  (go n y))

; euler : Law State Number N -> State
(check-expect
 (euler (lens-law always-4) (up 0 3 5) 1/10 1)
 (up 1/10 7/2 19/5))
(define (euler law y z1 n)
  (flow euler-step law y z1 n))
}|
}}

@frame{
Send H through one unit of stiffness 1 in 10 Euler steps. This is a journey.

@reply{
So I start from an inexact place: @code{0.} instead of @code{0}.

@repl|{
> (euler (lens-law always-1) (up 0. 0 1) 1 10)
(up 0.9999999999999999 0.8825... 0.5707...)
> (sin 1)
0.8414709848078965
}|

The height should be @code{(sin 1)}, .8415. It is .8825. Off by .041.
}}

@frame{
And with 20 steps, and 40?

@reply{
@scheme|{
; miss : State -> Number
; how far the height of a state is from (sin 1)
(define (miss y) (- (state-x y) (sin 1)))
}|

@repl|{
> (miss (euler (lens-law always-1) (up 0. 0 1) 1 10))
0.041037...
> (miss (euler (lens-law always-1) (up 0. 0 1) 1 20))
0.020813...
> (miss (euler (lens-law always-1) (up 0. 0 1) 1 40))
0.010467... 
}|

.041, .021, .010. Each time I double the steps, the miss only @emph{halves}. My slices did better: they quartered.
}}

@frame{
Euler trusts the rates at the start of the step for the whole step, like a driver who looks at the road once a minute. Here is a stepper that looks four times: at the start, twice in the middle, and at the end, and then takes a weighted average. It is named after Carl Runge and Wilhelm Kutta. Copy it carefully; its derivation is a long evening that we shall skip.

@scheme|{
; rk4-step : Law Number State -> State
; the state a step dz further on, from four looks
; at the rates: start, middle, middle, end
(define (rk4-step law dz y)
  (let* ((half (/ dz 2))
         (r1 (law y))
         (r2 (law (+ y (* half r1))))
         (r3 (law (+ y (* half r2))))
         (r4 (law (+ y (* dz r3)))))
    (+ y (* (/ dz 6)
            (+ r1 (* 2 r2) (* 2 r3) r4)))))

; runge-kutta : Law State Number N -> State
(define (runge-kutta law y z1 n)
  (flow rk4-step law y z1 n))
}|

@reply{
@code{let*} lets each line use the ones above it. The first look is at the start. The second goes half a step along the first rates and looks there. The third goes half a step along the @emph{second} rates and looks again. The fourth goes a whole step along the third. Then the average counts the two middle looks double: one, two, two, one, out of six.

The same experiment:

@repl|{
> (miss (runge-kutta (lens-law always-1) (up 0. 0 1) 1 10))
-5.07...e-7
> (miss (runge-kutta (lens-law always-1) (up 0. 0 1) 1 20))
-2.99...e-8
> (miss (runge-kutta (lens-law always-1) (up 0. 0 1) 1 40))
-1.8...e-9 
}|

Ten steps, and already right to six places.
}}

@frame{
By what factor does the miss shrink when you double the steps?

@reply{
5.07e-7 over 2.99e-8 is about 17. Then 2.99e-8 over 1.8e-9 is about 16. Sixteen: two to the fourth power. Euler halves, slices quarter, this one sixteenths.
}}

@frame{
Halving is two to the power 1. Quartering is two to the power 2. Sixteen is two to the power 4. Those powers, 1, 2 and 4, are called the @emph{order} of a method. They are the cheapest test you will ever have. If you halve the step of a fourth-order method and the answer does not improve sixteen-fold, something is wrong with your program, your law, or your arithmetic.
}

@law["The Fifth Commandment."]{
Know your order. Before you halve the step, say what the error must do. Then look.
}

@frame{
Pin your new stepper down with two tests: one for each ray, in two different lenses.

@reply{
@scheme|{
(check-within
 (runge-kutta (lens-law always-1) (up 0. 0 1) 1 40)
 (up 1 (sin 1) (cos 1))
 1e-8)
(check-within
 (runge-kutta (lens-law always-4) (up 0. 1 0) .7 40)
 (up .7 (cos 1.4) (* -2 (sin 1.4)))
 1e-7)
}|
}}

@frame{
Now an invariant. In a lens of stiffness 1, take the square of the height plus the square of the slope. Before you compute anything: what must it be for the axial ray, at every place?

@reply{
The height is @code{sin} and the slope is @code{cos}. Sine squared plus cosine squared: it is 1, everywhere. The Law of the Determinant again, in other clothes.
}}

@frame{
Then test your steppers against it. A hundred steps over ten units.

@reply{
@scheme|{
; swing : State -> Number
; height squared plus slope squared
(check-expect (swing (up 0 3 4)) 25)
(define (swing y)
  (+ (square (state-x y)) (square (state-s y))))
}|

@repl|{
> (swing (runge-kutta (lens-law always-1)
                      (up 0. 0 1) 10 100))
0.9999986...
> (swing (euler (lens-law always-1) (up 0. 0 1) 10 100))
2.7048... 
}|

Euler has nearly tripled it! The ray is swinging wider and wider. No lens does that.
}}

@frame{
Each Euler step multiplies @code{swing} by a little more than one, and a hundred little mores are not little. A stepper is not only more or less accurate. It keeps some truths and breaks others. Which truth did your slices keep?

@reply{
The determinant, exactly. So the slices are not obsolete?
}}

@frame{
They are not. For following a ray through a lens they are honest in a way that even Runge and Kutta are not. But a slice only understands lenses. A stepper will follow @emph{any} law you can write as a function, and soon we shall want to carry other passengers along with the ray: how far the image has turned, how much blur has piled up.

@scheme|{
(check-within
 (swing (runge-kutta (lens-law always-1)
                     (up 0. 0 1) 10 100))
 1
 1e-5)
}|
}

@frame{
Your steppers are for understanding. For long journeys @code{sicm} has a professional one, and it asks a different question. You tell your stepper how many steps to take and hope the error is small. What would you rather tell it?

@reply{
How small I want the error. Let it worry about the steps.
}}

@frame{
It is called @code{state-advancer}. It wants the law in a particular form: as a function of @emph{knobs}, plain numbers, that produces the Law. For a uniform lens the knob is the stiffness.

@scheme|{
; uniform-law : Number -> Law
; the law of a lens whose stiffness is kk all along
(check-expect ((uniform-law 4) (up 0 3 5))
              (up 1 5 -12))
(define (uniform-law kk)
  (lens-law (lambda (z) kk)))
}|

Then you hand @code{state-advancer} the law-maker and the settings of its knobs. What comes back is a function of three things: the state to start from, how @emph{far} to go, and the error you will tolerate.

@reply{
@repl|{
> ((state-advancer uniform-law 1) (up 0 0 1) 1 1e-13)
(up 1.0 0.841470984807897 0.5403023058681403)
> (sin 1)
0.8414709848078965
> (cos 1)
0.5403023058681398
}|

Fifteen digits of each. And I did not have to make the start inexact: it did that itself.
}}

@frame{
It chooses its own steps, checks its own error, and tries again when it is not satisfied. We shall use it for every long journey from here on.

@scheme|{
(check-within
 ((state-advancer uniform-law 1) (up 0 0 1) 1 1e-13)
 (up 1 (sin 1) (cos 1))
 1e-12)
(check-within
 (swing
  ((state-advancer uniform-law 1) (up 0 0 1) 10 1e-13))
 1
 1e-11)
}|
}

@frame{
One more look at what you handled in this chapter. How many of those things were numbers?

@reply{
Hardly any. A law is a function. @code{lens-law} makes it out of a stiffness, which is a function. The steppers eat laws. @code{state-advancer} eats a function that makes laws and gives back a function.

In HtDP that was a chapter near the end. Here it is the whole subject.
}}

@exercises{
@ex{10.1} Design @code{midpoint-step}, a stepper that looks twice: it takes half an Euler step to the middle, asks the law for the rates there, and uses those for the whole step. Before you run it, say what its order should be if it sits between Euler and Runge–Kutta. Then measure, with @code{flow} and @code{miss}.

@ex{10.2} Take one @code{rk4-step} with nothing chosen, as you did for Euler, but in a @emph{gap}: use the law @code{(lens-law (lambda (z) 0))}. What comes out? How accurate are all the steppers in a gap, and why?

@ex{10.3} The law of a cricket ball thrown straight up: the rate of its height is its speed, and the rate of its speed is −10, always. Write it as a Law, with the time in the slot where @code{z} was. Throw the ball up at speed 5 from height 0 and find its height and speed one unit of time later, with a single @code{rk4-step}. Then with a symbolic step @code{'t}. You have derived a formula from school.

@ex{10.4} @emph{In your mind.} @code{state-advancer} is asked for an error of 1e-13 over a distance of 10 and then over a distance of 1000. In which case will it take more steps? In which case would you trust @code{swing} less?
}
