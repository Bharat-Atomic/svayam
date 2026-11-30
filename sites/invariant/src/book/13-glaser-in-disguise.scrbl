#lang little-opticist/book
@chapter[13]{Glaser in Disguise}

@lede{Three numbers with no steps at all, and a proof in three lines.}

@frame{
Yesterday you saw that the bell lens of strength @code{q}, watched by gaze and apparent height, is a uniform lens of stiffness 1 + @code{q}. What is the pace of that uniform lens?

@reply{
The square root of its stiffness.

@scheme|{
; pace : Number -> Number
; how fast the disguised ray of a Glaser lens of
; strength q swings: the k of its uniform lens
(check-expect (pace 3) 2)
(check-expect (pace 0) 1)
(define (pace q) (sqrt (+ 1 q)))
}|
}}

@frame{
Now write the axial ray itself. Start from what the watcher sees. What is the axial ray of a uniform lens of pace @code{w}?

@reply{
@code{(/ (sin (* w z)) w)}: @Chapter[8].
}}

@frame{
In the disguise, what plays the part of @code{z}?

@reply{
The gaze swept since the object: @code{(swept zo z)}.
}}

@frame{
That gives the apparent height. How do you get the real height back?

@reply{
Apparent height was the real height divided by my distance to the point. So I multiply by @code{(sqrt (+ 1 (square z)))}.
}}

@frame{
And yesterday's table said there was one more factor.

@reply{
The ratio came out as half the square root of 17. The half is the “over @code{w}” I already have, with @code{w} = 2. The square root of 17 was my distance to the object. So: multiply by my distance to the object as well.

@scheme|{
; glaser-h : Number Number -> [Number -> Number]
; the axial ray of the Glaser lens of strength q
; from an object at zo
(check-within ((glaser-h 3 -4) -4) 0 1e-12)
(check-within ((glaser-h 3 -4) -1) (h-traced -1) 1e-10)
(check-within ((glaser-h 3 -4) 0) (h-traced 0) 1e-10)
(check-within ((glaser-h 3 -4) 2) (h-traced 2) 1e-10)
(define ((glaser-h q zo) z)
  (* (sqrt (+ 1 (square zo)))
     (sqrt (+ 1 (square z)))
     (/ (sin (* (pace q) (swept zo z)))
        (pace q))))
}|

One line of arithmetic agrees with the professional stepper, to ten places.
}}

@frame{
At four places. And for one strength and one object. You know what to do about that.

@reply{
Choose nothing. But what should I ask? I cannot compare with @code{h-traced} for an unchosen strength.
}}

