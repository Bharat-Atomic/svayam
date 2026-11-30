#lang little-opticist/book
@chapter[17]{One Function to Rule the Ray}

@lede{In which we stop writing laws by hand.}

@frame{
A confession. Everything since @Chapter[1] has rested on one assumption: a lens lowers the slope @emph{in proportion to} the height. Is a real magnetic lens exactly like that?

@reply{
I cannot know. You gave me the Law of the Round Lens on trust.
}}

@frame{
I gave you the beginning of it. The true law of an electron in a round magnetic lens has a square root in it, and the field away from the axis, and if I wrote out its rates for you, you would copy them wrongly, as I would. Mechanics has a better way. It was found in the 1830s by William Rowan Hamilton, who was studying, as it happens, rays of light.

@reply{
A better way to write a law?
}}

@frame{
A way not to write it at all. You write one function, which produces one number. The law is derived from it.

First, a small change to the state. Until now it was @code{(up z x s)}. From here on the third number is @code{p}: the electron's sideways momentum, as a fraction of its whole momentum. For a ray that slopes gently, @code{p} and @code{s} are very nearly the same number.

@reply{
@scheme|{
; state-p : State -> Number
; the third number of a state, read as momentum
(define (state-p y) (ref y 2))
}|
}}

@frame{
The one function consumes a state and produces a number. It is called a @emph{Hamiltonian}. Here is the first one I want you to meet: half of the sum of @code{p} squared and the stiffness times @code{x} squared.

@reply{
@scheme|{
; A Hamiltonian is a function: State -> Number
; interpretation one number for each place z,
; height x and sideways momentum p, from which
; a law of motion is derived.

; lens-H : [Number -> Number] -> Hamiltonian
; half of: p squared, plus stiffness times x squared
(check-expect ((lens-H always-4) (up 0 3 5)) 61/2)
(define ((lens-H kk) y)
  (* 1/2 (+ (square (state-p y))
            (* (kk (state-z y))
               (square (state-x y))))))
}|

At height 3 with momentum 5 in a lens of stiffness 4: half of 25 plus 36. But what does 61/2 @emph{mean}?
}}

@frame{
By itself, little. What matters is how it changes when the state changes. Hold @code{z} and @code{x} still, at 0 and 3, and vary only @code{p}. That is a function of one number. What is its slope at @code{p} = 5?

@reply{
“Hold two still and vary one” is a @code{lambda} of one argument. And “the slope of” is @code{D}.

@repl|{
> ((D (lambda (p) ((lens-H always-4) (up 0 3 p)))) 5)
5
}|

Five.
}}

@frame{
Now hold @code{z} and @code{p} still and vary @code{x}.

@reply{
@repl|{
> ((D (lambda (x) ((lens-H always-4) (up 0 x 5)))) 3)
12
}|

Twelve.
}}

@frame{
Recall @code{((lens-law always-4) (up 0 3 5))}.

@reply{
@code{(up 1 5 -12)}. The rate of the height was 5 and the rate of the slope was −12.

Five and twelve! The slope of the Hamiltonian along @code{p} is the rate of @code{x}. And the slope along @code{x} is the rate of @code{p}, with the sign turned over.
}}

@frame{
That is Hamilton's recipe. “The slope of a function of a tuple when only one slot varies” is wanted so often that @code{sicm} has a word for it: @code{partial}. @code{((partial 2) H)} is the slope function of @code{H} along slot 2.

@reply{
@repl|{
> (((partial 2) (lens-H always-4)) (up 0 3 5))
5
> (((partial 1) (lens-H always-4)) (up 0 3 5))
12
}|

The same two numbers, without my @code{lambda}s. Three sets of parentheses: @code{(partial 2)} is a function that eats a Hamiltonian and gives a function that eats a state.
}}

@frame{
Then write the recipe as a function.

@reply{
It consumes a Hamiltonian and produces a Law. The rate of @code{z} is 1. The rate of @code{x} is the slope along slot 2. The rate of @code{p} is minus the slope along slot 1.

@scheme|{
; hamiltonian->law : Hamiltonian -> Law
; the law in which the rate of x is the slope of H
; along p, and the rate of p is minus the slope
; of H along x
(check-expect
 ((hamiltonian->law (lens-H always-4)) (up 0 3 5))
 ((lens-law always-4) (up 0 3 5)))
(define ((hamiltonian->law H) y)
  (up 1
      (((partial 2) H) y)
      (- (((partial 1) H) y))))
}|
}}

@frame{
One state, one lens. You know what to do. For the state, choose nothing. For the stiffness you need something new: not an unchosen number but an unchosen @emph{function}.

@reply{
There is such a thing?
}}

