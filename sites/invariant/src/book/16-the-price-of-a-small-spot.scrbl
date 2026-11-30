#lang little-opticist/book
@chapter[16]{The Price of a Small Spot}

@lede{A plate with a hole in it. The only module that makes a beam smaller, and what it charges.}

@frame{
Yesterday you said: to make the beam cover less of the chart, throw electrons away. With what?

@reply{
Something solid in the way, with a hole for the electrons I want to keep.
}}

@frame{
A plate of metal with a round hole. An @emph{aperture}. It is a new kind of Module. What does it need to remember?

@reply{
The radius of the hole. A third kind of structure.

@scheme|{
; A Module.v2 is one of:
; - (make-gap Number)
; - (make-thin Number)
; - (make-stop Number)
; interpretation as before; (make-stop r) is a
; metal plate with a round hole of radius r.

(define-struct stop (r))
}|
}}

@frame{
In HtDP, what did you do after adding a clause to a data definition?

@reply{
I went to every function that consumes that kind of data and added a clause. Here that is @code{through}. A ray meets a plate with a hole of radius @code{r}: if it is within @code{r} of the axis it goes on unchanged.

And if it is not? There is no ray any more. What does @code{through} produce?
}}

@frame{
Say so in the data.

@reply{
@scheme|{
; A MaybeRay is one of:
; - #f
; - Ray
; interpretation #f is an electron that has
; hit metal.
}|

Then a ray that has hit metal must stay that way through every later module. So the new @code{through} has to consume a MaybeRay as well.

@scheme|{
; through.v2 : Module.v2 MaybeRay -> MaybeRay
; the ray after one module, if it survives
(check-expect
 (through.v2 (make-stop 1) (make-ray 1/2 3))
 (make-ray 1/2 3))
(check-expect
 (through.v2 (make-stop 1) (make-ray -2 0))
 #f)
(check-expect (through.v2 (make-gap 5) #f) #f)
(check-expect
 (through.v2 (make-gap 5) (make-ray 0 1))
 (make-ray 5 1))
(define (through.v2 m r)
  (cond
    ((not r) #f)
    ((stop? m)
     (if (<= (abs (ray-x r)) (stop-r m)) r #f))
    (else (through m r))))
}|

Three questions, in order. Is the electron already lost? Is this a plate? Otherwise it is one of the old modules, and the old function knows what to do.
}}

@frame{
And tracing?

@reply{
The fold has the same shape as before. Only the function inside it has changed.

@scheme|{
; trace-ray.v2 :
;   [List-of Module.v2] MaybeRay -> MaybeRay
(check-expect (trace-ray.v2 TOY (make-ray 0 1))
              (trace-ray TOY (make-ray 0 1)))
(define (trace-ray.v2 ms r)
  (foldl through.v2 r ms))
}|
}}

@frame{
For a whole beam, what do you want to know?

@reply{
Which rays come out of the far end. Trace each one, and keep those that are not @code{#f}.

@scheme|{
; transmit : [List-of Module.v2] Beam -> Beam
; the rays of b that come out of the far end
(define (transmit ms b)
  (filter (lambda (r) r)
          (map (lambda (r) (trace-ray.v2 ms r)) b)))
}|
}}

@frame{
Try it. A point source on the axis sends out a fan of rays.

@reply{
Evenly spread slopes, from −@code{a} to @code{a}. With @code{n} gaps between them there are @code{n} + 1 rays.

@scheme|{
; fan : N Number -> Beam
; n + 1 rays from a point on the axis, their
; slopes evenly spread from -a to a
(check-expect (fan 2 1/10)
              (list (make-ray 0 -1/10) (make-ray 0 0)
                    (make-ray 0 1/10)))
(define (fan n a)
  (build-list
   (+ n 1)
   (lambda (i)
     (make-ray 0 (* a (- (* 2 (/ i n)) 1))))))
}|
}}

@frame{
Put a plate with a hole of radius 1 in the toy, just in front of the lens. Send a fan of nine rays at it, with slopes up to 4/10. Before you run it: how many get through?

@reply{
The slopes are −4/10, −3/10, and so on up to 4/10. The plate is 3 units from the source, so a ray of slope @code{s} meets it at height @code{3·s}. The steepest two arrive at 12/10 and −12/10: outside the hole. The next arrive at 9/10: inside. So seven.

@scheme|{
(define STOPPED
  (list (make-gap 3) (make-stop 1)
        (make-thin 1/2) (make-gap 6)))

(check-expect (length (fan 8 4/10)) 9)
(check-expect (length (transmit STOPPED (fan 8 4/10)))
              7)
}|

@repl|{
> (transmit STOPPED (fan 8 4/10))
(list
 (up 0 3/20)
 (up 0 1/10)
 (up 0 1/20)
 (up 0 0)
 (up 0 -1/20)
 (up 0 -1/10)
 (up 0 -3/20))
}|

Seven arrive, all on the axis: the image is still an image. And the steepest slope arriving is 3/20, where without the plate it would have been 4/20.
}}

@frame{
Which slopes get through, at the source?

@reply{
Those up to 1/3: the ray of slope @code{s} is at height @code{3·s} at the plate, and the hole has radius 1.
}}

@frame{
You traced that ray in your head. Which ray was it?

@reply{
A multiple of H! The height of H at the plate is 3. So a hole of radius 1 admits slopes up to one third. H is a ruler for apertures.

@scheme|{
; acceptance : ModuleStack Number -> Number
; the steepest slope, from a point on the axis,
; that passes a hole of radius r placed after ms
(check-expect (acceptance (list (make-gap 3)) 1) 1/3)
(check-expect
 (acceptance (list (make-gap 3) (make-thin 1/2)
                   (make-gap 3))
             1/2)
 1/3)
(define (acceptance ms r)
  (/ r (abs (ray-x (trace-ray ms H)))))
}|

My second example puts a smaller hole halfway to the image, where H has come down to height 3/2. It admits the same rays.
}}

@frame{
So an aperture chooses the @emph{angle} of the beam. On the chart, what has it done to the region the beam covers?

@reply{
It has cut off the top and the bottom: every dot with a slope too steep. The region is smaller.

It is the first module that changes the area.
}}

@frame{
And what does it charge?

@reply{
Electrons. Seven out of nine here.
}}

@frame{
It is worse than that. Our chart shows one sideways direction, but a real beam spreads in two: it is a cone. Halve the radius of the hole, and the area of the hole falls to…

@reply{
A quarter. So the current goes as the @emph{square} of the angle. Halve the angle, keep a quarter of the electrons.
}}

@frame{
That is the bargain at the heart of every microscope: a gentler beam makes a sharper spot and a dimmer picture. No arrangement of lenses gets you out of it, because of the Law of Area. The only way to have more electrons in the same area of chart is to start with a better source: one that packs more current into each unit of area. That property of a source is called its @emph{brightness}.

@reply{
So lenses cannot improve brightness. They can only spend it.
}}

@frame{
Your colleagues' data definitions say the same thing from the other side. Their Beam is a list of @emph{Beamlets}, and a Beamlet remembers its place, its slope, its energy, and how much current it carries. What have we left out?

@reply{
The current and the energy. Our rays all count the same, so I can only count them. If each ray carried its share of current I could add up what gets through instead. That is their @code{Transmission_Current}.
}}

@frame{
Exercise 16.4. The energy comes in @Chapter[20].
}

@snack{Stop here for the evening. The second half of the book begins tomorrow, and it begins with a confession.}

@exercises{
@ex{16.1} Move the stop in @code{STOPPED} to just after the lens instead of just before it. Does @code{transmit} let through the same rays of @code{(fan 8 4/10)}? Then move it to the middle of the last gap, keeping its radius 1. Explain what you see using H.

@ex{16.2} Give @code{stack-length} a third clause, so that it accepts columns with stops. What did you have to change? What does that tell you about how the function was written?

@ex{16.3} A column forms an image with magnification @code{m}. A stop somewhere in it gives an @code{acceptance} of @code{a} at the source. With what steepest slope do rays arrive at the image? Design @code{arrival-angle}.

@ex{16.4} Design a Beamlet as a list beginning with @code{'beamlet} that holds a ray and a current, with a constructor and two selectors. Design @code{transmitted-current}, which consumes a column and a list of beamlets and produces the total current that gets through. Give each of the nine rays of @code{(fan 8 4/10)} a current of 1/9 and check that 7/9 arrives.
}
