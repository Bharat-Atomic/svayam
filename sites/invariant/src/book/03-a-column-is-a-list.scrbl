#lang little-opticist/book
@chapter[3]{A Column Is a List}

@lede{The electron meets the modules in order. So must the function.}

@frame{
Read this aloud, in the order the electron lives it:

@sketch|{
(drift 6 (kick 1/2 (drift 3 r)))
}|

@reply{
“Drift 6, kick, drift 3.” No, that is backwards. The electron drifts 3 first. I have to read it inside out.
}}

@frame{
And if the microscope had twenty parts?

@reply{
Twenty nested parentheses, read from the middle. I would rather have a list, written in the order of travel.
}}

@frame{
A list of what?

@reply{
Of the parts. A part is either some empty space of a certain length, or a thin lens of a certain power. In HtDP I would write two structure definitions.
}}

@frame{
Write them. @code{define-struct} is here, as @Chapter[0] said.

@reply{
Two structures, one field each.

@scheme|{
; A Module is one of:
; - (make-gap Number)
; - (make-thin Number)
; interpretation one part of a microscope:
; (make-gap d) is empty space of length d;
; (make-thin p) is a thin lens of power p.

(define-struct gap (d))
(define-struct thin (p))

(check-expect (gap? (make-gap 3)) #t)
(check-expect (gap? (make-thin 1/2)) #f)
(check-expect (gap-d (make-gap 3)) 3)
(check-expect (thin-p (make-thin 1/2)) 1/2)
}|
}}

@frame{
And the whole column?

@reply{
@scheme|{
; A ModuleStack is one of:
; - '()
; - (cons Module ModuleStack)
; interpretation the modules an electron meets,
; in order, from the source to the target.

(define TOY
  (list (make-gap 3) (make-thin 1/2) (make-gap 6)))
}|

@repl|{
> TOY
(list (make-gap 3) (make-thin 1/2) (make-gap 6))
}|

It prints as what it is. I can read the microscope off the screen, in the order of travel.
}}

@frame{
A Module is one of two things. What does a function that consumes a Module look like, before you know what it does?

@reply{
A @code{cond} with two clauses, one for each kind, and the selector laid out in each.

@sketch|{
(define (fun-for-module m)
  (cond ((gap? m) (... (gap-d m) ...))
        ((thin? m) (... (thin-p m) ...))))
}|
}}

@frame{
Now fill it in: what does one module do to a ray?

@reply{
@scheme|{
; through : Module Ray -> Ray
; the ray after one module
(check-expect (through (make-gap 3) (make-ray 0 1))
              (make-ray 3 1))
(check-expect (through (make-thin 1/2) (make-ray 3 1))
              (make-ray 3 -1/2))
(define (through m r)
  (cond ((gap? m) (drift (gap-d m) r))
        ((thin? m) (kick (thin-p m) r))))
}|
}}

@frame{
A ModuleStack is a list. Design the function that carries a ray through a whole stack. This system already uses the name @code{trace} for something else, so call it @code{trace-ray}. Examples first.

@reply{
@Chapter[2] gives them. A ray from the axis with slope 1 must land on the axis.

@sketch|{
; trace-ray : ModuleStack Ray -> Ray
; the ray after every module of ms, in order
(check-expect (ray-x (trace-ray TOY (make-ray 0 1))) 0)
}|

And the template for a list says: empty or @code{cons}; in the @code{cons} case, the first module and the natural recursion on the rest.

@sketch|{
(define (trace-ray ms r)
  (cond
    ((null? ms) r)
    (else (through (car ms)
                   (trace-ray (cdr ms) r)))))
}|

The test passes.
}}

@frame{
Does it. Make the example say everything you know: not only where the ray lands, but with what slope.

@reply{
In @Chapter[2] the slope came out as −1/2.

@sketch|{
(check-expect (trace-ray TOY (make-ray 0 1))
              (make-ray 0 -1/2))
}|

@sketch|{
FAILED: (trace-ray TOY (make-ray 0 1))
  actual:   (up 0 -2)
  expected: (up 0 -1/2)
}|

It fails. The ray lands on the axis, but with slope −2.
}}

@frame{
What did your function really compute? Unfold it by hand, for a stack of three.

@reply{
@code{(through gap3 (through lens (through gap6 r)))}. The innermost one happens first. So the ray went through the @emph{last} gap first.

I sent the electron through the microscope backwards.
}}

@frame{
And it still made an image, which is why your weak test passed. A microscope run backwards is also a microscope; exercise 3.3 is about that. But it is not this one. Why did the template lead you astray?

@reply{
The natural recursion handles the rest of the list @emph{before} the first module gets its turn. But the electron meets the first module first. By the time it reaches the rest, it is a different ray.
}}

@frame{
So the ray is not just an argument that rides along. It is…

@reply{
An accumulator. It is what the electron remembers of everything it has passed.

@scheme|{
; trace-ray : ModuleStack Ray -> Ray
; the ray after every module of ms, in order
; accumulator r: the ray as it is after all
; the modules already passed
(check-expect (trace-ray '() (make-ray 2 3))
              (make-ray 2 3))
(check-expect (trace-ray TOY (make-ray 0 1))
              (make-ray 0 -1/2))
(check-expect (trace-ray TOY (make-ray 1 0))
              (make-ray -2 -1/2))
(define (trace-ray ms r)
  (cond
    ((null? ms) r)
    (else (trace-ray (cdr ms)
                     (through (car ms) r)))))
}|
}}

@frame{
You have seen that shape before.

@reply{
It is @code{foldl}: combine the first item with what has been accumulated, and carry on down the list. @code{foldl} hands its function the item first and the accumulated result second. That is a module and then a ray: exactly what @code{through} consumes. I do not even need a @code{lambda}.

@scheme|{
(check-expect
 (foldl through (make-ray 0 1) TOY)
 (trace-ray TOY (make-ray 0 1)))
}|
}}

@law["The Second Commandment."]{
Let the shape of the data be the shape of the function. A column is a list, so tracing is a fold, and the ray is what the fold remembers.
}

@frame{
Look at what you have made. @code{TOY} is a piece of data. @code{trace-ray} reads it from left to right and does what each item says. What do you call a piece of data that says what to do, and a function that does it?

@reply{
A program and an interpreter. The column is a program in a language with two instructions, @code{gap} and @code{thin}. The ray is the state of the machine.
}}

@frame{
And your interpreter never asks whether the numbers in the program are chosen.

@reply{
@repl|{
> (trace-ray TOY (make-ray 0 's))
(up 0 (* -1/2 s))
> (trace-ray (list (make-gap 'u) (make-thin 'p))
             (make-ray 0 1))
(up u (+ 1 (* -1 p u)))
}|

A column with unchosen parts. I did nothing to make that work.
}}

@frame{
Now design a second program in that language. A lens of power 1/2, six units from the source. Where is the image?

@reply{
@code{(image-distance 1/2 6)} is 3. Three units beyond the lens. And @Chapter[2] said its magnification is −1/2.
}}

@frame{
Put a second lens, of power 1, four units beyond that image. Where is the image of the image?

@reply{
@code{(image-distance 1 4)} is 4/3. And the magnification of that step… the heights will tell me. Let me build it and look.

@scheme|{
(define TWO
  (list (make-gap 6) (make-thin 1/2)
        (make-gap 7) (make-thin 1)
        (make-gap 4/3)))
}|

@repl|{
> (trace-ray TWO (make-ray 'x 's))
(up (* 1/6 x) (+ (* 6 s) (* 2 x)))
}|

The height is @code{x} over 6, with no @code{s} in it. So it does form an image, the right way up, a sixth of the size. The gap of 7 is the 3 to the first image and the 4 beyond it.
}}

@frame{
A sixth is not much of a microscope. But it is yours, so test it.

@reply{
@scheme|{
(check-expect (ray-x (trace-ray TWO (make-ray 0 1))) 0)
(check-expect (ray-x (trace-ray TWO (make-ray 1 5))) 1/6)
(check-expect (ray-x (trace-ray TWO (make-ray 'x 's)))
              (* 1/6 'x))
}|
}}

@frame{
Does the order of the modules matter?

@reply{
@repl|{
> (trace-ray (list (make-gap 3) (make-thin 1/2))
             (make-ray 0 1))
(up 3 -1/2)
> (trace-ray (list (make-thin 1/2) (make-gap 3))
             (make-ray 0 1))
(up 3 1)
}|

Very much. In the second column the ray is on the axis when it meets the lens, so the lens does nothing.
}}

@frame{
Like instructions in any program. One more function, because we shall want to know how long our columns are.

@reply{
Only gaps have length. The template for lists again, and this time the natural recursion is right, because lengths can be added in any order.

@scheme|{
; stack-length : ModuleStack -> Number
; the distance from the first plane to the last
(check-expect (stack-length '()) 0)
(check-expect (stack-length TOY) 9)
(check-expect (stack-length TWO) 43/3)
(define (stack-length ms)
  (cond
    ((null? ms) 0)
    ((gap? (car ms))
     (+ (gap-d (car ms))
        (stack-length (cdr ms))))
    (else (stack-length (cdr ms)))))
}|
}}

@frame{
Your colleagues' data definition says: @emph{a Module is one of an Aperture or a Lens}, and a column is a beam together with a ModuleStack. Where are their gaps?

@reply{
They must give each lens a position along the axis, so that the gaps are whatever lies between. Ours is simpler to trace. Theirs is closer to how a column is built. And they have an aperture, which we do not.
}}

@frame{
We shall grow toward theirs. The aperture arrives in @Chapter[16], and real lenses, which have no edges at all, in @Chapter[11].
}

@exercises{
@ex{3.1} Design @code{path}, which consumes a ModuleStack and a ray and produces the list of rays at every plane: before the first module, between each pair, and after the last. It is the list you would need in order to draw the ray.

@sketch|{
(check-expect (path TOY (make-ray 0 1))
              (list (make-ray 0 1) (make-ray 3 1)
                    (make-ray 3 -1/2) (make-ray 0 -1/2)))
}|

@ex{3.2} A @emph{telescope} is two lenses whose foci coincide. Build one from a lens of power 1/2, a gap of 3, and a lens of power 1. Trace @code{(make-ray 'x 0)} through it. What does it do to level rays? Does a telescope form an image of a point?

@ex{3.3} Films of electrons can be run backwards. Design @code{flip}, which reverses the direction of a ray by negating its slope. Then state, as a @code{check-expect} that uses @code{reverse} and a symbolic ray, the fact that sending a flipped ray back through the reversed column returns the flipped original. Test it on @code{TOY} and @code{TWO}. This is the first @emph{invariant} in the book: a fact about every column, not about one.

@ex{3.4} @emph{In your mind.} In @code{TWO}, the first image forms 3 units after the first lens. Suppose you slide a third lens, of any power, to exactly that plane. What happens to the final image? Then check, with the power as a symbol.
}
