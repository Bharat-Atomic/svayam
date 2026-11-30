#lang little-opticist/book
@chapter[14]{The Turn}

@lede{We look down from the turntable, and learn to add up a function.}

@frame{
Since @Chapter[11] you have been riding a turntable. It is time to ask how far it has turned. Here is the rest of the law I asked you to trust.
}

@law["The Law of the Round Lens, third half."]{
The turntable turns about the axis at the rate k: over a short stretch dz of the axis, it turns through the angle k times dz.
}

@frame{


@reply{
The rate is @code{k}, not the stiffness @code{kk}?
}}

@frame{
The focusing uses the field twice. The turning uses it once. Suppose for a moment that @code{k} were the same all along, say 2, and the flight were 3 units long. How far would the table turn?

@reply{
Two per unit, for three units: 6.
}}

@frame{
In the bell lens @code{k} is different at every place. Now what?

@reply{
Cut the flight into slices, as in @Chapter[7]. In each slice @code{k} is nearly steady, so the table turns by @code{k} at the middle of the slice, times the length of the slice. Add up all the slices.
}}

@frame{
Design it for any rate function, not only @code{k}.

@reply{
@scheme|{
; integrate :
;   [Number -> Number] Number Number N -> Number
; what piles up between a and b at the rate f:
; the sum, over n slices, of f at the middle of
; the slice times the length of the slice
(check-expect (integrate (lambda (z) 2) 0 3 10) 6)
(check-expect (integrate (lambda (z) z) 0 4 10) 8)
(define (integrate f a b n)
  (define dz (/ (- b a) n))
  ; N -> Number
  ; what piles up in slice number i
  (define (piece i)
    (* dz (f (+ a (* (+ i 1/2) dz)))))
  (foldl + 0 (build-list n piece)))
}|
}}

@frame{
Explain your second example.

@reply{
The rate grows steadily from 0 to 4. On a graph that is a triangle, 4 wide and 4 high, and what piles up is its area: 8. Each slice is a thin strip of the graph, and its piece is the area of the strip.

So @code{integrate} measures the area under the graph of @code{f}.
}}

@frame{
Adding up a function, slice by slice, is the second idea of the calculus. Is your sum exact?

@reply{
For a steady rate and a steadily growing rate it was. Let me try a rate that bends.

@repl|{
> (integrate square 0 3 10)
3591/400
> (integrate square 0 3 100)
359991/40000
> (integrate square 0 3. 1000)
8.9999977... 
}|

8.9775, then 8.999775, then 8.9999977. Closing in on 9. The misses are .0225, .000225 and .0000023: ten times the slices, a hundredth of the miss.
}}

@frame{
So doubling the slices would…

@reply{
Quarter it. Order 2, like @code{slice-lens}, and for the same reason I suppose: both use the middle of the slice.
}}

@frame{
As with steppers, @code{sicm} has a professional that takes the error you want instead of a number of slices.

@reply{
@repl|{
> (definite-integral square 0 3 1e-12)
9.0
> (definite-integral cos 0 1 1e-12)
0.841470984807896...
> (sin 1)
0.8414709848078965
}|

Nine. And what piles up from 0 to 1 at the rate @code{cos} is @code{(sin 1)}.
}}

@frame{
Why should it be the sine?

@reply{
@code{D} of the sine is the cosine: the sine @emph{grows} at the rate cosine. So if I pile up at the rate cosine, starting from nothing at 0, I get the sine.

@code{D} asks how fast something is growing. @code{integrate} adds up the growing. One undoes the other!
}}

@frame{
People call that the fundamental theorem of the calculus. To you it is a pair of tests.

@scheme|{
(check-within (definite-integral cos 0 1 1e-12)
              (sin 1) 1e-11)
(check-within (definite-integral (D square) 0 3 1e-12)
              (square 3) 1e-11)
}|

Now turn the table.

@reply{
@scheme|{
; turn-traced : Number -> Number
; how far the turntable of the Glaser lens of
; strength 3 has turned between -4 and z
(define (turn-traced z)
  (definite-integral (bell 3) -4 z 1e-13))
}|

@repl|{
> (turn-traced 1/4)
2.72069904635132... 
}|

Is that a lot?
}}

@frame{
The units are those of your gaze: a half turn is π.

@reply{
2.72 out of 3.14: most of a half turn. In degrees, 2.72 times 180 over π: about 156.
}}

@frame{
Does 2.7206990463 smell of anything?

@reply{
Not a fraction. But the last two chapters taught me to think about the watcher. @code{k} is the square root of @code{q} over @code{(+ 1 (square z))}. Is there a function whose slope is one over @code{(+ 1 (square z))}? If there were, piling up @code{k} would give the square root of @code{q} times that function.
}}