@frame{
What makes a function @emph{the} axial ray of a lens? Three facts, from Chapters 4 and 9.

@reply{
It starts on the axis. It starts with slope 1. And it obeys the lens equation: the slope of its slope is minus the stiffness times its height.

All three are things I can ask @code{D}.

@scheme|{
; glaser-h starts on the axis
(check-expect ((glaser-h 'q 'zo) 'zo) 0)

; glaser-h starts with slope 1
(check-expect ((D (glaser-h 'q 'zo)) 'zo) 1)

; glaser-h obeys the lens equation of the bell
(check-expect
 (+ ((D (D (glaser-h 'q 'zo))) 'z)
    (* ((bell-kk 'q) 'z) ((glaser-h 'q 'zo) 'z)))
 0)
}|

They pass.

They pass! With @code{q} unchosen, @code{zo} unchosen, @code{z} unchosen.
}}

@frame{
Say what that means.

@reply{
For every strength, every place of the object, and every point along the axis, my one line is exactly the axial ray of Glaser's lens. Not to ten places. Exactly. The machine took the slope of the slope of that tangle of sines and square roots and arctangents, added the stiffness times the tangle, and everything cancelled.
}}

@frame{
You have proved Glaser's theorem. What was the hard part?

@reply{
Guessing the line. Once I had the watcher, the proof was three @code{check-expect}s.
}}

@frame{
It is nearly always so. Now use the theorem. In disguise, when does the axial ray return to the axis?

@reply{
When the sine comes back to zero: the pace times the gaze swept is π. So the gaze of the image is the gaze of the object plus π over the pace.
}}

@frame{
And which point has a given gaze?

@reply{
The gaze was the arctangent of @code{z}, so @code{z} is the tangent of the gaze.
}}

@frame{
Always?

@reply{
No! If the sum reaches a quarter turn, I am looking parallel to the axis, and there is no such point. The lens is too weak to bring the ray back at all.

@scheme|{
; A MaybeNumber is one of:
; - #f
; - Number

; glaser-image : Number Number -> MaybeNumber
; where the Glaser lens of strength q images an
; object at zo; #f if it is too weak to
(check-within (glaser-image 3 -4) 1/4 1e-12)
(check-within (glaser-image 3/2 -4) .77786897543 1e-10)
(check-expect (glaser-image 1/10 -4) #f)
(define (glaser-image q zo)
  (let ((th (+ (gaze zo) (/ pi (pace q)))))
    (if (< th (/ pi 2)) (tan th) #f)))
}|
}}

@frame{
For strength 3 the pace is 2, so the gaze sweeps exactly a quarter turn between object and image. What does a quarter turn of the head do to the point you are looking at? Try a few.

@reply{
@repl|{
> (tan (+ (gaze 2) (/ pi 2)))
-0.5000000000000002
> (tan (+ (gaze -4) (/ pi 2)))
0.24999999999999986
> (tan (+ (gaze -10) (/ pi 2)))
0.1000000000000000... 
}|

From 2 to −1/2. From −4 to 1/4. From −10 to 1/10. A quarter turn takes @code{z} to minus one over @code{z}.

So the object at −4 has its image at 1/4. Exactly. Not .2499999999995.
}}

@frame{
There is your fraction. And the magnification? Think about the field ray G, in disguise.

@reply{
G in disguise is also a ray of the uniform lens. In @Chapter[8] every ray of a uniform lens was a mixture of a sine and a cosine of the pace times the distance. At the image, the pace times the gaze swept is π.
}}

@frame{
What happens to a sine when you add π to what is inside it? To a cosine?

@reply{
@repl|{
> (sin 1)
0.8414709848078965
> (sin (+ 1 pi))
-0.841470984807896...
> (cos 1)
0.5403023058681398
> (cos (+ 1 pi))
-0.540302305868139... 
}|

Both reverse their sign. Of course: π further along, a wave is doing the opposite of what it was doing. So any mixture of them reverses its sign.

At the image, the apparent height of @emph{every} ray is exactly the reverse of what it was at the object.
}}

@frame{
And the real height?

@reply{
G started at real height 1, which appeared as 1 over my distance to the object. At the image it appears as minus that. To get the real height back I multiply by my distance to the image.

@scheme|{
; glaser-mag : Number Number -> Number
; the magnification of the Glaser lens of
; strength q for an object at zo
; assume: the lens is strong enough to image it
(check-within (glaser-mag 3 -4) -1/4 1e-12)
(check-within (glaser-mag 3/2 -4) -.30727264603 1e-10)
(define (glaser-mag q zo)
  (- (/ (sqrt (+ 1 (square (glaser-image q zo))))
        (sqrt (+ 1 (square zo))))))
}|

Minus the ratio of my two distances. For us, the square root of 17/16 over the square root of 17: a quarter.
}}

@frame{
And the slope of the axial ray at the image?

@reply{
I do not need to compute it. The Law of the Determinant: one over the magnification. Minus four.
}}

@frame{
Three numbers, no steps. Now make the first fraction undeniable. When the pace is 2, the sine of twice an angle can be written with nothing but the tangent of the angle, and the tangent of your gaze is @code{z}. Carry out that algebra for our lens and the sines and arctangents disappear. This is what is left.

@scheme|{
; h-exact : Number -> Number
; the axial ray from -4 of the Glaser lens of
; strength 3, written without sine or gaze
(check-expect (h-exact -4) 0)
(check-expect (h-exact 1/4) 0)
(check-within (h-exact -1) ((glaser-h 3 -4) -1) 1e-12)
(check-within (h-exact 3) ((glaser-h 3 -4) 3) 1e-12)
(define (h-exact z)
  (/ (* (+ z 4) (- 1 (* 4 z)))
     (sqrt (* 17 (+ 1 (square z))))))
}|

@reply{
@code{(check-expect (h-exact 1/4) 0)}. With @code{check-expect}, and no symbols: an exact zero, because the square root of 289/16 is exactly 17/4. The image is at one quarter and that is the end of the matter.
}}

@frame{
I did the algebra for you. Do you trust me?

@reply{
I do not have to.

@scheme|{
(check-expect ((D h-exact) -4) 1)
(check-expect
 (+ ((D (D h-exact)) 'z)
    (* ((bell-kk 3) 'z) (h-exact 'z)))
 0)
}|

It starts with slope exactly 1 and it obeys the lens equation at every @code{z}. It @emph{is} the axial ray.
}}

@frame{
Your colleagues have this as a theorem, checked by a proof assistant, under the name @code{glaserTrue_q3}. You have now met it from three sides: by brute force, by turning your head, and by @code{D}.
}

@law["The Sixth Commandment."]{
When a problem is hard, change how you describe it, until it is one you have already solved.
}

@frame{
One more function, and this one is worth money. The operator of a microscope does not ask where the image falls. She has a specimen at a fixed place and turns a knob until the image falls on it. What does the knob change?

@reply{
The current in the coil, so the field, so the strength @code{q}. She needs the inverse: given the object and where the image must be, which strength?

The gaze swept must be π over the pace. So the pace is π over the gaze swept, and the strength is the pace squared, minus one.

@scheme|{
; strength-for : Number Number -> Number
; the strength at which a Glaser lens images an
; object at zo onto zi
(check-within (strength-for -4 1/4) 3 1e-12)
(check-within
 (glaser-image (strength-for -40 1) -40) 1 1e-9)
(define (strength-for zo zi)
  (- (square (/ pi (swept zo zi))) 1))
}|
}}

@frame{
In exercise 11.3 you found a strength by @code{find-zero}, tracing a ray for every guess. What does it cost now?

@reply{
Two arctangents and a division.
}}

@frame{
That is what a theorem is for. And this is the reason Glaser's lens is the one every opticist learns first: a lens with no edges, like a real one, that can be solved by turning your head.
}

@exercises{
@ex{13.1} Design @code{glaser-g}, the field ray. In disguise it is a mixture of a cosine and a sine of the pace times the gaze swept. The cosine has coefficient 1; the sine has coefficient minus @code{zo} over the pace. Undo the disguise as for @code{glaser-h}, but @emph{divide} by the watcher's distance to the object. Then prove with three symbolic @code{check-expect}s that it starts at height 1, starts level, and obeys the lens equation.

@ex{13.2} Set the strength to 0. There is no lens, so the axial ray from @code{zo} is the straight line @code{(- z zo)}. What does @code{((glaser-h 0 'zo) 'z)} print? If the machine does not reduce it to a straight line, check it at five numeric places instead. Either way you have verified that a straight line is a sine wave, to a watcher who turns her head.

@ex{13.3} Design @code{glaser-threshold}, which consumes the place of an object and produces the strength below which a Glaser lens forms no image of it at all.

@sketch|{
(check-within (glaser-threshold -4) .17630108 1e-8)
}|

@ex{13.4} @emph{In your mind, then on the machine.} A strong lens can swing the ray through the axis more than once before it leaves. Each crossing is an image. For an object at −4, at what strength does a second image first appear? Design @code{crossings}, which consumes a strength and an object place and counts the images.

@sketch|{
(check-expect (crossings 3 -4) 1)
(check-expect (crossings 4 -4) 2)
(check-expect (crossings 1/10 -4) 0)
}|
}
