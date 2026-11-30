#lang little-opticist/book
@interlude[#:tag "a-column-with-no-name"]{A Column With No Name}

@lede{@code{trace-ray} calls itself by name. Take the name away, and see what is left.}

@frame{
Here is the function of @Chapter[3].

@sketch|{
(define (trace-ray ms r)
  (cond
    ((null? ms) r)
    (else (trace-ray (cdr ms)
                     (through (car ms) r)))))
}|

How many times does it say @code{trace-ray}?

@reply{
Twice. Once to take the name, and once to use it.
}}

@frame{
For this evening I take @code{define} away from you. You keep @code{lambda}. Write the function.

@reply{
@sketch|{
(lambda (ms r)
  (cond
    ((null? ms) r)
    (else (??? (cdr ms)
               (through (car ms) r)))))
}|

The first clause is done. In the second I must call the function I am in the middle of writing, and it has no name. A @code{lambda} has no word for “me”.
}}

@frame{
What does the body need that it does not have?

@reply{
The function itself.
}}

@frame{
How does any function come by a value it does not have?

@reply{
As an argument. One more parameter, @code{me}. Whoever calls the function hands the function to it.

@sketch|{
(lambda (me ms r)
  (cond
    ((null? ms) r)
    (else (me me (cdr ms)
              (through (car ms) r)))))
}|

@code{me} now wants three arguments, and the first of them is itself. So the call inside is @code{(me me ...)}.
}}

@frame{
And who hands it to itself the first time?

@reply{
One more @code{lambda}, which does that and nothing else.

@scheme|{
(check-expect
 ((lambda (f) (f f TOY (make-ray 'x 's)))
  (lambda (me ms r)
    (cond
      ((null? ms) r)
      (else (me me (cdr ms)
                (through (car ms) r))))))
 (trace-ray TOY (make-ray 'x 's)))
}|

It passes, for every ray. @code{TOY}, @code{make-ray} and @code{through} have names, but none of them calls itself. The recursion in the first expression is made of @code{lambda} and of nothing else.
}}

@frame{
Which words of your inner @code{lambda} are about columns, and which are about having no name?

@reply{
@code{null?}, @code{cdr}, @code{through} and @code{car} are about columns. @code{me me} is about having no name, and it sits in the middle of the optics.
}}

@frame{
Then make a wish. Write only the optics. Suppose someone hands you @code{trace}, a function that carries a ray through the rest of the column.

@reply{
@sketch|{
(lambda (trace)
  (lambda (ms r)
    (cond
      ((null? ms) r)
      (else (trace (cdr ms)
                   (through (car ms) r))))))
}|

This is @code{trace-ray} with its name turned into a parameter. Handed a function for the rest of the column, it produces a function for one module more.
}}

@frame{
Its signature.

@reply{
@code{[ModuleStack Ray -> Ray] -> [ModuleStack Ray -> Ray]}. A tracer goes in and a tracer comes out.
}}

@frame{
And the wish?

@reply{
A function that consumes my step and produces the tracer for the whole column. Call the step @code{f}. The test showed the trick: hand a function to itself. Call that function @code{x}. Then @code{(x x)} is the tracer, and it is also “the rest” that the step asks for. So @code{x} is @code{(lambda (x) (f (x x)))}.
}}

@frame{
When is that @code{(x x)} computed?

@reply{
Before @code{f} is called, because it is an argument. And computing it runs @code{x}, whose first act is to compute @code{(x x)}. It never reaches @code{f}, and so never reaches the optics.
}}

@frame{
How do you make a computation wait until it is wanted?

@reply{
Wrap it in a @code{lambda}.
}}

@frame{
Two words of the language will help. A @code{lambda} whose parameters are one bare name, @code{(lambda args ...)}, accepts any number of arguments and calls the list of them @code{args}. And @code{(apply g args)} calls @code{g} on the items of a list. Now grant your wish. Its name is @code{Y}.

@reply{
@scheme|{
; Y : [[X ... -> Z] -> [X ... -> Z]] -> [X ... -> Z]
; the whole journey, from a function that takes one
; step when handed a function for the rest
(check-expect
 ((Y (lambda (trace)
       (lambda (ms r)
         (cond
           ((null? ms) r)
           (else (trace (cdr ms)
                        (through (car ms) r)))))))
  TOY (make-ray 'x 's))
 (trace-ray TOY (make-ray 'x 's)))
(define Y
  (lambda (f)
    ((lambda (x) (x x))
     (lambda (x)
       (f (lambda args (apply (x x) args)))))))
}|

@repl|{
> ((Y (lambda (trace)
        (lambda (ms r)
          (cond
            ((null? ms) r)
            (else (trace (cdr ms)
                         (through (car ms) r)))))))
   TOY (make-ray 0 1))
(up 0 -1/2)
}|

On the axis, slope −1/2: @Chapter[2]'s answer. I wrote @code{define} once, for @code{Y}, and @code{Y} does not call itself.
}}

@frame{
Take the wrapper off @code{Y}, and the step out of it. This is what is left.

@sketch|{
((lambda (x) (x x)) (lambda (x) (x x)))
}|

Do not run it. Say what it does.

@reply{
It hands a function to itself. That function hands its argument to itself. Which is the expression I started with. And again. It has no @code{null?} clause: it is the column with no last module.
}}

@frame{
You ran it.

@reply{
My tea is cold.
}}

@frame{
@code{Y} knows nothing about rays. @Chapter[3] had a second function on a ModuleStack. Write its step.

@reply{
@code{stack-length}. Handed @code{len}, a function that measures the rest, measure one module more.

@scheme|{
(check-expect
 ((Y (lambda (len)
       (lambda (ms)
         (cond
           ((null? ms) 0)
           ((gap? (car ms))
            (+ (gap-d (car ms)) (len (cdr ms))))
           (else (len (cdr ms)))))))
  TWO)
 (stack-length TWO))
}|

43/3, as before. I copied the body and turned the name into a parameter. I did not have to think.
}}

@frame{
Inside @code{Y} there is a parameter called @code{x}. What kind of data is it?

@reply{
A function. Look at the call, @code{(x x)}: it consumes something like itself.

@sketch|{
; A Self is a function: [Self -> [X ... -> Z]]
}|

A data definition that mentions itself. A ModuleStack does that too, but a ModuleStack may be @code{'()}. A Self has no clause that stops.
}}

@frame{
Then what stops @code{Y}?

@reply{
The step. Its @code{null?} clause answers without calling @code{trace}. The data stops the function. @code{Y} only promised to keep going while it was asked.
}}

@frame{
You had no @code{define}. Where did the recursion come from?

@reply{
From the data definition. A ModuleStack is @code{'()}, or a @code{cons} of a Module onto a ModuleStack. It mentions itself once, in its second clause. My step mentions @code{trace} once, in its second clause. That is the template of @Chapter[3], and @code{Y} had nothing to add to it.
}}

@frame{
Then say what @code{define} contributed.

@reply{
A word for “me”. Four lines of @code{lambda} can supply the word.
}}

@frame{
Recursion is not a feature of @code{define}. It is a consequence of a data definition that refers to itself. The template comes from the data. This construction is the ninth chapter of @emph{The Little Schemer}, replayed on a function of yours.

@reply{
Shall I write @code{Y} from now on?
}}

@frame{
No. @code{define} is the better notation, and you may have it back. But now you know what it was doing.

@reply{
One thing stays with me. The column with no last module. A microscope has a last module.
}}

@frame{
A microscope has. After @Chapter[8] you will meet a column that has none: the same cell, repeated without end. You will say what becomes of every ray in it, and you will not run it for ever.

@reply{
The tea will be glad.
}}

@exercises{
@bold{3x.1} Design @code{path} of exercise 3.1 as a step for @code{Y}, with no @code{define}. Check it against your @code{path} on @code{TOY}.

@bold{3x.2} Use @code{Y} to write, with no @code{define}, the function that consumes a natural number @code{n} and a ray and produces the ray after @code{n} gaps of length 1. A natural number is 0 or one more than a natural number. Where does that data definition mention itself, and where does your step mention its parameter?

@bold{3x.3} @emph{In your mind.} @code{(Y (lambda (trace) (lambda (ms r) r)))} is a function. What does it do to a ModuleStack and a ray? When you call it, how many times does the wrapped @code{(x x)} run? Then check the first answer.
}
