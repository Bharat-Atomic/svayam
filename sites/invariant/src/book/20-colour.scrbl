#lang little-opticist/book
@chapter[20]{Colour}

@lede{Not all electrons are the same. The lens can tell, and cannot help.}

@frame{
Until now every electron in the beam had the same momentum. Does a real source manage that?

@reply{
I doubt it. Nothing real is perfectly alike.
}}

@frame{
A source is a hot tip of metal, or a cold one in a fierce electric field. Either way, the electrons leave with slightly different energies: a spread of something like half a volt, on top of the thousands of volts that accelerate them. Recall the Law of the Round Lens. Where does the momentum appear?

@reply{
@code{k} is the field, times the charge, over twice the momentum. So an electron with a little more momentum sees a little less @code{k}. The lens is weaker for it.
}}

@frame{
Opticists borrow a word from light, where rays of different energy have different colours. An electron with more momentum than the rest is a different @emph{colour}. Suppose its momentum is @code{(+ 1 d)} times the proper one. By what is its @code{k} divided?

@reply{
By @code{(+ 1 d)}.
}}

@frame{
And the strength @code{q}?

@reply{
The strength goes as @code{k} squared. So it is divided by the square of @code{(+ 1 d)}.

@scheme|{
; detuned : Number Number -> Number
; the strength a Glaser lens of strength q has
; for an electron whose momentum is (1 + d)
; times the momentum the lens was set for
(check-expect (detuned 3 0) 3)
(check-expect (detuned 3 1) 3/4)
(define (detuned q d) (/ q (square (+ 1 d))))
}|
}}

@frame{
Our lens of strength 3 images −4 onto 1/4 for the proper colour. Where does a ray of another colour meet the plane at 1/4?

@reply{
I do not need to trace anything. Each colour has its own Glaser lens, and @Chapter[13] gave me the axial ray of every Glaser lens.

@scheme|{
; off-colour : Number -> Number
; the height at the plane z = 1/4 of the axial
; ray from -4, for an electron whose momentum is
; (1 + d) times the proper one
(check-within (off-colour 0) 0 1e-12)
(define (off-colour d)
  ((glaser-h (detuned 3 d) -4) 1/4))
}|

@repl|{
> (off-colour .001)
0.0050050...
> (off-colour .002)
0.0100062...
> (off-colour -.001)
-0.0050087... 
}|

One part in a thousand too much momentum, and H is still five thousandths above the axis at the plane where it should have landed.
}}

@frame{
Above the axis. It has not crossed yet. Why?

@reply{
The lens is weaker for it, so its image is further along. Faster electrons focus later.
}}

@frame{
And how does the miss grow with @code{d}?

@reply{
Double the @code{d}, double the miss, very nearly. And the opposite @code{d} gives the opposite miss, very nearly. So for small @code{d} the miss is some constant times @code{d}.
}}

@frame{
That constant, suitably dressed, is the @emph{coefficient of chromatic aberration}, Cc. A true ray leaves the object with momentum @code{a}, of a colour that is off by @code{d}. Its miss at the image is: minus the magnification, times Cc, times @code{d}, times @code{a}.

@reply{
@code{off-colour} is the miss of H, whose @code{a} is 1. So Cc is @code{off-colour}, divided by @code{d}, and by minus the magnification, which is a quarter.

Divided by @code{d}… as @code{d} becomes small. Rise over run, with the run made to vanish. That is a slope! Cc is the slope of @code{off-colour} at zero, over a quarter. And I have the machine for slopes.

@scheme|{
; CC-BY-RAYS : Number
; the chromatic aberration coefficient of the
; Glaser lens of strength 3 with its object at
; -4: how fast the landing height of H changes
; with its colour, over minus the magnification
(define CC-BY-RAYS (/ ((D off-colour) 0) 1/4))
}|

@repl|{
> CC-BY-RAYS
20.0276531666... 
}|
}}

@frame{
You used @code{D} on something that is not a path.

@reply{
@code{D} does not care what its function means. Here the function consumes a colour and produces a height. Its slope is “height per unit of colour”. That is exactly what an aberration coefficient is.
}}

@frame{
And @code{D} went through @code{detuned}, into @code{glaser-h}, through a square root, a sine and two arctangents.

@reply{
It read my program. As in @Chapter[9].
}}

@frame{
The Ninth Commandment asks for a second way. Scherzer has one for colour too, and it is simpler than the last: along the paraxial axial ray, pile up twice the square of @code{k·h}.

@reply{
The same passenger trick, with a simpler passenger.

@scheme|{
; cc-law : [Number -> Number] -> Law
; for states (up z h dh c): the paraxial axial
; ray of the lens whose field on the axis is k,
; and the chromatic sum c piling up along it
(define ((cc-law k) y)
  (let* ((z (ref y 0))
         (h (ref y 1))
         (dh (ref y 2))
         (kz (k z)))
    (up 1
        dh
        (- (* (square kz) h))
        (* 2 (square (* kz h))))))

; glaser-cc-law : Number -> Law
(define (glaser-cc-law q)
  (cc-law (bell q)))

; cc-by-integral : Number Number Number -> Number
; the chromatic aberration coefficient of the
; Glaser lens of strength q, for an object at zo
; and its image at zi
(define (cc-by-integral q zo zi)
  (ref ((state-advancer glaser-cc-law q)
        (up zo 0 1 0) (- zi zo) 1e-13)
       3))
}|

@repl|{
> (cc-by-integral 3 -4 1/4)
20.0276531666... 
}|
}}

