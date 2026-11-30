#lang little-opticist/book
@chapter[0]{A New Dialect}

@lede{The language of this book is nearly the one you know. This chapter is about the “nearly”.}

@frame{
Open DrRacket. In the Language menu, choose “The Racket Language”. From now on the first line of a file says which language the file is written in.

Make a new file. Save it as @code{ch00.rkt}, in a folder of its own. Type this one line and press Run.

@sketch|{
#lang little-opticist
}|

@reply{
A pause of a second or two. Then the interactions window says the language is @code{little-opticist}, and shows its prompt.
}}

@frame{
In the student languages you chose a language from a menu. Here a language is a library, and a file names the one it wants. This one was made for this book. Inside it is @code{sicm}, the language that Sussman and Wisdom's book on mechanics is written in, with a few kindnesses added for a student of HtDP. Its whole text is at the back of the book, and it is short.

Now the prompt is waiting for an expression. Give it @code{(+ 1 2)}.

@reply{
@repl|{
> (+ 1 2)
3
}|
}}

@frame{
Some things have not changed. Try fractions.

@reply{
@repl|{
> (+ 1/2 1/3)
5/6
> (/ 3 4)
3/4
> (* 2/3 3/2)
1
}|

Exact fractions, as before. Where DrRacket draws one with a bar, one number above the other, I shall write it on one line.
}}

@frame{
And a definition, typed at the prompt.

@reply{
@repl|{
> (define (triple x) (* 3 x))
> (triple 1/6)
1/2
}|

The same as in the student languages.
}}

@frame{
Now the first difference. Multiply 3 by one tenth, twice: once as @code{1/10} and once as @code{0.1}.

@reply{
@repl|{
> (* 3 1/10)
3/10
> (* 3 0.1)
0.30000000000000004
}|

The second one is wrong! In the student languages @code{0.1} was exact.
}}

@frame{
In the student languages, @code{0.1} was secretly the fraction 1/10. Here a decimal point means: @emph{this number has been rounded to fit in the machine, and I know it.} Such numbers are called @emph{inexact}. What do you think happens when an exact number meets an inexact one?

@reply{
@repl|{
> (+ 1/2 0.25)
0.75
> (exact->inexact 1/3)
0.3333333333333333
}|

The answer is inexact. Rounding is catching.
}}

@frame{
Keep the two kinds apart in your mind: a slash means @emph{exactly}, a point means @emph{about}. @Chapter[7] will tell you when to want which. You may leave out the zero before a point, and this book often does: @code{.25} is @code{0.25}. Next: squares and roots.

@reply{
@repl|{
> (square 5)
25
> (sqrt 16)
4
> (sqrt 289/16)
17/4
> (sqrt 2)
1.4142135623730951
}|

SICM says @code{square} where HtDP said @code{sqr}. And the root of a perfect square stays exact, even for a fraction.
}}

