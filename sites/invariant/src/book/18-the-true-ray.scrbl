#lang little-opticist/book
@chapter[18]{The True Ray}

@lede{The Hamiltonian with nothing left out, and a ray that misses.}

@frame{
Here is the Hamiltonian of an electron in a round magnetic lens, with nothing left out. The lens is described by a function @code{f} of the place @code{z} and of @code{s}, the @emph{square} of the electron's distance from the axis. It is the field, in the units of @code{k}, averaged over the disc that reaches from the axis out to the electron. On the axis the disc is a point, and @code{f} is our old @code{k}.

@scheme|{
; true-H : [Number Number -> Number] -> Hamiltonian
; the Hamiltonian of a round magnetic lens whose
; field, averaged over the disc of squared radius
; s about the axis at place z, is (f z s)
(define ((true-H f) y)
  (let ((z (state-z y))
        (x (state-x y))
        (p (state-p y)))
    (- (sqrt (- 1
                (square p)
                (square (* x (f z (square x)))))))))
}|

@reply{
Minus the square root of: one, minus @code{p} squared, minus the square of @code{x} times that averaged field. That looks nothing like @code{lens-H}.
}}

@frame{
Doesn't it? Take the simplest field there is: the same everywhere, @code{k}. And leave everything unchosen.

@reply{
@repl|{
> ((true-H (lambda (z s) 'k)) (up 'z 'x 'p))
(* -1 (sqrt (+ 1 (* -1 (expt k 2) (expt x 2))
               (* -1 (expt p 2)))))
}|

Minus the root of one, less @code{k²x²}, less @code{p²}.
}}

@frame{
For a ray near the axis and gently sloped, how big are @code{k²x²} and @code{p²}?

@reply{
Small. Squares of small numbers.
}}

@frame{
So you need the square root of a number a little less than one. Try @code{(sqrt (- 1 .0002))}.

@reply{
@repl|{
> (sqrt (- 1 .0002))
0.9998999949995
}|

Very nearly .9999. The square root of one-minus-a-little is one, minus @emph{half} the little.
}}

@frame{
Use that.

@reply{
The little is @code{p² + k²x²}. So the root is about 1 minus half of that, and the Hamiltonian, with its minus sign, is about: −1, plus half of @code{p²} plus @code{k²x²}.

That is @code{lens-H}, with a −1 in front.
}}

@frame{
And what does the −1 do to the law?

@reply{
Nothing: exercise 17.4. The law is made of slopes, and shifting a function by a constant does not change its slopes. So for rays close to the axis and gently sloped, the true law @emph{is} the lens law.
}}

@frame{
Close to the axis: @emph{par-axial}. Everything in Chapters 1 to 16 is called paraxial optics, and now you know what it is. It is the first term of the truth. Derive the true law for that steady field and look at it.

@reply{
@repl|{
> ((hamiltonian->law (true-H (lambda (z s) 'k)))
   (up 'z 'x 'p))
(up 1
    (/ p (sqrt (+ 1 (* -1 (expt k 2) (expt x 2))
                  (* -1 (expt p 2)))))
    (/ (* -1 (expt k 2) x)
       (sqrt (+ 1 (* -1 (expt k 2) (expt x 2))
                (* -1 (expt p 2))))))
}|

The rate of @code{x} is @code{p}, @emph{divided by that same root}. The rate of @code{p} is minus @code{k²x}, divided by the root.

It is the lens law, over a number that is very nearly 1. I can see the paraxial law sitting inside the true one.
}}

@frame{
And when is the root @emph{not} nearly 1?

@reply{
When @code{p} or @code{x} is not small. Steep rays, or rays far from the axis. For them the true rates are a little bigger than the lens law says.
}}

@frame{
Now a true field. For Glaser's bell there is a formula for @code{f} off the axis. Type it carefully.

@scheme|{
; bell-off : Number -> [Number Number -> Number]
; the field of the Glaser lens of strength q,
; averaged over the disc of squared radius s
; about the axis at z; on the axis it is (bell q)
(check-expect ((bell-off 4) 0 0) 2)
(check-within ((bell-off 3) 1/2 0) ((bell 3) 1/2)
              1e-12)
(check-within ((bell-off 3) -4 0) ((bell 3) -4)
              1e-12)
(define ((bell-off q) z s)
  (let* ((c (- 1 (square z) s))
         (rho (sqrt (+ (square c) (* 4 (square z)))))
         (a (sqrt (/ (+ rho c) 2)))
         (b (/ z a)))
    (/ (* 2 (sqrt q) (+ 1 a))
       (+ (square (+ 1 a)) (square (+ z b))))))
}|

@reply{
Where does that come from?
}}

@frame{
From a fact about magnetic fields in empty space. Inside the bore of the lens there is no wire and no iron. That one condition ties the field at every point of the bore to the field on the axis: know it on the axis and you know it everywhere inside. Your colleagues' corpus proves that the field belonging to this formula is the only one whose value on the axis is Glaser's bell. Does the average grow or shrink as the disc widens?

@reply{
@repl|{
> ((bell-off 3) 0 0)
1.7320508075688772
> ((bell-off 3) 0 1/4)
1.856406460551018... 
}|

Over a disc half a half-width in radius, at the centre of the lens, it is seven per cent more than on the axis. So the field must be stronger away from the axis, and a ray out there is kicked harder than “in proportion”.
}}

@frame{
Two reasons, then, for a real lens to depart from the lens law: the square root, and the field itself. Test what you said about the first term.

@reply{
@scheme|{
(define TRUE-H (true-H (bell-off 3)))

(check-within (+ 1 (TRUE-H (up 0 .001 .002)))
              ((lens-H (bell-kk 3)) (up 0 .001 .002))
              1e-10)
(check-within (+ 1 (TRUE-H (up 1/2 .002 -.001)))
              ((lens-H (bell-kk 3)) (up 1/2 .002 -.001))
              1e-10)
}|

They agree to ten places for a ray a thousandth of a half-width from the axis.
}}

@frame{
Now derive the true law of Glaser's lens.

@reply{
@scheme|{
(define TRUE-LAW (hamiltonian->law TRUE-H))
}|

@repl|{
> (TRUE-LAW (up -1. .01 .02))
(up 1 0.020004751674093883 -0.0075014067781427...)
> ((glaser-law 3) (up -1. .01 .02))
(up 1 0.02 -0.0075)
}|

The paraxial law says .02 and −.0075. The true law says a hair more of each.
}}

@frame{
Each time you ask @code{TRUE-LAW} for its rates, it differentiates the whole Hamiltonian afresh, square roots and all. A stepper asks thousands of times. We can do the differentiating @emph{once}, with nothing chosen. What comes back when a law is given an unchosen state?

@reply{
A formula. As in @Chapter[17], when the lens law came out as @code{(up 1 p (* -1 x (kk z)))}. But this one will be enormous.
}}

@frame{
The kit will tell you how enormous.

@reply{
@repl|{
> (formula-size TRUE-LAW)
3461
}|

Nearly three and a half thousand symbols and numbers. I am glad I did not write it by hand.
}}

@frame{
A formula is a list. And a list that happens to be an expression can be turned into a procedure: that is what @code{eval} is for, and it is the subject of the last chapter of @emph{The Little Schemer}. The kit wraps the two steps up as @code{compile-law}.

@scheme|{
; the true law, as arithmetic and nothing else
(define FAST-LAW (compile-law TRUE-LAW))

(check-within (FAST-LAW (up -1. .01 .02))
              (TRUE-LAW (up -1. .01 .02))
              1e-15)
}|

@reply{
The same answers. So @code{TRUE-LAW} @emph{derives}, and @code{FAST-LAW} only @emph{computes} what was derived.
}}

@frame{
And computes it about ten times sooner. For one ray you will not notice: a tenth of a second against a hundredth. For the ten thousand rays of a real simulator you will.

In @Chapter[5] you compiled a column into a table. Here the machine compiles a Hamiltonian into arithmetic. Now fire three electrons from the object at −4, aimed at the image plane at 1/4.

@reply{
With @code{state-advancer}?
}}

@frame{
Not this time. @code{state-advancer} insists on tidying a law's formula before it uses it, and three and a half thousand symbols of nested square roots defeat its tidying: it labours for some seconds and then stops with a complaint. The kit's @code{compile-law} does no tidying. So for this one law you drive yourself: your own Runge–Kutta, which will follow any law, with 400 steps.

@reply{
@scheme|{
; landing : Number -> Number
; the height, at the plane z = 1/4, of the true
; ray that leaves the axis at -4 with sideways
; momentum a
(define (landing a)
  (state-x
   (runge-kutta FAST-LAW (up -4. 0 a) .25 400)))
}|

@repl|{
> (landing .001)
-2.63...e-8
> (landing .01)
-2.641...e-5
> (landing .04)
-0.001720... 
}|
}}

@frame{
What did paraxial optics promise?

@reply{
Zero, each time. @code{(h-exact 1/4)} is exactly 0, so every ray from the object should land on the axis. The gentle ray very nearly does: it misses by 26 thousand-millionths. The steep one misses by nearly two thousandths.

The image is not a point.
}}

@frame{
No real image is. Tomorrow you will measure how much it is not. How many lines of physics did you type today?

@reply{
@code{true-H} is eight lines, and @code{bell-off} is another eight. @code{hamiltonian->law} works for any Hamiltonian whatever. The stepper is from @Chapter[10]. I did not write a single rate by hand.

@scheme|{
(check-within (landing .001) 0 1e-7)
(check-within (landing .04) -.00172 1e-5)
}|
}}

@exercises{
@ex{18.1} Empty space is a lens with no field: @code{(true-H (lambda (z s) 0))}. Derive its law symbolically. What are the rates of @code{x} and of @code{p}? Then send the ray @code{(up 0. 0 3/5)} a distance 4 with @code{runge-kutta} and check that it arrives at height 3. (A triangle with sides 3, 4 and 5 is hiding here. Which side is @code{p}?)

@ex{18.2} The value of @code{TRUE-H} is @emph{not} conserved along a ray through Glaser's lens. Compute it at the start and at the end of the ray that leaves with momentum .04. Which part of your cancellation argument from @Chapter[17] fails?

@ex{18.3} Near the axis, the field @code{(f z s)} is close to @code{(k z)} minus one eighth of @code{s} times the slope of the slope of @code{k} at @code{z}. Test this for the bell of strength 3 at @code{z} = 1/2 with @code{s} = 1/100 and then 1/400, using @code{D} twice on @code{(bell 3)}. By what factor should the discrepancy shrink (the Fifth Commandment)?

@ex{18.4} How good is 400 steps? Compute @code{(landing .01)} with 200, 400 and 800 steps by editing a copy of @code{landing} that takes the number of steps. What should the differences do?
}
