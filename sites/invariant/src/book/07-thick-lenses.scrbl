#lang little-opticist/book
@chapter[7]{Thick Lenses Are Many Thin Ones}

@lede{In which a lens is built with @code{map}, and numbers are allowed to forget.}

@frame{
A real electron lens is a magnetic field that fills a stretch of the column. The electron is bent a little at every step of the way through it. Is that a @code{thin}?

@reply{
No. A @code{thin} bends the ray once, at one plane. And it is not a @code{gap}, where nothing bends at all. It is both at the same time.
}}

@frame{
Must you extend the data definition?

@reply{
Perhaps not. I could cut the thick lens into slices. If a slice is short enough, the ray hardly moves while it is being bent, so the slice is nearly a thin lens with a little empty space around it.
}}

@frame{
Take a thick lens one unit long, and be crude: one slice. Where in the slice do you put the thin lens?

@reply{
In the middle. Half a unit of gap, the kick, half a unit of gap.
}}

@frame{
And what is the power of the thin lens? Say the whole thick lens is “worth” a power of 1.

@reply{
Then the one slice gets all of it.

@repl|{
> (trace-ray (list (make-gap 1/2) (make-thin 1)
                   (make-gap 1/2))
             H)
(up 3/4 1/2)
}|
}}

@frame{
Now two slices.

@reply{
Each is half a unit long: a quarter of gap, a kick, a quarter of gap. And each gets half the power, because powers add: exercise 1.3.

@repl|{
> (trace-ray (list (make-gap 1/4) (make-thin 1/2)
                   (make-gap 1/4)
                   (make-gap 1/4) (make-thin 1/2)
                   (make-gap 1/4))
             H)
(up 105/128 17/32)
}|
}}

@frame{
You said “half the power, because it is half as long”. So what is it that stays the same from slice to slice?

@reply{
The power @emph{per unit length}. A slice of length @code{dz} has power @code{dz} times that.
}}

@frame{
Call that number the @emph{stiffness} of the lens, and write it @code{kk}. You will see in @Chapter[8] why it deserves two letters. In a real lens the field is stronger in some places than others, so let the stiffness be a function of @code{z}. For the lens you just sliced by hand:

@scheme|{
; always-1 : Number -> Number
; the stiffness of a lens that is the same all along
(define (always-1 z) 1)
}|

Now design the function that does the slicing.

@reply{
It consumes the stiffness function, where the lens starts and stops, and how many slices. It produces a ModuleStack. The slices are numbered 0, 1, 2, …, so @code{build-list} makes them. Each slice asks for the stiffness at its own middle. And each slice is a list of three modules, so at the end I must join the little lists into one.

@scheme|{
; slice-lens :
;   [Number -> Number] Number Number N -> ModuleStack
; the thick lens between z0 and z1 whose stiffness
; at z is (kk z), cut into n slices
(check-expect
 (slice-lens always-1 0 1 1)
 (list (make-gap 1/2) (make-thin 1) (make-gap 1/2)))
(check-expect
 (slice-lens always-1 0 1 2)
 (list (make-gap 1/4) (make-thin 1/2) (make-gap 1/4)
       (make-gap 1/4) (make-thin 1/2) (make-gap 1/4)))
(define (slice-lens kk z0 z1 n)
  (define dz (/ (- z1 z0) n))
  ; N -> ModuleStack
  ; slice number i: its lens sits at its middle
  (define (slice i)
    (let ((mid (+ z0 (* (+ i 1/2) dz))))
      (list (make-gap (/ dz 2))
            (make-thin (* dz (kk mid)))
            (make-gap (/ dz 2)))))
  (apply append (build-list n slice)))
}|

The two @code{define}s inside are what @code{local} used to be for.
}}

@frame{
You have written a function that writes programs in the language of @Chapter[3]. What will run them?

@reply{
@code{trace-ray}. I do not need anything new.

@repl|{
> (slice-lens always-1 0 1 1)
(list (make-gap 1/2) (make-thin 1) (make-gap 1/2))
> (trace-ray (slice-lens always-1 0 1 2) H)
(up 105/128 17/32)
}|

The same as my two slices by hand.
}}

