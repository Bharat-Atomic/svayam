#lang little-opticist/book
@chapter[1]{Toys}

@lede{A ray is two numbers. A gap changes one of them. A lens changes the other.}

@frame{
An electron is flying down the middle of a microscope. If you could stop the film on one frame, what would you need to write down, so that you could say where the electron goes next?

@reply{
Where it is. And which way it is going.
}}

@frame{
Good. Draw a line down the middle of the microscope and call it the @emph{axis}. We measure distance along the axis with a number called @code{z}. We stop the film whenever the electron crosses a plane at some @code{z}. On that plane, how far is the electron from the axis?

@reply{
Some number. Call it @code{x}. Positive above the axis, negative below, zero on it.
}}

@frame{
And which way is it going?

@reply{
It is mostly going forward. So what matters is how fast it climbs: how much @code{x} grows for each unit it moves along @code{z}. A slope. Call it @code{s}.
}}

@frame{
Two numbers that belong together. What did @Chapter[0] give you for that?

@reply{
A tuple. But I would like the fields to have names, as a structure's do. So I write the constructor and the selectors myself.

@scheme|{
; A Ray is a tuple: (up Number Number)
; interpretation (up x s) is an electron crossing
; a plane: it is x above the axis, and it climbs
; s for each unit it flies along the axis.

; make-ray : Number Number -> Ray
(define (make-ray x s) (up x s))

; ray-x : Ray -> Number
(define (ray-x r) (ref r 0))

; ray-s : Ray -> Number
(define (ray-s r) (ref r 1))

(check-expect (ray-x (make-ray 3 1/2)) 3)
(check-expect (ray-s (make-ray 3 1/2)) 1/2)
}|
}}

@frame{
@code{define-struct} used to write those three for you. Now you know what it was doing. Where is @code{(make-ray 0 1/2)}?

@reply{
On the axis, climbing. One unit further along it will be 1/2 above the axis.
}}

@frame{
And @code{(make-ray 3 0)}?

@reply{
Three above the axis, flying level. It stays three above, forever, if nothing touches it.
}}

@frame{
And @code{(make-ray 1 -1/4)}?

@reply{
One above the axis and sinking. After one unit it is at 3/4. After four units it reaches the axis.
}}

@frame{
You just traced a ray in your head. Now design the function. In empty space nothing pushes on the electron. An electron flies a distance @code{d} through empty space. What happens to its slope?

@reply{
Nothing. Nothing pushes, so it keeps climbing at the same rate.
}}

@frame{
And to its height?

@reply{
It climbs @code{s} for each unit, and it flies @code{d} units. So the height grows by @code{d} times @code{s}.
}}

@frame{
Examples first.

@reply{
The three rays I just traced in my head will do.

@scheme|{
; drift : Number Ray -> Ray
; the ray after flying d through empty space
(check-expect (drift 1 (make-ray 0 1/2))
              (make-ray 1/2 1/2))
(check-expect (drift 4 (make-ray 1 -1/4))
              (make-ray 0 -1/4))
(check-expect (drift 100 (make-ray 3 0))
              (make-ray 3 0))
(check-expect (drift 0 (make-ray 3 7))
              (make-ray 3 7))
(define (drift d r)
  (make-ray (+ (ray-x r) (* d (ray-s r)))
            (ray-s r)))
}|
}}

@frame{
How does a Ray look when the machine prints it?

@reply{
@repl|{
> (drift 2 (make-ray 0 1/2))
(up 1 1/2)
}|

As the tuple it is. Height 1, slope 1/2.
}}

@law["The Law of the Drift."]{
In empty space the slope stays. The height grows by the distance times the slope.
}

@frame{
Now a lens. What is a lens for?

@reply{
To bring rays together. So it must bend them toward the axis.
}}

@frame{
A ray arrives exactly on the axis. Which way should the lens bend it?

@reply{
Neither way. There is no “toward the axis” when you are on it. So a ray through the middle goes straight on.
}}

@frame{
A ray arrives a little above the axis. Which way?

@reply{
Downward: its slope should get smaller.
}}

@frame{
And one that arrives far above the axis?

@reply{
It has further to come back, so its slope should get smaller by more.
}}

@frame{
The simplest rule with those properties: the lens lowers the slope by an amount @emph{proportional} to the height. Twice as far out, twice the change. Call the constant of proportion the @emph{power} of the lens, @code{p}. If @code{p} is 1/2 and the ray arrives at height 1, by how much is the slope lowered?

@reply{
By 1/2 times 1: a half.
}}

@frame{
At height 2?

@reply{
By 1. At height 0, by nothing, which is what we wanted on the axis. And below the axis the height is negative, so the slope is @emph{raised}. Toward the axis again. One rule does all of it.
}}