@frame{
That last fact will matter in @Chapter[13]. Now the difference this language was chosen for. What is @code{'a}?

@reply{
A quoted symbol. In HtDP it was a kind of data, like a little string. You could compare two of them and that was all.
}}

@frame{
Add two of them.

@reply{
That should be an error. You cannot add symbols.

@repl|{
> (+ 'a 'a)
(* 2 a)
}|

It did not complain. It answered with… a formula?
}}

@frame{
In this language, a symbol handed to arithmetic is treated as @emph{a number you have not chosen yet}. The answer is whatever can be said about the result without choosing. Try some more.

@reply{
@repl|{
> (* 0 'a)
0
> (- (* 3 'a) 'a 'a 'a)
0
> (square (+ 'a 'b))
(+ (expt a 2) (* 2 a b) (expt b 2))
> (triple 'a)
(* 3 a)
}|

Zero times anything is zero, and it knows that without knowing @code{a}. And it multiplied out the square. My own @code{triple} works on a symbol too, though I never planned for that.
}}

@frame{
Think about the second of those. What have you learned about three times a number, less the number three times over?

@reply{
That it is zero. Not for the numbers I happened to try: for every number, because I never chose one.
}}

@frame{
A test with a number checks one case. A test with a symbol can check all of them. We shall use that again and again.

Next: structures. @code{define-struct} is still here, and we shall want it in @Chapter[3]. But for a handful of numbers that belong together, the language offers something new: the @emph{tuple}.

@reply{
@repl|{
> (up 3 4)
(up 3 4)
> (ref (up 3 4) 0)
3
> (ref (up 3 4) 1)
4
}|

@code{up} makes one, and @code{ref} takes a field out by its position, counting from zero. Like a structure whose fields have numbers for names.
}}

@frame{
Why it is called @code{up} is a story for SICM. Tuples have a talent that structures lack. Add two. Multiply one by 3.

@reply{
@repl|{
> (+ (up 1 2) (up 10 20))
(up 11 22)
> (* 3 (up 1 2))
(up 3 6)
> (* 'c (up 1 2))
(up c (* 2 c))
}|

Arithmetic goes through them, field by field. And symbols work inside.
}}

@frame{
Now the design recipe. Go back to the definitions window, and under your first line design a function as you always have: signature, purpose, examples, definition.

@reply{
@scheme|{
; double : Number -> Number
; twice a number
(check-expect (double 4) 8)
(check-expect (double 1/3) 2/3)
(define (double x) (+ x x))
}|
}}

@frame{
Add an example that tests every number at once.

@reply{
@scheme|{
(check-expect (double 'a) (* 2 'a))
}|
}}

@frame{
Press Run.

@reply{
@sketch|{
All 3 tests passed!
}|

@code{check-expect} works as it always did, and the examples may come before the definition. But the third test has no numbers in it. What does it mean for it to pass?
}}

@frame{
That the two sides are the same @emph{formula}, once each has been tidied. One passing test, and @code{double} is right for every number there is.
}

@frame{
For inexact numbers there is @code{check-within}, as before.

@reply{
@scheme|{
(check-within (* 3 .1) 3/10 1e-12)
(check-within (sqrt 2) 1.41421 1e-5)
}|
}}

@frame{
One new word. Each chapter will be a file of its own, and each will want what the chapters before it defined. When you begin @Chapter[1], make a new file, @code{ch01.rkt}, and give it a second line.

@sketch|{
#lang little-opticist
(follows "ch00.rkt")
}|

@reply{
“This file follows that one.” So in @code{ch01.rkt} I may use @code{double}?
}}

@frame{
And in @code{ch02.rkt}, if it follows @code{ch01.rkt}, and so on down the book. The tests of the earlier files are not run again: Run tests the file you are looking at.

The rest is a matter of spelling. Here is everything that is spelled differently.
}

@grid{
In the student languages | Here
choose the language in a menu | @code{#lang little-opticist} on the first line
@code{0.1} is exact | @code{0.1} is inexact; write @code{1/10} for exact
@code{(sqr x)} | still works; this book says @code{(square x)}, as SICM does
@code{(first l)}, @code{(rest l)}, @code{(empty? l)} | still work; this book says @code{(car l)}, @code{(cdr l)}, @code{(null? l)}
@code{(local [(define ...)] body)} | still works; this book puts the @code{define}s first inside the function
a structure for numbers you will add and scale | a tuple, @code{(up x s)}
a file uses what another file defined | @code{(follows "that-file.rkt")} on the second line
}

@frame{


@reply{
A short table. @code{car}, @code{cdr} and @code{null?} are the words of @emph{The Little Schemer}. I know those. And my other old friends?
}}

@frame{
Try them.

@reply{
@repl|{
> (build-list 5 square)
(list 0 1 4 9 16)
> (map double (list 1 2 3))
(list 2 4 6)
> (foldl + 0 (list 1 2 3 4))
10
> (foldl cons '() (list 1 2 3))
(list 3 2 1)
}|

All here, and a list is printed the way I would write it.
}}

@frame{
Last: you will make mistakes. Type @code{(car '())}.

@reply{
Red letters. @code{car: contract violation}. It expected a pair and was given the empty list. And the prompt is back.
}}

@frame{
Nothing is broken. Read the first line of a complaint: it nearly always names the function that was unhappy, and the next lines say what it wanted and what it got.

@reply{
Fractions and points. Symbols that are numbers. Tuples. One file following another. A table of spellings. It is less than I feared.
}}

@frame{
Then you are ready for one electron.
}

@exercises{
@ex{0.1} Without the machine: which of these are exact? @code{3/4}, @code{.75}, @code{(/ 3 4)}, @code{(/ 3. 4)}, @code{(sqrt 9/4)}, @code{(sqrt 3)}, @code{(* 2 1/2)}. Then check.

@ex{0.2} Predict, then try: @code{(- (square (+ 'a 'b)) (square (- 'a 'b)))}. What does it tell you about every pair of numbers?

@ex{0.3} Design @code{midpoint}, which consumes two tuples and produces the tuple halfway between them. Give it two numeric examples and one with symbols.

@ex{0.4} Use @code{foldl} to design @code{total}, which adds up a list of numbers. Then call it on a list of tuples. Why does it work?
}
