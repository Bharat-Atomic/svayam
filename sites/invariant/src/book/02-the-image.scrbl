#lang little-opticist/book
@chapter[2]{The Image}

@lede{Rays leave a point in every direction. A lens can bring them back to one.}

@frame{
In @Chapter[1] the rays came in level. Now the experiment that this whole book grows from. A point on the axis sends out electrons in many directions. Three units away is a lens of power 1/2. Follow the electron that leaves with slope 1. First the gap.

@reply{
@repl|{
> (drift 3 (make-ray 0 1))
(up 3 1)
}|

It arrives at the lens at height 3, still climbing.
}}

@frame{
Now the lens.

@reply{
@repl|{
> (kick 1/2 (make-ray 3 1))
(up 3 -1/2)
}|

The lens lowers the slope by 3/2, and 1 less 3/2 is −1/2. It has been turned around. It now sinks 1/2 per unit.
}}

@frame{
How far beyond the lens does it reach the axis?

@reply{
It is at height 3 and sinks 1/2 per unit. Six units.
}}

@frame{
Now the electron that left with slope 1/10.

@reply{
@repl|{
> (kick 1/2 (drift 3 (make-ray 0 1/10)))
(up 3/10 -1/20)
}|

Height 3/10, sinking 1/20 per unit. That takes… 3/10 divided by 1/20. Six units.
}}

@frame{
And slope −1/3?

@reply{
@repl|{
> (kick 1/2 (drift 3 (make-ray 0 -1/3)))
(up -1 1/6)
}|

Below the axis and climbing 1/6 per unit. Six units again!

They left the point in different directions, and they all come back together at one place.
}}

@frame{
Write that down as a function and as tests, so that it stays true.

@reply{
@scheme|{
; toy : Ray -> Ray
; a ray carried 3 to a lens of power 1/2,
; through it, and 6 beyond
(check-expect (ray-x (toy (make-ray 0 1))) 0)
(check-expect (ray-x (toy (make-ray 0 1/10))) 0)
(check-expect (ray-x (toy (make-ray 0 -1/3))) 0)
(define (toy r)
  (drift 6 (kick 1/2 (drift 3 r))))
}|
}}