@frame{
One more supposition. The lens is so thin that the electron is through it before its height has had time to change.

@reply{
Then it is the opposite of a drift. A drift changes the height and keeps the slope. This changes the slope and keeps the height.

@scheme|{
; kick : Number Ray -> Ray
; the ray after a thin lens of power p
(check-expect (kick 1/2 (make-ray 0 1))
              (make-ray 0 1))
(check-expect (kick 1/2 (make-ray 1 0))
              (make-ray 1 -1/2))
(check-expect (kick 1/2 (make-ray 2 0))
              (make-ray 2 -1))
(check-expect (kick 1/2 (make-ray -2 0))
              (make-ray -2 1))
(check-expect (kick 0 (make-ray 2 5))
              (make-ray 2 5))
(define (kick p r)
  (make-ray (ray-x r)
            (- (ray-s r) (* p (ray-x r)))))
}|
}}

@law["The Law of the Kick."]{
A thin lens keeps the height. It lowers the slope by the power times the height.
}

@frame{
Look at your second example. A level ray at height 1 meets a lens of power 1/2 and leaves as @code{(make-ray 1 -1/2)}. Where does it cross the axis afterwards?

@reply{
It is at height 1 and sinks 1/2 per unit. So after 2 units.

@repl|{
> (drift 2 (kick 1/2 (make-ray 1 0)))
(up 0 -1/2)
}|
}}

@frame{
Your third example: the level ray at height 2.

@reply{
It leaves as @code{(make-ray 2 -1)}: height 2, sinking 1 per unit. After 2 units.

It crosses at the same place as the first one!
}}

@frame{
Try a level ray at height 10.

@reply{
@repl|{
> (drift 2 (kick 1/2 (make-ray 10 0)))
(up 0 -5)
}|

Two units again. But I have tried three heights. There are a great many more.
}}

@frame{
Then do not choose a height.

@reply{
A symbol!

@repl|{
> (kick 1/2 (make-ray 'x 0))
(up x (* -1/2 x))
> (drift 2 (kick 1/2 (make-ray 'x 0)))
(up 0 (* -1/2 x))
}|

The height after 2 units is 0, and there is no @code{x} left in it. Every level ray, whatever its height, crosses the axis 2 units after this lens.

@scheme|{
(check-expect
 (ray-x (drift 2 (kick 1/2 (make-ray 'x 0))))
 0)
}|
}}

@frame{
That place is called the @emph{focus} of the lens, and the distance to it is the @emph{focal length}. This lens had power 1/2 and focal length 2. Guess the rule, and then do not choose a power either.

@reply{
One over the power?

@repl|{
> (drift (/ 1 'p) (kick 'p (make-ray 'x 0)))
(up 0 (* -1 p x))
}|

Height 0 again. A lens of power @code{p} brings every level ray to the axis at a distance @code{1/p}.

@scheme|{
(check-expect
 (ray-x (drift (/ 1 'p) (kick 'p (make-ray 'x 0))))
 0)
}|
}}

@frame{
Opticians label lenses by focal length. Why did I make you use the power?

@reply{
Because of my last @code{kick} example. @code{(kick 0 r)} is @code{r}: a lens of power zero is no lens at all. Its focal length would be one over zero.
}}

@frame{
A data definition that needs infinity to say “nothing” is a poor one. There is a second reason, in exercise 1.3.
}

@law["The First Commandment."]{
Take your examples from numbers you can check exactly. Then try a symbol: it is every example at once.
}

@frame{
Is an electron microscope really made of straight flights and sudden kicks?

@reply{
I suppose not. Real lenses are not thin, and I have no idea what a magnetic field does.
}}

@frame{
No. But everything that follows is this chapter, done more carefully.
}

@exercises{
@ex{1.1} A ray that is not level crosses the axis somewhere. Design @code{crossing}, which consumes a ray and produces the distance it must fly to reach the axis. A level ray never gets there: produce @code{#f} for it. (A function that produces a number or @code{#f} has the signature @code{Ray -> MaybeNumber}.)

@sketch|{
(check-expect (crossing (make-ray 1 -1/4)) 4)
(check-expect (crossing (make-ray 3 0)) #f)
}|

@ex{1.2} @emph{In your mind.} A lens of power 2 meets the ray @code{(make-ray 3 1)}. What ray leaves? Where does it cross the axis? Then check.

@ex{1.3} Two thin lenses are pressed together, with no gap between them. Show with one @code{check-expect} that uses symbols that @code{(kick 'p2 (kick 'p1 r))} is @code{(kick (+ 'p1 'p2) r)} for the ray @code{(make-ray 'x 's)}. Powers add. What would you have had to write if lenses were labelled by focal length?

@ex{1.4} Show with a symbol that two drifts, one after the other, are one drift. Of what length?
}
