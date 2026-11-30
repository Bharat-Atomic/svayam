#lang little-opticist/book
@chapter[22]{The Fine Print}

@lede{A theorem has a signature. Tonight we read what Scherzer's consumes.}

@frame{
Recite Scherzer's Law.

@reply{
The aberrations of a round lens are sums of squares. They cannot be zero and cannot be negative.
}}

@frame{
And the Tenth Commandment.

@reply{
To beat Scherzer, break one of his assumptions, on purpose and by name.
}}

@frame{
Tonight we learn the names. Someone hands you a function and tells you it always produces a positive number. What do you ask first?

@reply{
What it consumes. A function promises nothing about an argument outside its signature.
}}

@frame{
A theorem is a function of that kind. Write the signature of Scherzer's, as @Chapter[19] left it with you.

@reply{
@sketch|{
; scherzer : Lens -> PositiveNumber
}|

That is too generous. “Lens” is not a data definition. It is a word.
}}

@frame{
Then do step 1 of the recipe. I shall read the conditions out of Harald Rose's textbook, in his order. The fields do not change in time. The fields are the same after any turn about the axis. There is no charge in the space where the beam flies. The object and the image are real, and no electron reverses its motion along the axis.

@reply{
@sketch|{
; A ScherzerLens is a lens that is all of:
; - static:  its fields do not change in time
; - round:   a turn about the axis changes nothing
; - empty:   no charge where the beam flies
; - one-way: real object, real image, and no
;            electron turns back along the axis

; scherzer : ScherzerLens -> PositiveNumber
}|

It is not an itemization. An itemization says “one of”, and this says “all of”. A lens must pass four tests to be a ScherzerLens. To stop being one, it need fail only one.
}}

@frame{
That is the Tenth Commandment: step 1 of the design recipe, turned on somebody else's function. Is @code{(kick 0 r)} a ScherzerLens?

@reply{
Static, round, empty. But it forms no image, so the fourth line fails. Which is as well: its aberration is zero, and the theorem says zero is impossible.
}}

@frame{
Four lines, so four ways out. Scherzer proved the theorem in 1936. In 1947 he published a way round each of his own conditions.

@reply{
He built the wall, and eleven years later he drew four doors in it.
}}

@frame{
Break @emph{one-way}. What must be built?

@reply{
Something that sends the electrons back the way they came. A mirror?
}}

@frame{
Rempfer and Mauck, 1985. Could your programs follow an electron through one?

@reply{
No. Every state since @Chapter[10] begins with @code{z}, and @code{z} is the clock. An electron that turns back crosses the same @code{z} twice. My clock would have to run backwards.
}}

@frame{
Break @emph{empty}.

@reply{
Put charge where the beam is. But charge must sit on something.
}}

@frame{
On a thin foil, and the beam goes through the foil. Typke, 1972. The electrons scattered in it, and the scattering undid whatever the correction gained. Break @emph{static}.

@reply{
Fields that change while the electron is inside them. Then two electrons that arrive at different moments meet two different lenses. The beam would have to come in pulses, timed to the field. And my states have no time in them. Only @code{z}.
}}

@frame{
Schönhense and Spieker, 2002. Break @emph{round}.

@reply{
Fields that a turn about the axis does change: the poles of @Chapter[19]. A ray has been one height and one slope. A field that is not round has a left and a right, so the state needs a second direction. One data definition changes. I can see nothing else that must.
}}

@frame{
Rose calls that door the most successful, and it is the one we take. But first, three remarks about the wall, because it was never what it was said to be.

“Cannot be zero and cannot be negative.” Positive, then. Is positive large?

@reply{
No. One millionth is positive.
}}

@frame{
Walter Glaser made that objection in a note at the back of his textbook of 1952. To call the error unavoidable in principle, he wrote, is unjustified until somebody proves a floor: a number greater than zero that no lens can go below.

@reply{
He had a stake in it?
}}

@frame{
In 1940 he had published a field free of spherical aberration. In the same book he concedes what became of it: it was shown to be too weak to form an image.

@reply{
I designed that lens in @Chapter[1]. It is @code{(kick 0 r)}.
}}

@frame{
His own bell does have a floor, and his book prints it. For a source far away, with @code{k}² his letter for our strength @code{q}, and @code{d} his half-width:

@sketch|{
C/d = [ πk²/(4(k²+1)^(3/2))
        − (1/8)·((4k²−3)/(4k²+3))·sin(2π/√(k²+1)) ]
      / sin⁴(π/√(k²+1))
}|

@reply{
The square root of @code{k}² + 1 is @code{(pace q)}, from @Chapter[13]. An example by hand, at strength 3. The pace is 2. The sine of 2π over 2 is the sine of π: zero, so the second term goes. The sine of π over 2 is 1. What is left is 3π over 4 times 8.

@scheme|{
; glaser-cs-far : Number -> Number
; the spherical aberration coefficient, in
; half-widths and referred to the image, of a
; Glaser lens of strength q with its object far away
(check-within (glaser-cs-far 3) (* 3/32 pi) 1e-12)
(define (glaser-cs-far q)
  (let ((w (pace q)))
    (/ (- (/ (* pi q) (* 4 (cube w)))
          (* 1/8
             (/ (- (* 4 q) 3) (+ (* 4 q) 3))
             (sin (/ (* 2 pi) w))))
       (expt (sin (/ pi w)) 4))))
}|
}}

@frame{
You have typed a formula out of a book printed in 1952. The Ninth Commandment.

@reply{
A second way. @Chapter[19]'s @code{cs-by-integral} piles up Scherzer's sum and has never heard of this formula. I put the object 4000 half-widths away and refer the coefficient to the image.

@scheme|{
(check-within
 (cs-at-image
  (cs-by-integral 3 -4000 (glaser-image 3 -4000))
  (glaser-mag 3 -4000))
 (glaser-cs-far 3)
 1e-4)
}|

It passes. Glaser could integrate, and I can copy.
}}

@frame{
Now look for the floor.

@reply{
@repl|{
> (map glaser-cs-far (list 1 3 5 7 9 20))
(list
 0.7356...
 0.2945...
 0.2566...
 0.2525...
 0.2571...
 0.3085...)
}|

It falls, turns near 7, and rises again. It never goes below a quarter.
}}

@frame{
Glaser's table has 0.294 at 3 and a flat minimum of 0.252 near 7. For his own family the floor is a quarter of a half-width.

@reply{
Then the floor is a length, and I can make the half-width small.
}}

@frame{
With what field?

@reply{
@repl|{
> (peak-field 7 .002 10000)
0.8965...
> (peak-field 7 .0005 10000)
3.586...
}|

At two millimetres, .9 tesla. At half a millimetre, 3.6 tesla, and @Chapter[21] said iron stops helping at about two. So the floor is not in Scherzer's theorem. It is in the iron.
}}

@frame{
The theorem alone is no wall. The theorem and the materials together are. The second remark. Two years before the theorem, in 1934, Brüche and Scherzer wrote the first textbook of electron optics. For a short weak lens it works out how far the focus of an outer ray shifts, and the answer is a sum whose terms are squares.

@reply{
So outer rays always cross early. The theorem is on the page.
}}

@frame{
The squares are on the page. The conclusion is not. A later section says that objectives practically free of error appear possible in principle, and that whether they are built is not least a question of economics.

@reply{
He looked at a sum of squares and saw a budget.
}}

@frame{
For two years. What does that say about a passing test?

@reply{
That a fact can sit in my own file and I can fail to read it. The squares in @code{cs-law} were on my screen for a whole frame before you asked what each term was.
}}

@frame{
The third remark. After 1947 the door marked @emph{round} stayed shut for almost fifty years. Correctors with many poles were built in Germany, in England by Hardy in 1967, in America by Beck in 1977. Rose's word for the results is “disappointing”. In the 1980s the attempts stopped.

@reply{
The principle was wrong?
}}

@frame{
The principle was right. A corrector has many elements, each must sit where the theory puts it, and nobody could hold them there by hand.

@reply{
So it was Scherzer's wall for eleven years. After that it was a wall of screwdrivers.
}}

@frame{
One observation outlived the failures. In 1979 Beck noticed that the spherical aberration of sextupoles, elements with six poles, has the opposite sign to a round lens's. Rose published a symmetric corrector made of them in 1981, and again in 1990. Haider began to build it in Heidelberg in 1992. In 1998 Haider, Rose, Uhlemann, Kabius and Urban corrected a microscope of 200 000 volts with it. A year later Krivanek, Dellby and Lupini corrected one of 100 000 volts by a second road, with quadrupoles and octupoles.

@reply{
What changed between the 1980s and 1998?
}}

@frame{
The alignment was given to a computer. Now: which condition do we break?

@reply{
Round. On purpose.
}}

@frame{
And what is the first step?

@reply{
The first step is always the same. The state.
}}

@snack{Make tea. Tomorrow needs two hands.}

@exercises{
@ex{22.1} @code{glaser-cs-far} turns “near 7”. Find where, with @code{find-zero} on its slope, @code{(D glaser-cs-far)}, between 5 and 9. How much lower is the floor there than at 7? Why does Glaser's table call the minimum flat?

@ex{22.2} @emph{In your mind.} A column of two ScherzerLenses, with a real image between them, is a ScherzerLens. What does the theorem say about the sign of each coefficient, and so about the sign of the whole? A maker of glass lenses cancels the error of one lens with the error of another. Which line of the data definition keeps you from doing the same?

@ex{22.3} Where is the image when the coefficient is at its floor? Compute @code{(glaser-image 7 -4000)}. Where must the specimen sit, relative to the lens?

@ex{22.4} @emph{In your mind.} For each of the three doors we did not take, name the data definition from Chapters 1 to 21 that would have to change first, and say what would be added to it.
}
