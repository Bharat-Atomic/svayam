#lang little-opticist/book
@chapter[19]{What the Straight Line Forgot}

@lede{One number, measured two ways, that no round lens can make zero.}

@frame{
Yesterday three true rays missed the image point. Fire two of them again, and one in between, and look at the misses side by side.

@reply{
@repl|{
> (landing .01)
-2.641...e-5
> (landing .02)
-0.0002120...
> (landing .04)
-0.001720... 
}|
}}

@frame{
What does the Law of Two Rays say about doubling a ray?

@reply{
Everything about it doubles. The landing height should double, though twice zero is zero.
}}

@frame{
And what do these do?

@reply{
@repl|{
> (/ (landing .02) (landing .01))
8.028...
> (/ (landing .04) (landing .02))
8.114... 
}|

Eight times, not twice. Eight is two times two times two. When the momentum doubles, the miss grows as its @emph{cube}.
}}

@frame{
So here is something that breaks the Law of Two Rays. Where have you seen a lens do that?

@reply{
@code{bad-kick}, in @Chapter[4]: the lens that lowered the slope by the @emph{square} of the height. This is a real lens doing something of the same kind.
}}

@frame{
Opticists have a word for whatever does that.
}

@law["The Eighth Commandment."]{
An aberration is a departure from the Law of Two Rays. To find one, look for what does not double when the ray doubles.
}

@frame{


@reply{
And this particular one?
}}

@frame{
@emph{Spherical aberration.} The name is inherited from glass lenses with spherical faces, and has nothing to do with our field. It is measured by a number, the @emph{coefficient of spherical aberration}, written Cs, defined so that the miss at the image is the magnification, times Cs, times the cube of the momentum the ray set out with.

@reply{
Then I can measure it with one ray: divide the miss by the magnification, which is −1/4, and by the cube.

@scheme|{
; cs-by-ray : Number -> Number
; the spherical aberration coefficient of the
; Glaser lens of strength 3 with its object at
; -4, as one true ray of momentum a measures it
(define (cs-by-ray a)
  (/ (landing a) (* -1/4 (cube a))))
}|

@repl|{
> (cs-by-ray .04)
107.53...
> (cs-by-ray .02)
106.01...
> (cs-by-ray .01)
105.64... 
}|

About 105. But the three rays do not agree. Which one is right?
}}

@frame{
None of them. The cube is only the first thing the straight line forgot; beyond it there is a fifth power, and a seventh. The coefficient is what your measurements approach as the ray becomes gentle. Are they approaching something?

@reply{
107.53, 106.01, 105.64. The steps are 1.52, then .37. Each halving of the momentum brings a step about a quarter of the last. I have been here before, in @Chapter[7]: if it goes on that way, the steps still to come add up to a third of the last one. A third of .37 is .12. So about 105.52.
}}

@frame{
You did that sum by eye. Do it by algebra. If the error quarters each time you halve, then the worse measurement is off by four times as much as the better one.

@reply{
Call the true value T and the better one's error @code{e}. The better measurement is T + @code{e}. The worse is T + 4@code{e}.

Four times the better is 4T + 4@code{e}. Subtract the worse: 3T is left, and the errors are gone. Divide by three.

@scheme|{
; cs-by-rays : Number -> Number
; the same coefficient from two true rays, of
; momentum a and 2a, combined so that the part
; of the miss that goes as the fifth power cancels
(define (cs-by-rays a)
  (/ (- (* 4 (cs-by-ray a)) (cs-by-ray (* 2 a)))
     3))
}|

@repl|{
> (cs-by-rays .01)
105.51... 
}|
}}

@frame{
That is a measurement, made by firing electrons at a wall and seeing where they hit. In @Chapter[13] you learned what is better than a measurement. Is there a way to get Cs with no true rays at all?

@reply{
Glaser's lens had a disguise. Does the aberration?
}}

