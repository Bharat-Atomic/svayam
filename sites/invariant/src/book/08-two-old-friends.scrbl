#lang little-opticist/book
@chapter[8]{Two Old Friends}

@lede{The ray inside the simplest thick lens turns out to be someone you know.}

@frame{
Yesterday H went one unit into a lens of stiffness 1, and its height came out as @code{(sin 1)}. Before I explain, look further. Make the lens longer. Where is H after 1, 2, 3 and 4 units? Use a thousand slices.

@reply{
@scheme|{
; wave : Number -> Number
; the height of H after a length len of stiffness 1
(define (wave len)
  (ray-x
   (trace-ray
    (slice-lens always-1 0 (exact->inexact len) 1000)
    H)))
}|

@repl|{
> (wave 1)
0.8414709...
> (wave 2)
0.9092968...
> (wave 3)
0.1411187...
> (wave 4)
-0.7568027... 
}|

It rises, turns over, and comes back down through the axis somewhere between 3 and 4.
}}

@frame{
Why does it turn over? Think about what the lens does to a ray that is high above the axis.

@reply{
The higher the ray, the harder each slice kicks it downward. So as it climbs, its slope is eaten away faster and faster, until the slope is zero and it starts to fall. And once it is below the axis, the kicks push it back up.

It will go on like that for ever. It is a wave.
}}

@frame{
Where does it first come back to the axis?

@reply{
@repl|{
> (wave 3.1)
0.0415793...
> (wave 3.2)
-0.0583754...
> (wave 3.14)
0.0015913...
> (wave 3.15)
-0.0084085... 
}|

The last two are small: 1.59 thousandths above the axis, then 8.41 thousandths below. So between 3.14 and 3.15.

That is π. What is a circle doing inside a lens?
}}

@frame{
@Chapter[12] will answer that properly. Here is the short answer. You know a function that starts at 0, rises with slope 1, peaks at 1, and returns to 0 at π.

@reply{
The sine. So @code{(wave len)} is @code{(sin len)}?

@scheme|{
(check-within (wave 1) (sin 1) 1e-6)
(check-within (wave 2) (sin 2) 1e-6)
(check-within (wave pi) 0 1e-5)
}|

They pass. And @code{pi} is a word this system knows.
}}

@frame{
H gives the sine. What does G give? Compile the lens, for a length of 2, and compare with what you suspect.

@reply{
G starts at height 1, flying level. The function that starts at 1 and level is the cosine.

@repl|{
> (stack->transfer (slice-lens always-1 0 2. 1000))
(matrix-by-rows
 (list -0.41614... 0.90929...)
 (list -0.90929... -0.41614...))
> (cos 2)
-0.4161468365471424
> (sin 2)
0.9092974268256817
}|

G gives the cosine. And the bottom row, the slopes, are minus the sine and the cosine.

@scheme|{
(check-within
 (stack->transfer (slice-lens always-1 0 2. 1000))
 (make-transfer (cos 2) (sin 2) (- (sin 2)) (cos 2))
 1e-5)
}|

So sine and cosine are not about triangles. They are the two rays of the simplest thick lens.
}}

@figure["slices.svg"]{The axial ray H in a lens of stiffness 1. Four slices per unit (straight pieces) already follow the sine closely. The ray returns to the axis at π: a lens this long images its own entrance onto its exit.}

@frame{
They are about both, which is the surprise waiting in @Chapter[12]. Now use what you know from @Chapter[5]. A lens of stiffness 1 and length π: read its Transfer.

@reply{
Its @code{h} is @code{(sin pi)}, which is 0. So it forms an image: a point at its entrance is imaged at its exit. The magnification is @code{g}, which is @code{(cos pi)}: −1. Same size, upside down.
}}

