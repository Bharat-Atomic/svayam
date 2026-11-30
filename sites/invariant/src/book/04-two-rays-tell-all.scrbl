#lang little-opticist/book
@chapter[4]{Two Rays Tell All}

@lede{Trace two rays through a column, and you have traced them all.}

@frame{
Trace these three rays through @code{TOY}: @code{(make-ray 1 0)}, @code{(make-ray 0 1)} and @code{(make-ray 2 3)}.

@reply{
@repl|{
> (trace-ray TOY (make-ray 1 0))
(up -2 -1/2)
> (trace-ray TOY (make-ray 0 1))
(up 0 -1/2)
> (trace-ray TOY (make-ray 2 3))
(up -4 -5/2)
}|
}}

@frame{
Take twice the first answer and three times the second, and add them.

@reply{
Rays are tuples, and @Chapter[0] said tuples can be scaled and added.

@repl|{
> (+ (* 2 (up -2 -1/2)) (* 3 (up 0 -1/2)))
(up -4 -5/2)
}|

That is the third answer! I could have got it without tracing.
}}

@frame{
Why twice and three times?

@reply{
Because the third ray going in was @code{(make-ray 2 3)}: twice the first plus three times the second.

@repl|{
> (+ (* 2 (make-ray 1 0)) (* 3 (make-ray 0 1)))
(up 2 3)
}|

So: the ray going in is a mixture of two rays, and the ray coming out is the same mixture of what those two became.
}}

@frame{
Was that luck? State what you noticed as two tests, for a column other than @code{TOY}.

@reply{
Tracing a sum gives the sum of the traces. Tracing a scaled ray gives the scaled trace.

@scheme|{
(check-expect
 (trace-ray TWO (+ (make-ray 1 2) (make-ray -3 1/7)))
 (+ (trace-ray TWO (make-ray 1 2))
    (trace-ray TWO (make-ray -3 1/7))))
(check-expect
 (trace-ray TWO (* 5/3 (make-ray 1 2)))
 (* 5/3 (trace-ray TWO (make-ray 1 2))))
}|

They pass. But those are particular rays, and one particular column.
}}

@frame{
Then choose nothing.

@reply{
Two unchosen rays, an unchosen scale, and a column whose parts are unchosen too.

@scheme|{
(define ANY-COLUMN
  (list (make-gap 'd1) (make-thin 'p)
        (make-gap 'd2)))

(check-expect
 (trace-ray ANY-COLUMN
            (+ (make-ray 'x1 's1) (make-ray 'x2 's2)))
 (+ (trace-ray ANY-COLUMN (make-ray 'x1 's1))
    (trace-ray ANY-COLUMN (make-ray 'x2 's2))))
(check-expect
 (trace-ray ANY-COLUMN (* 'c (make-ray 'x1 's1)))
 (* 'c (trace-ray ANY-COLUMN (make-ray 'x1 's1))))
}|

They pass. For every gap, lens, gap, and every pair of rays.
}}

@frame{
Why must they pass? Look inside @code{drift} and @code{kick}.

@reply{
Each one multiplies the height and the slope by fixed numbers and adds. The height is never squared. The slope is never squared. Neither is ever compared with anything. If I double the ray going in, every product doubles, so the ray coming out doubles. And a column only does drifts and kicks, one after another.
}}

@law["The Law of Two Rays."]{
Through any column of gaps and thin lenses, the trace of a sum is the sum of the traces, and the trace of a scaled ray is the scaled trace.
}

@frame{
The word for this is @emph{linear}. Now: you said the ray @code{(make-ray 2 3)} was a mixture of two special rays. Is every ray such a mixture?

@reply{
@repl|{
> (+ (* 'x (make-ray 1 0)) (* 's (make-ray 0 1)))
(up x s)
}|

Yes. Any ray is @code{x} times the one and @code{s} times the other.
}}

@frame{
Opticists have names for those two. The ray that starts one unit off the axis, flying level, is the @emph{field ray}, and we call it G. The ray that starts on the axis, climbing at slope one, is the @emph{axial ray}, and we call it H.

@reply{
@scheme|{
(define G (make-ray 1 0)) ; the field ray
(define H (make-ray 0 1)) ; the axial ray
}|
}}

@frame{
Say what the Law of Two Rays tells you about G and H.

@reply{
If I know where G and H end up, I know where every ray ends up: @code{x} times where G went, plus @code{s} times where H went.

A whole column is summed up by what it does to two rays.
}}

@frame{
Check that, for @code{TOY} and an unchosen ray.

@reply{
@scheme|{
(check-expect
 (trace-ray TOY (make-ray 'x 's))
 (+ (* 'x (trace-ray TOY G))
    (* 's (trace-ray TOY H))))
}|
}}

@frame{
Now look at the symbolic trace itself, and read it slowly.

@reply{
@repl|{
> (trace-ray TOY (make-ray 'x 's))
(up (* -2 x) (+ (* -1/2 s) (* -1/2 x)))
> (trace-ray TOY G)
(up -2 -1/2)
> (trace-ray TOY H)
(up 0 -1/2)
}|

The height that comes out is −2 times @code{x}, and 0 times @code{s}. Those two numbers, −2 and 0, are the heights of G and H afterwards.

The slope that comes out is −1/2 times @code{x} and −1/2 times @code{s}. Those are the slopes of G and H afterwards.
}}

@frame{
How many numbers does it take to say everything @code{TOY} does?

@reply{
Four. Two for G and two for H.
}}

@frame{
Tomorrow we shall put them in a table and learn to read it. One last look at why this works. Suppose someone built a lens that lowered the slope by the power times the @emph{square} of the height.

@reply{
@repl|{
> (define (bad-kick p r)
    (make-ray (ray-x r)
              (- (ray-s r) (* p (square (ray-x r))))))
> (bad-kick 1 (make-ray 1 0))
(up 1 -1)
> (bad-kick 1 (make-ray 2 0))
(up 2 -4)
}|

I doubled the ray going in and the slope coming out went from −1 to −4. It did not double. The Law of Two Rays is broken.
}}

@frame{
Remember that lens. Its name is in @Chapter[19].
}

@exercises{
@ex{4.1} Trace G and H through @code{TWO}. Without tracing anything else, say where @code{(make-ray 3 -1)} ends up. Then check.

@ex{4.2} A column sends G to @code{(up 2 1)} and H to @code{(up 3 2)}. Where does it send @code{(make-ray 1 1)}? @code{(make-ray 1 -1)}? Is there a ray that comes out exactly as it went in?

@ex{4.3} With @code{bad-kick} in place of @code{kick}, find by experiment how the height at the far end of the toy depends on the starting slope of a ray from the axis. Use slopes 1/10, 2/10 and 4/10. Does it form an image?

@ex{4.4} @emph{In your mind.} Two rays leave the same point with different slopes. What can you say about the @emph{difference} of the two rays, as a ray? Use that to explain, in one sentence, what an image is in terms of H.
}