@frame{
And the theorem: 51/8 times π.

@reply{
@scheme|{
(define CC-EXACT (* 51/8 pi))

(check-within (cc-by-integral 3 -4 1/4)
              CC-EXACT
              1e-10)
(check-within CC-BY-RAYS CC-EXACT 1e-10)
}|

@repl|{
> CC-EXACT
20.02765316663493
}|

Three ways again, and this time all three agree to twelve figures.
}}

@frame{
Why is @code{CC-BY-RAYS} so much better than @code{cs-by-rays} was?

@reply{
@code{cs-by-rays} fired true rays with a stepper and then guessed the limit from two of them. Here the rays are exact formulas, and @code{D} takes the limit exactly. No steps, and no guessing.
}}

@frame{
Look at what piles up.

@reply{
Twice a square. So Cc is positive too, for every lens. Scherzer's Law again: faster electrons @emph{always} focus later, and no round lens can be built in which they focus sooner, to cancel it.
}}

@frame{
Now a subtle question. The chromatic miss is proportional to @code{a}. Double the ray and the miss doubles. Does it break the Law of Two Rays?

@reply{
It doubles when the ray doubles, so… no. For any one colour, the lens is a perfectly good Glaser lens, and the Law of Two Rays holds in it exactly.
}}

@frame{
Then why call it an aberration?

@reply{
Because the beam is a mixture. Each colour has its own image plane. The specimen can only be at one of them. Every other colour arrives a little early or a little late, and paints a little disc instead of a point.
}}

@frame{
So there are two different ways for an image to fail. The lens can be wrong for some rays of one colour, or right for each colour at a different place. Which blur grows faster as you open the aperture?

@reply{
The spherical miss goes as the cube of the angle. The chromatic one goes as the angle itself. With a wide cone, the cube wins and the blur is spherical. With a narrow cone, the chromatic blur is what is left.
}}

@frame{
How large is @code{d} in practice? You are told the spread of @emph{energy}: say 0.6 volts in 10 000. For slow electrons, energy goes as the square of momentum. If the momentum is off by a fraction @code{d}, by what fraction is its square off?

@reply{
@repl|{
> (square (+ 1 'd))
(+ 1 (expt d 2) (* 2 d))
}|

By @code{2·d}, and a @code{d} squared which is far too small to matter. So the fraction by which momentum is off is @emph{half} the fraction by which energy is off. Half of 0.6 over 10 000: three parts in a hundred thousand.
}}

@frame{
At ten thousand volts an electron is travelling at a fifth of the speed of light, and “half” is off by about one part in a hundred. @Chapter[21] has the correction. Last question, and it needs something from @Chapter[11]. Could a cleverer magnetic lens narrow the energy spread, so that the colours come back together?

@reply{
A magnetic field pushes across the motion, never along it. It cannot change any electron's speed. So whatever spread of energy leaves the source arrives at the specimen.
}}

@frame{
An invariant, named in @Chapter[11] before it was needed. Within Scherzer's rules, the only cures for colour are a better source, a higher voltage, or a filter that throws away the electrons of the wrong energy, with the usual price.

@reply{
Electrons. It is always electrons.
}}

@frame{
Your colleagues' Beamlet has two fields for this, @code{e} and @code{de}: the energy of the electrons in it, and how wide a band of energies it stands for. Now you know why they bothered.
}

@exercises{
@ex{20.1} Design @code{cc-at-image}, like @code{cs-at-image}. A ray leaves with momentum @code{a} and arrives with slope @code{b}; rewrite “minus M times Cc times @code{d} times @code{a}” in terms of @code{b}. Which power of the magnification appears? Evaluate it for our lens.

@ex{20.2} Scherzer's chromatic sum has a twin: pile up twice the square of @code{dh} instead of twice the square of @code{k·h}. Design @code{cc-law.v2} and its knob version, and show that it gives the same coefficient for the bell lens of strength 3, and for strength 3/2. (The proof corpus certifies 20.2665600622 for the latter.) Two different things pile up to the same total. Are the two rates equal at each place along the way?

@ex{20.3} What is the slope of the slope of @code{off-colour} at 0? Ask @code{D} twice. What does a non-zero answer say about the claim that the miss is “some constant times @code{d}”?

@ex{20.4} @emph{In your mind.} A microscope is run at 10 000 volts and then at 1000 volts, with the same source, and the lens current is lowered so that the strength @code{q} is the same. By what factor does @code{d} change? What happens to the chromatic blur at a given arrival slope?
}