@frame{
And the Law of the Determinant, for a lens of any length @code{len}?

@reply{
@code{g·dh − h·dg} is cos times cos, minus sin times minus sin. Cosine squared plus sine squared.

@repl|{
> (determinant
   (make-transfer (cos 'len) (sin 'len)
                  (- (sin 'len)) (cos 'len)))
1
}|

The machine knows that it is 1. I learned that as a fact about triangles. It is the Law of the Determinant!
}}

@frame{
Your sliced lens is only approximately right about where the ray goes. Is it approximately right about the determinant?

@reply{
I expect it to be a little off, like the heights. With four crude slices, exactly:

@scheme|{
(check-expect
 (determinant
  (stack->transfer (slice-lens always-1 0 1 4)))
 1)
}|

It is @emph{exactly} 1. With @code{check-expect}!
}}

@frame{
Why?

@reply{
Because a sliced lens is still a column of gaps and thin lenses, and the law holds for every such column. Slicing makes mistakes about heights and slopes. It cannot make a mistake about the determinant.
}}

@frame{
Remember that. When you choose how to approximate, you choose which truths survive the approximation.

Now, stronger lenses. Suppose the stiffness is 4 all along. Before you run anything: will H come back to the axis sooner than π, or later?

@reply{
Sooner. Every kick is four times as hard.
}}

@frame{
How much sooner?

@reply{
A quarter of the distance?

@scheme|{
; always-4 : Number -> Number
(define (always-4 z) 4)
}|

@repl|{
> (ray-x (trace-ray (slice-lens always-4 0 .7853 1000) H))
0.4999998...
> (ray-x (trace-ray (slice-lens always-4 0 1.5707 1000) H))
9.568...e-5 
}|

At a quarter of π it is at its @emph{highest}, a half. It comes back at 1.5707, which is @emph{half} of π. Four times the stiffness, half the distance.
}}

@frame{
So the distance goes as…

@reply{
One over the @emph{square root} of the stiffness.
}}

@frame{
That is why the stiffness has two letters. Write @code{k} for its square root. Then @code{k} is what sets the pace of the wave, and the stiffness is @code{k} times @code{k}. With stiffness 4, @code{k} is 2, and you saw H peak at a half. Guess the formula for H.

@reply{
It must be a sine that goes twice as fast: @code{(sin (* 2 z))}. But that peaks at 1, and mine peaked at 1/2. So half of it: @code{(/ (sin (* 2 z)) 2)}. In general, @code{(/ (sin (* k z)) k)}.

@scheme|{
(check-within
 (ray-x (trace-ray (slice-lens always-4 0 .7 1000) H))
 (/ (sin (* 2 .7)) 2)
 1e-6)
}|
}}

@frame{
Why must it be divided by @code{k}? Think about how H starts.

@reply{
H leaves the axis with slope 1. A sine that goes @code{k} times as fast is @code{k} times as steep at the start. Dividing by @code{k} brings the starting slope back to 1.
}}

@frame{
And where does a uniform lens with pace @code{k} image its own entrance?

@reply{
Where @code{(sin (* k z))} returns to zero: at π over @code{k}. A stiffer lens focuses sooner.
}}

@frame{
You came to these two chapters with gaps and thin lenses. What do you leave with?

@reply{
A way to build any lens whatever out of them, if someone tells me its stiffness along the axis. And the knowledge that I will never have to draw a triangle to understand a sine.
}}

@exercises{
@ex{8.1} @emph{In your mind.} A lens of stiffness 1 has length π/2. A level ray enters at height 3. Where is it when it leaves, and with what slope? What would an opticist call the exit plane?

@ex{8.2} A lens of stiffness 1 and length π images its entrance onto its exit. Without running anything, what does a lens of length 2π do? Then confirm it: what is its Transfer, to five places?

@ex{8.3} Guess the formula for G in a lens of pace @code{k}, and for the two slopes. Write the whole Transfer with @code{make-transfer}, and check its determinant with @code{k} and the length as symbols. Then test it against 1000 slices of stiffness 4.

@ex{8.4} If you like pictures, DrRacket will draw them in the interactions window:

@look|{
> (require (only-in plot plot function))
> (plot
   (list (function sin 0 7)
         (function
          (lambda (len)
            (ray-x
             (trace-ray (slice-lens always-1 0 len 8) H)))
          0 7 #:style 'long-dash)))
}|

The second curve is H through only eight slices, whatever the length. Where does it leave the sine, and why there?
}
