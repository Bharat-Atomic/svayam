#lang little-opticist/book
@chapter[12]{The Watcher}

@lede{Someone stands beside the lens and turns her head. That is all it takes.}

@frame{
Yesterday a great deal of arithmetic gave you 1/4, −1/4 and −4. Today we look for the reason. Come and stand beside the lens: one half-width away from the axis, level with the centre of the bell. You are looking straight at the centre. Now look at the point @code{z} = 1 on the axis instead. Through what angle did you turn your head?

@reply{
I am 1 away from the axis, and the point is 1 along it. One across and one along: half of a right angle.
}}

@frame{
We shall measure angles the way the sine and cosine of this language do: a half turn is π. So a right angle is π/2, and half of one is π/4. Now the point at any @code{z}.

@reply{
I am 1 from the axis and the point is @code{z} along it. The tangent of the angle is @code{z} over 1. So the angle is @code{(atan z)}.
}}

@frame{
Call it the @emph{gaze}.

@reply{
@scheme|{
; gaze : Number -> Number
; the angle through which a watcher, one
; half-width to the side of the lens centre,
; turns her head to look at z on the axis
(check-expect (gaze 0) 0)
(check-within (gaze 1) (/ pi 4) 1e-12)
(check-within (gaze -1) (/ pi -4) 1e-12)
(define (gaze z) (atan z))
}|
}}

@frame{
The axis is infinitely long. How far must you turn your head to see all of it?

@reply{
@repl|{
> (gaze 10)
1.4711276743037345
> (gaze 1000)
1.5697963271282298
> (/ pi 2)
1.5707963267948966
}|

Looking further and further to the right, my gaze creeps toward a quarter turn but never gets there: I would be looking parallel to the axis. The same to the left. So the whole infinite axis fits into half a turn of my head.
}}

@frame{
What is the gaze of the object at −4? Of the image at 1/4?

@reply{
@repl|{
> (gaze -4)
-1.3258176636680326
> (gaze 1/4)
0.24497866312686414
> (- (gaze 1/4) (gaze -4))
1.5707963267948968
}|

That last number is π/2. From where I stand, the object and its image are exactly a quarter turn apart.
}}

@frame{
We shall want that difference often.

@scheme|{
; swept : Number Number -> Number
; how far the gaze turns from zo to z
(check-within (swept -4 1/4) (/ pi 2) 1e-12)
(define (swept zo z) (- (gaze z) (gaze zo)))
}|

Hold the quarter turn in your mind. Now the second half of the costume. Things far away look small. How far are you from the point @code{z} on the axis?

@reply{
One across and @code{z} along: @code{(sqrt (+ 1 (square z)))}.
}}

@frame{
So a ray at height @code{h} above the point @code{z} appears to you to have height @code{h} divided by that distance. Call it the @emph{apparent height}.

@reply{
@scheme|{
; apparent : Number Number -> Number
; a height h above the point z on the axis,
; as it looks to the watcher
(check-expect (apparent 0 10) 10)
(check-expect (apparent 3/4 10) 8)
(define (apparent z h)
  (/ h (sqrt (+ 1 (square z)))))
}|

At @code{z} = 3/4 I am 5/4 away, so a height of 10 looks like 8.
}}

@frame{
Now watch the axial ray go by. For several @code{z}, tabulate two things: how far your gaze has swept since the object, and the apparent height of H there.

@reply{
@scheme|{
; watched : Number -> (list Number Number)
; for the axial ray from -4 in the lens of
; strength 3: the gaze swept and the apparent
; height when it passes z
(define (watched z)
  (list (swept -4 z)
        (apparent z (h-traced z))))
}|

@repl|{
> (watched -3)
(list 0.0767718... 0.3152963...)
> (watched -2)
(list 0.2186689... 0.8731282...)
> (watched -1)
(list 0.5404195... 1.8190171...)
> (watched 0)
(list 1.3258176... 0.9701425...) 
}|
}}

@grid{
@code{z} | gaze swept | apparent height
−4 | 0 | 0
−3 | .0768 | .3153
−2 | .2187 | .8731
−1 | .5404 | 1.8190
0 | 1.3258 | .9701
1/4 | 1.5708 | 0
}

It starts at zero, rises, and comes back to zero when the gaze has swept π/2.

@frame{
A function that starts at zero, rises, and returns to zero. You met one in @Chapter[8].

@reply{
The sine. But the sine returns to zero at π, and this returns at π/2.
}}