@frame{
Three slopes. The First Commandment.

@reply{
Do not choose a slope.

@repl|{
> (toy (make-ray 0 's))
(up 0 (* -1/2 s))
}|

Height 0, for every slope there is.

@scheme|{
(check-expect (ray-x (toy (make-ray 0 's))) 0)
}|
}}

@frame{
The place where all the rays from one point meet again is called the @emph{image} of that point. An image is not a picture. It is a place where the slope a ray started with no longer matters.
}

@figure["toy.svg"]{Rays leave a point 3 before a lens of power 1/2. Whatever their slope, they meet again 6 beyond it. A point one unit above the axis is imaged two units below it.}

@frame{
Now move the starting point off the axis, to height 1. Try two slopes, and then all of them.

@reply{
@repl|{
> (toy (make-ray 1 0))
(up -2 -1/2)
> (toy (make-ray 1 1))
(up -2 -1)
> (toy (make-ray 1 's))
(up -2 (+ -1/2 (* -1/2 s)))
}|

They all land at height −2. So the point at height 1 has an image too, at height −2. Twice as far from the axis, and on the other side.
}}

@frame{
And a point at any height?

@reply{
@repl|{
> (toy (make-ray 'x 's))
(up (* -2 x) (+ (* -1/2 s) (* -1/2 x)))
}|

Its image is at height −2 times @code{x}. No @code{s} in it.
}}

@frame{
The image is upside down and twice as large. We say the @emph{magnification} is −2.

@scheme|{
(check-expect (ray-x (toy (make-ray 'x 's)))
              (* -2 'x))
}|

Now look at the slopes instead of the heights. Go back to the point on the axis. A ray leaves with slope @code{s}. With what slope does it arrive at the image?

@reply{
I have that already: @code{(toy (make-ray 0 's))} was @code{(up 0 (* -1/2 s))}. Every slope is multiplied by −1/2.
}}

@frame{
Heights are multiplied by −2. Slopes are multiplied by −1/2. Notice anything?

@reply{
One is one over the other. Is that a coincidence?
}}

@frame{
It is the most important fact in this book, and you will prove it in @Chapter[6]. A microscope wants the opposite of this toy: an image @emph{smaller} than the object. What will that do to the slopes?

@reply{
If the rule holds, they get larger. Shrink the spot by ten, and the rays arrive ten times steeper.
}}

@frame{
Remember that you said so. Now, why 6? I chose the 3 and the 1/2, and then 6 was forced on me. Leave all three unchosen. A point on the axis, a gap @code{u}, a lens of power @code{p}, a gap @code{v}.

@reply{
@repl|{
> (ray-x (drift 'v (kick 'p (drift 'u (make-ray 0 's)))))
(+ (* -1 p s u v) (* s u) (* s v))
}|

Three terms, and every one of them has an @code{s}. So the height is @code{s} times something: @code{s} times @code{u + v − p·u·v}.
}}

@frame{
When is that zero for every @code{s}?

@reply{
When the something is zero: @code{u + v} equals @code{p·u·v}.
}}

@frame{
Divide both sides by @code{u·v}.

@reply{
@code{1/v + 1/u = p}. One over the distance in front, plus one over the distance behind, is the power.

With @code{u} = 3 and @code{p} = 1/2: 1/3 plus 1/v is 1/2, so 1/v is 1/6. Six!
}}

@frame{
That is called the thin lens formula, and it is in every book on optics. You did not look it up. Turn it into a function.

@reply{
From @code{u + v = p·u·v} I get @code{v} times @code{(p·u − 1)} equals @code{u}.

@scheme|{
; image-distance : Number Number -> Number
; how far behind a thin lens of power p the image
; forms, of a point a distance u in front of it
(check-expect (image-distance 1/2 3) 6)
(check-expect (image-distance 1/2 6) 3)
(check-expect (image-distance 1 2) 2)
(define (image-distance p u)
  (/ u (- (* p u) 1)))
}|
}}

@frame{
Three examples. Is it right for every lens and every distance?

@reply{
Put the gap it computes after the lens, and ask where the ray is.

@scheme|{
(check-expect
 (ray-x (drift (image-distance 'p 'u)
               (kick 'p (drift 'u (make-ray 0 's)))))
 0)
}|

It passes. For every power, every distance, every slope.
}}

@frame{
You wrote a function and then, in one line, proved it correct. That did not happen in HtDP.

@reply{
In HtDP I could only choose examples and hope I had chosen well.
}}

@frame{
Look at your second example: the object 6 in front, the image 3 behind. What is the magnification there?

@reply{
@repl|{
> (drift 3 (kick 1/2 (drift 6 (make-ray 'x 's))))
(up (* -1/2 x) (+ (* -2 s) (* -1/2 x)))
}|

Heights are multiplied by −1/2: the image is half the size. And a ray from the axis has its slope multiplied by −2. Smaller image, steeper rays, and again one is one over the other.
}}

@frame{
A microscope column is that, several times over.
}

@snack{Go and eat something. A samosa has the right shape: it comes to a point.}

@exercises{
@ex{2.1} What does @code{(image-distance 1/2 2)} do? What do the rays do? Trace @code{(make-ray 0 's)} through a gap of 2 and a lens of power 1/2 and look at the slope that comes out.

@ex{2.2} @emph{In your mind.} A lens of power 1 has an object 3/2 in front of it. Where is the image, and what is the magnification? Then check with a symbolic ray.

@ex{2.3} Design @code{magnification-of}, which consumes the power of a thin lens and the distance @code{u} of an object and produces the magnification of its image. Find the formula by tracing @code{(make-ray 'x 's)} through gap, lens, and the gap that @code{image-distance} gives. Check it against −2 and −1/2.

@ex{2.4} An object is 3 in front of a lens. Which power puts the image 3/2 behind it? Design @code{power-for}, the inverse of @code{image-distance} in its first argument, and prove it correct with one symbolic @code{check-expect}.
}