@frame{
Keep doubling. Look only at the height.

@reply{
@repl|{
> (ray-x (trace-ray (slice-lens always-1 0 1 4) H))
876897/1048576
> (ray-x (trace-ray (slice-lens always-1 0 1 8) H))
7567645162888065/9007199254740992
}|

The fractions are getting ugly. Sixteen digits on top already.
}}

@frame{
Why?

@reply{
Each slice multiplies and adds fractions exactly, and exact fractions have to remember everything. A thousand slices would give a numerator thousands of digits long.
}}

@frame{
Exact numbers are for facts you want to prove. For a long walk, let the numbers forget. How do you make a number forgetful?

@reply{
@Chapter[0]: a decimal point. And rounding is catching, so one point at the start is enough. I will write the end of the lens as @code{1.} instead of @code{1}.

@repl|{
> (ray-x (trace-ray (slice-lens always-1 0 1. 2) H))
0.8203125
> (ray-x (trace-ray (slice-lens always-1 0 1. 4) H))
0.8362741470336914
> (ray-x (trace-ray (slice-lens always-1 0 1. 8) H))
0.8401773902031523
> (ray-x (trace-ray (slice-lens always-1 0 1. 16) H))
0.8411479343205968
}|
}}

@law["The Fourth Commandment."]{
Exact numbers for theorems. Inexact numbers for journeys.
}

@frame{
With one slice you had 3/4, which is .75. Look at the five numbers in a row. Are they going anywhere?

@reply{
.75, .820, .836, .840, .841. They are settling down. Each step is smaller than the one before.
}}

@frame{
How much smaller? Take the differences.

@reply{
From .75 to .820 is .070. Then .016. Then .0039. Then .0010. Each step is about a quarter of the one before it.
}}

@frame{
Suppose it goes on that way for ever. Where does it end?

@reply{
If each step is a quarter of the last, then all the steps still to come add up to a third of the last one I took. A third of .0010 is .0003. So about .8414 or .8415.
}}

@frame{
It is closing in on .8414709848. Let me give you that number to keep.

@scheme|{
(define TARGET .8414709848078965)
}|

How far away is each of your tries?

@reply{
@repl|{
> (- TARGET
     (ray-x (trace-ray (slice-lens always-1 0 1. 8) H)))
0.0012935946047442082
> (- TARGET
     (ray-x (trace-ray (slice-lens always-1 0 1. 16) H)))
0.0003230504872997475
}|

.0013 and then .00032. The miss shrinks to a quarter when I double the slices. So the misses and the steps both quarter.
}}

@frame{
Then predict the miss with 32 slices, before you run it.

@reply{
A quarter of .00032: about .00008.

@repl|{
> (- TARGET
     (ray-x (trace-ray (slice-lens always-1 0 1. 32) H)))
8.074090433840553e-5
}|

I predicted the fifth digit of an answer before computing it.
}}

@frame{
That is a more useful skill than it looks, and @Chapter[10] will give it a name. One test, to pin down what you have:

@scheme|{
(check-within
 (ray-x (trace-ray (slice-lens always-1 0 1. 100) H))
 TARGET
 1e-5)
}|

@reply{
Where did you get @code{TARGET} from? Did you use a million slices?
}}

@frame{
I typed @code{(sin 1)}.

@reply{
The sine? Of what angle? There are no angles here. There is a lens.
}}

@frame{
Sleep on it.
}

@exercises{
@ex{7.1} Send G through @code{(slice-lens always-1 0 1 n)} for @code{n} = 1, 2 and 4, exactly. Then inexactly for 8, 16 and 32. The heights close in on .5403023058681398. Do the misses quarter?

@ex{7.2} Design @code{slice-lens.v0}, which puts each thin lens at the @emph{start} of its slice (a kick, then one whole gap) instead of in the middle. Send H through one unit of stiffness 1 with 8, 16 and 32 slices. By what factor does the miss shrink when you double the slices now? Which design would you rather pay for?

@ex{7.3} @emph{In your mind.} A slice has length 1/10 and sits where the stiffness is 3. What is the power of its thin lens? What is its focal length? Is the slice “thin”, compared with its own focal length?

@ex{7.4} Trace H exactly through @code{(slice-lens always-1 0 1 16)}, and count the digits of the numerator with @code{(string-length (number->string ...))}. Then 32 slices. Guess the rule.
}