@frame{
Ask @code{D} about the gaze.

@reply{
@repl|{
> ((D gaze) 'z)
(/ 1 (+ 1 (expt z 2)))
}|

There it is. The slope of the gaze is the bell!

@scheme|{
(check-expect ((D gaze) 'z)
              (/ 1 (+ 1 (square 'z))))
(check-expect (* (sqrt 'q) ((D gaze) 'z))
              ((bell 'q) 'z))
}|

So the rate at which the table turns is the square root of @code{q} times the rate at which the watcher turns her head. They turn in step. And then what piles up is the square root of @code{q}, times the gaze swept.

@scheme|{
; glaser-turn : Number Number -> Number
; the angle the turntable turns between an object
; at zo and its image, in a Glaser lens of
; strength q
; assume: the lens is strong enough to image it
(check-within (glaser-turn 3 -4)
              (* (sqrt 3) (/ pi 2))
              1e-12)
(check-within (glaser-turn 3 -4) (turn-traced 1/4)
              1e-10)
(define (glaser-turn q zo)
  (* (sqrt q) (swept zo (glaser-image q zo))))
}|

For our lens the gaze sweeps a quarter turn, so the table turns by the square root of 3 times π/2. Another number with no steps.
}}

@frame{
Now step off the table. An operator looks at the image on her screen. What does she see?

@reply{
The magnification is −1/4, so on the turntable the picture is a quarter the size and upside down. And the turntable itself has turned 156 degrees. So she sees a small picture, turned by some odd angle that depends on the lens.
}}

@frame{
She turns the focus knob. What happens to the picture?

@reply{
The knob changes @code{q}. The image plane moves, which is what she wanted. But @code{glaser-turn} depends on @code{q} too. The picture rotates as she focuses!
}}

@frame{
Every operator of an electron microscope has watched that happen. Now a design question. The turn is a nuisance. Can you build a round magnetic lens that focuses but does not turn?

@reply{
Focusing needs @code{k} not to be zero, at least somewhere. And wherever @code{k} is not zero, the table is turning. Unless… can the turn have either sign?
}}

@frame{
Run the current through the coil the other way.

@reply{
Then the field points the other way and @code{k} changes sign. The turning reverses. But the stiffness is @code{k} times @code{k}, which does not care about the sign. So the focusing is exactly as before.

Two lenses, one after the other, with opposite currents: both focus, and the second undoes the turn of the first.
}}

@frame{
That is how it is done. Which of our functions would have told you so, had you looked?

@reply{
@code{bell-kk} has no square root in it and @code{bell} does. The sign has nowhere to live in @code{bell-kk}.
}}

@frame{
Last: why @emph{must} a round lens turn the picture? I shall give you the shape of the answer, and SICM will give you the rest. The lens is round: turn the whole apparatus about its axis and nothing changes.

@reply{
An invariant of the machine, not of the ray.
}}

@frame{
There is a theorem, due to Emmy Noether, that whenever a law is unchanged by some motion, such as turning about an axis, some quantity is conserved along every path. For a round magnetic lens that quantity is a kind of angular momentum. An electron that sets out from the axis starts with none of it, and can go on having none only by circling at exactly the rate @code{k}. The turn is not an accident of Glaser's bell. It is the price of roundness.

@reply{
So symmetries give invariants, and invariants give design rules. The Third Commandment keeps coming back.
}}

@frame{
It is most of physics.
}

@exercises{
@ex{14.1} Compute the turn of the lens of strength 3/2 for an object at −4, both by @code{definite-integral} and by @code{glaser-turn}. The proof corpus certifies 2.43346720558.

@ex{14.2} Measure the order of @code{integrate} properly: for @code{(integrate cos 0 1. n)} with @code{n} = 10, 20, 40, print the miss from @code{(sin 1)}. (The Fifth Commandment: say first, then look.)

@ex{14.3} Build a pair of bell lenses centred at −3 and +3, each of strength 1: the first as @code{(lambda (z) ((bell 1) (+ z 3)))}, the second likewise with @code{(- z 3)}. Make two versions of the pair, one adding the two @code{k}s and one subtracting them. For each, integrate @code{k} from −30 to 30. Explain both answers. Then explain why the two pairs do not focus @emph{exactly} alike, though they nearly do: where along the axis do they differ?

@ex{14.4} @emph{In your mind.} As the strength @code{q} grows without limit, the gaze swept between object and image shrinks. What does @code{glaser-turn} approach? Can the first image of a Glaser lens ever be turned by more than half a turn?
}