@frame{
In 1936 Otto Scherzer found that it does, for every round magnetic lens. The coefficient is a sum piled up along the @emph{paraxial} axial ray, the plain H of @Chapter[11]. At each place you need only @code{h}, its slope @code{dh}, the field @code{k}, and the slope of the field. This is what piles up, per unit length. Half of the sum of three terms:

@itemlist[
@item{twice the fourth power of @code{k·h};}
@item{the square of @code{h}, times the square of: @code{h} times the slope of @code{k}, plus @code{dh} times @code{k};}
@item{the square of @code{k·h·dh}.}
]

@reply{
Something that piles up along the ray, at a rate that depends on the state. In @Chapter[10] you promised passengers. I add a fourth number to the state and a fourth rate to the law. And the slope of @code{k} is @code{(D k)}.

@scheme|{
; cs-law : [Number -> Number] -> Law
; for states (up z h dh c): the paraxial axial
; ray of the lens whose field on the axis is k,
; and Scherzer's sum c piling up along it
(define ((cs-law k) y)
  (let* ((z (ref y 0))
         (h (ref y 1))
         (dh (ref y 2))
         (kz (k z))
         (dkz ((D k) z)))
    (up 1
        dh
        (- (* (square kz) h))
        (* 1/2
           (+ (* 2 (expt (* kz h) 4))
              (* (square h)
                 (square (+ (* h dkz) (* dh kz))))
              (square (* kz h dh)))))))
}|
}}

@frame{
For the professional stepper you need a knob.

@reply{
The strength again.

@scheme|{
; glaser-cs-law : Number -> Law
(define (glaser-cs-law q)
  (cs-law (bell q)))

; cs-by-integral : Number Number Number -> Number
; the spherical aberration coefficient of the
; Glaser lens of strength q, for an object at zo
; and its image at zi
(define (cs-by-integral q zo zi)
  (ref ((state-advancer glaser-cs-law q)
        (up zo 0 1 0) (- zi zo) 1e-13)
       3))
}|

@repl|{
> (cs-by-integral 3 -4 1/4)
105.517525958... 
}|

It agrees with the true rays. And it never left the axis: it only followed H.
}}

@frame{
Does 105.517525958 smell of anything?

@reply{
Not to me.
}}

@frame{
Nor to anyone. But your colleagues carried out Scherzer's sum for this lens with pencil, paper and a proof assistant. Their theorem says the coefficient is exactly 102/5 plus 867/32 times π.

@reply{
@scheme|{
(define CS-EXACT (+ 102/5 (* 867/32 pi)))

(check-within (cs-by-integral 3 -4 1/4)
              CS-EXACT
              1e-10)
(check-within (cs-by-rays .01) CS-EXACT 2e-3)
}|

@repl|{
> CS-EXACT
105.51752595819846
}|

My sum agrees to twelve figures. My two rays agree to five.

So I have the same number three ways. From true rays, which know nothing of Scherzer. From Scherzer's sum, which knows nothing of true rays. And from a proof, which did no arithmetic at all.
}}

@law["The Ninth Commandment."]{
Compute every number that matters in two ways that share as little as possible.
}

@frame{
Your colleagues' wishlist has a function called @code{Aberration_Coefficients}, with an argument @code{Method} that is one of @code{Scherzer_Integral} or @code{Ray_Tracer}. Why would anyone want both?

@reply{
For this. The sum is fast and precise but it is a formula someone derived, and I typed it. The rays are slower and rougher, but they come straight from the Hamiltonian. If they agree, I believe both.
}}

@frame{
They also certify the lens of strength 3/2: its coefficient lies between 103.47103754630 and 103.47103754634.

@reply{
@repl|{
> (cs-by-integral 3/2 -4 (glaser-image 3/2 -4))
103.471037546... 
}|

@scheme|{
(check-within
 (cs-by-integral 3/2 -4 (glaser-image 3/2 -4))
 103.47103754632
 3e-11)
}|

Inside their interval.
}}

@frame{
Now look hard at the three terms that pile up. What kind of thing is each?

@reply{
A fourth power. A square times a square. A square. None of them can be negative, whatever the lens, whatever the ray.

So the sum can only grow. Cs is positive. Always?
}}

@frame{
For every lens that is round, steady in time, with no charge or current where the beam flies, and through which the electrons never turn back. That is Scherzer's theorem, and it is the central fact of electron optics.
}

@law["Scherzer's Law."]{
The spherical aberration of a round lens is a sum of squares. It cannot be zero and it cannot be negative.
}

@frame{


@reply{
Why is that so terrible? Every number has to be something.
}}