@frame{
And which lens in @Chapter[8] had a ray that returned at π/2?

@reply{
@code{always-4}. Stiffness 4, pace 2. Its axial ray was @code{(/ (sin (* 2 z)) 2)}.

Can that be right? If the apparent height is some multiple of the sine of @emph{twice} the gaze swept, then dividing one by the other should give the same number every time.

@repl|{
> (define (ratio z)
    (/ (apparent z (h-traced z))
       (sin (* 2 (swept -4 z)))))
> (map ratio (list -3 -2 -1 0))
(list
 2.06155281...
 2.06155281...
 2.06155281...
 2.06155281...)
}|

The same number, four times, to nine figures.
}}

@frame{
Does 2.06155281 smell of anything?

@reply{
Twice it is 4.1231. The square of that is… 17. It is half the square root of 17.

@repl|{
> (/ (sqrt 17) 2)
2.0615528128088303
}|

And the square root of 17 is my distance from the object: one across, four along.
}}

@frame{
Say what you have found.

@reply{
The Glaser lens of strength 3 has no edges and a stiffness that changes at every @code{z}. But if I describe each point by my gaze, and each height as it appears to me, then the axial ray is the axial ray of a uniform lens of stiffness 4, scaled by a constant. The plainest lens there is.

Glaser's bell is @code{always-4}, in disguise.
}}

@figure["disguise.svg"]{The axial ray of the Glaser lens of strength 3, redrawn: the gaze swept across, the apparent height up. The points of the table lie on a pure sine wave that returns to zero after a quarter turn.}

@frame{
Why 4?

@reply{
The strength was 3. Is it the strength plus one?
}}

@frame{
Test your guess. In exercise 11.1 the strength was 3/2.

@reply{
Then the disguised stiffness would be 5/2, the pace its square root, and the wave returns to zero when the gaze has swept π over that. Let me find the image by brute force and see how far the gaze sweeps to reach it.

@repl|{
> (define zi
    (find-zero
     (lambda (z)
       (state-x (glaser-ray 3/2 (up -4 0 1) z)))
     0 2))
> zi
0.7778689754...
> (swept -4 zi)
1.9869176531...
> (/ pi (sqrt 5/2))
1.9869176531... 
}|

The same! It is the strength plus one.
}}

@law["Glaser's Law."]{
Describe each point of the axis by the watcher's gaze, and each height as it appears to her. Then every ray of the bell lens of strength q is a ray of the uniform lens of stiffness 1 + q.
}

@frame{
And where does the 1 come from? What if the strength is 0?

@reply{
Then there is no lens, and rays are straight lines. The law says a straight line, in disguise, is a wave of pace 1. Even empty space looks like a lens to the watcher?
}}

@frame{
Think of a straight line passing by you, parallel to the axis and a little above it. At first it is far to your left: how high does it appear?

@reply{
Small, because it is far away. Then it comes near and looks large. Then it goes off to my right and looks small again. Its apparent height swells and shrinks once as my head turns through half a turn.
}}

@frame{
That is half a wave, in a gaze of π: pace 1. Exercise 13.2 will let you check it exactly. The magnetic field only quickens a swing that was already there.

@reply{
So that is what a circle was doing inside a lens. The π was the watcher's head turning.
}}

@frame{
You have found Glaser's Law by looking. You have not proved it: four points on a curve, and one other strength. Tomorrow you turn it into functions, and then @code{D} will prove it for every strength there is.
}

@snack{Have something sweet. Tomorrow is the best day.}

@exercises{
@ex{12.1} Add @code{z} = −1/2 and @code{z} = 1/8 to the table, and check that @code{ratio} gives the same number there.

@ex{12.2} At what @code{z} does the apparent height of H peak? Find the gaze swept at the peak first, from what you know about the sine, and then turn it back into a @code{z}. Check with @code{watched}.

@ex{12.3} Do the same experiment for the field ray G: tabulate the gaze swept and the apparent height of @code{g-traced}. It starts at an apparent height of 1 over the square root of 17, not at zero. Which old friend is it, mostly? Is it only that one?

@ex{12.4} @emph{In your mind.} For a lens of strength 8, what is the disguised stiffness, and the pace? Through what gaze does the watcher turn between the object and the first image? If the object is very far to the left, about where is that image?
}