@frame{
@repl|{
> ((literal-function 'kk) 'z)
(kk z)
}|

@reply{
A function that, asked for its value at @code{z}, answers “my value at @code{z}”. The function I have not chosen yet.

@repl|{
> ((hamiltonian->law (lens-H (literal-function 'kk)))
   (up 'z 'x 'p))
(up 1 p (* -1 x (kk z)))
}|

The rate of @code{x} is @code{p}. The rate of @code{p} is minus @code{x} times the stiffness at @code{z}.

That is the lens law. All of it. For every lens and every state. The machine @emph{derived} it, from a function that does nothing but square two numbers and add.

@scheme|{
(check-expect
 ((hamiltonian->law (lens-H (literal-function 'kk)))
  (up 'z 'x 'p))
 ((lens-law (literal-function 'kk))
  (up 'z 'x 'p)))
}|
}}

@frame{
I can see how. Along @code{p}, the Hamiltonian is half of @code{p} squared plus something standing still, and the slope of half a square is the thing itself. Along @code{x}, it is half the stiffness times a square, whose slope is the stiffness times @code{x}.

@reply{
So the whole of @Chapter[10]'s law was folded up inside one function.
}}

@frame{
The recipe is standard equipment, of course. In @code{sicm} it is called @code{Hamiltonian->state-derivative}.

@scheme|{
(check-expect
 ((Hamiltonian->state-derivative
   (lens-H (literal-function 'kk)))
  (up 'z 'x 'p))
 ((hamiltonian->law (lens-H (literal-function 'kk)))
  (up 'z 'x 'p)))
}|

@reply{
Why does Hamilton's recipe work? Why @emph{that} function, and why slopes?
}}

@frame{
That is the deepest thing in mechanics, and it is the third law I ask you to take on trust. It occupies the first three chapters of SICM. But I can show you one reason to believe the recipe is not arbitrary. Suppose the Hamiltonian does not mention @code{z} at all: a uniform lens. Follow a ray. What happens to the @emph{value} of the Hamiltonian along it?

@reply{
Let me think with rates. As the ray moves, @code{x} changes and @code{p} changes, and each change moves the Hamiltonian. The change through @code{x} is the slope along @code{x}, times the rate of @code{x}. The change through @code{p} is the slope along @code{p}, times the rate of @code{p}.
}}

@frame{
Now use the recipe on those two rates.

@reply{
The rate of @code{x} @emph{is} the slope along @code{p}. The rate of @code{p} is @emph{minus} the slope along @code{x}. So the first change is “slope along @code{x} times slope along @code{p}”, and the second is “slope along @code{p} times minus slope along @code{x}”.

The same product, with opposite signs. They cancel!
}}

@frame{
Check your argument, with a uniform lens of unchosen stiffness.

@reply{
@scheme|{
(define UNIFORM-H (lens-H (lambda (z) 'kk)))
(define UNIFORM-LAW (hamiltonian->law UNIFORM-H))
(define ANY-STATE (up 'z 'x 'p))

; the rate at which the value of the Hamiltonian
; changes along a ray is zero
(check-expect
 (+ (* (((partial 1) UNIFORM-H) ANY-STATE)
       (state-x (UNIFORM-LAW ANY-STATE)))
    (* (((partial 2) UNIFORM-H) ANY-STATE)
       (state-p (UNIFORM-LAW ANY-STATE))))
 0)
}|

Zero. The value of the Hamiltonian never changes along a ray.

An invariant, and nobody had to guess it.
}}

@frame{
What is it, for the lens of stiffness 1 and the axial ray?

@reply{
Half of @code{p} squared plus @code{x} squared. That is half of @code{swing}, from @Chapter[10]! I found that one by luck. This recipe hands it to me.

@scheme|{
(check-expect ((lens-H always-1) (up 0 0 1)) 1/2)
(check-within
 ((lens-H always-1)
  ((state-advancer uniform-law 1) (up 0 0 1) 10 1e-13))
 1/2
 1e-11)
}|
}}

@law["The Seventh Commandment."]{
Write one function for the system, and derive its law. Never copy out by hand what a machine can derive.
}

@frame{
That is the SICM way. One function says what the system @emph{is}. Everything else is machinery that does not need to know. Tomorrow you hand that machinery the truth.
}

@exercises{
@ex{17.1} @Chapter[10]'s cricket ball has the Hamiltonian “half of @code{p} squared, plus 10 times @code{x}”, with the time in the slot where @code{z} was. Feed it to @code{hamiltonian->law} with a symbolic state, and check that you get the law you wrote by hand in exercise 10.3. Is the value of this Hamiltonian conserved along the flight? What do people call it?

@ex{17.2} What is the Hamiltonian of a gap? Derive its law symbolically.

@ex{17.3} Your cancellation argument assumed that the Hamiltonian does not mention @code{z}. Repeat the symbolic check with @code{(lens-H (literal-function 'kk))}, adding a third term for the change through @code{z}: the slope of H along slot 0, times the rate of @code{z}. What is left? When is the value of the Hamiltonian @emph{not} conserved?

@ex{17.4} @emph{In your mind.} A Hamiltonian is changed by adding the same number, say 7, to its value at every state. What happens to the law derived from it?
}