@frame{
A maker of glass lenses has the same trouble with one lens. She cures it by adding a second lens whose aberration has the opposite sign. What can you add?

@reply{
Another round magnetic lens. Whose Cs is also positive. Nothing I am allowed to build has the other sign.
}}

@frame{
For sixty years that was the wall every electron microscope stood against. What does the @emph{sign} mean for the rays? The magnification is negative, the momentum was positive, Cs is positive.

@reply{
So the miss is negative: the steep ray arrives below the axis. It came from above, so it has already crossed. Steep rays cross the axis @emph{before} the image plane, and the steeper, the sooner. The lens is too strong for them.

As yesterday's two reasons said: the square root, and the stronger field away from the axis.
}}

@figure["caustic.svg"]{Rays near the image plane, drawn from the cube law with the slopes greatly exaggerated. Gentle rays cross the axis at the image; steeper ones cross earlier. Nowhere do they all meet.}

@frame{
And which part of a column contributes most to the sum? Look at the powers of @code{h}.

@reply{
Every term has @code{h} to the fourth power in all, counting @code{dh} as one. So what matters is where the beam is @emph{wide} inside a strong field. A lens the beam passes through as a thin pencil adds almost nothing.
}}

@frame{
In a microscope that is the last lens, the @emph{objective}, where the beam is widest just before it is brought to its final point. Designers spend their effort there. One last conversion. Cs as we defined it multiplies the cube of the momentum at the @emph{object}. An operator thinks about the slope with which rays arrive at the @emph{specimen}.

@reply{
By the Law of the Determinant, a ray that leaves with momentum @code{a} arrives with slope @code{a} over the magnification. So @code{a} is the magnification times the arriving slope @code{b}. The miss is M times Cs times the cube of M times @code{b}: M to the fourth, times Cs, times @code{b} cubed.

@scheme|{
; cs-at-image : Number Number -> Number
; a spherical aberration coefficient, referred to
; the slopes at the image instead of the object
(check-expect (cs-at-image 256 -1/4) 1)
(define (cs-at-image cs m) (* (expt m 4) cs))
}|

@repl|{
> (cs-at-image CS-EXACT -1/4)
0.4121778... 
}|

A fearsome 105 half-widths at the object is .41 half-widths at the image.
}}

@frame{
And if the half-width is two millimetres, and rays arrive at slopes up to one hundredth?

@reply{
.41 times 2 millimetres is .82 millimetres. Times the cube of a hundredth, which is a millionth: .82 millionths of a millimetre. Under a nanometre.
}}

@frame{
A few atoms wide. That is the scale at which this number matters, and why people fought it for sixty years.

@reply{
How did they win?
}}

@frame{
Read Scherzer's Law again, with its conditions. Round. Steady. Empty. No turning back. A theorem is only as strong as its hypotheses.
}

@law["The Tenth Commandment."]{
To beat Scherzer, break one of his assumptions, on purpose and by name.
}

@frame{
The correctors in the best microscopes today break @emph{round}: they use fields with four, six and eight poles around the axis. Others use mirrors, which break @emph{no turning back}. Your colleagues' corpus contains proofs that each escape really is one. That is another book.
}

@exercises{
@ex{19.1} Check your claim about @code{cs-by-rays}: compute it for @code{a} = .02 and .01 and see how fast it closes in on @code{CS-EXACT}. What power of @code{a} does the remaining error seem to go as? What else limits you? (Exercise 18.4.)

@ex{19.2} Design @code{scherzer-terms}, which consumes @code{k}, the slope of @code{k}, @code{h} and @code{dh} at one place and produces a list of the three terms. Then call it with four @emph{symbols}. Can the machine tell you that each term is never negative? Can you?

@ex{19.3} @emph{In your mind, then on the machine.} Keep the image at 1/4 but move the object away, to −8 and then −40, choosing the strength each time with @code{strength-for}. The coefficient at the object grows enormously. What happens to @code{cs-at-image}? Which of the two numbers should a designer watch?

@ex{19.4} Scherzer's sum works for any lens, not only Glaser's. Use @code{cs-law} with your own @code{rk4-step} on a uniform lens of pace 1 and length π (a field with edges: @code{k} is 1 and its slope is 0). You know @code{h} and @code{dh} there exactly, so you can also add the sum up by @code{definite-integral}. Do the two agree?
}
