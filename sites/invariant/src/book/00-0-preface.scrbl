#lang little-opticist/book
@matter[#:tag "preface"]{Preface}

@lede{For a student who has finished @emph{How to Design Programs} and has never designed a lens.}

@heading{What this book is}

An electron microscope is a column of lenses. An opticist is a person who can look at such a column and say where the electrons will land, how small the spot will be, and what stops it from being smaller.

You are not that person yet. But you can already do something most beginning opticists cannot: you can write down a data definition, let it shape a function, and test the function against examples you worked out by hand. This book claims that those three habits are most of optics.

So the book contains no physics that is not also a program. A ray is a pair of numbers. A column is a list. Tracing a ray is a fold. A lens that is not thin is a list you build with @code{map}. The laws of motion are a function that consumes a function. And the theorem at the centre of the book, Glaser's bell-shaped lens, turns out to be a problem you solve in @Chapter[8] wearing a costume you remove in @Chapter[12].

@heading{The language}

The programs are written in DrRacket, in a language made for this book: @code{#lang little-opticist}. Inside it is @code{sicm}, a Racket edition of @code{scmutils}, the library of Sussman and Wisdom's @emph{Structure and Interpretation of Classical Mechanics}; around that are @code{check-expect} and a few other things a student of HtDP expects to find. It is close to the language you finished HtDP in, and @Chapter[0] walks through the differences.

It was chosen for one thing the student languages cannot do. Here, a quoted symbol is a number you have not chosen yet:

@repl|{
> (+ 'a 'a)
(* 2 a)
}|

So where another book would test a claim with three numbers, this one can often test it with a symbol, which is every number at once. Several things you will merely check in the early chapters, you will @emph{prove} a few frames later, by handing the same function a symbol.

@heading{How to read it}

The chapters are dialogues, set as the Little books are: a rule, a question on the left, an answer on the right. Nobody is named. One voice asks. The other is yours.

Cover the right-hand column, answer the question aloud, then uncover it. If your answer differs, reread the frames above it, not the frame below it.

The book goes slowly on purpose. Most frames ask for one small step. If a frame seems too easy, answer it anyway; the next one leans on it.

Program text looks like this. Type it into the definitions window.

@sketch|{
; drift : Number Ray -> Ray
(define (drift d r) ...)
}|

An interaction looks like this. Type the line after the @code{>} at the prompt in the interactions window and compare.

@repl|{
> (* 2 (up 1 1/2))
(up 2 1)
}|

Every block of both kinds has been run. The @code{code/} folder holds one file per chapter, extracted from these pages by a script; each file follows the one before it, so opening a chapter's file and pressing Run gives you everything the book has built up to that point, and runs that chapter's tests. And every interaction printed here was put to Racket by that same script, in the way the interactions window does it, and compared with what the page says.

@heading{Two recipes}

You know the design recipe: six steps that take you from a problem to a function you can trust. This book teaches a second recipe beside it, for a piece of optics, and the two are the same recipe.

@grid{
 | To design a function | To design a piece of optics
1 | @bold{Data.} Say what the information is made of, and what it means. | @bold{State.} Say what must be written down about an electron to know where it goes next.
2 | @bold{Signature, purpose, header.} What goes in, what comes out, and one line on what it computes. | @bold{Planes and purpose.} Which plane goes in, which comes out, and one line on what the element must do to every ray.
3 | @bold{Examples}, worked by hand before the code. | @bold{Special rays}, traced by hand: on the axis, level, from the axis.
4 | @bold{Template.} The shape of the data is the shape of the function. | @bold{Invariant.} The symmetry of the field is the shape of the answer. Say what cannot change before you compute.
5 | @bold{Definition.} Fill in the template. | @bold{Law.} Fill in the physics.
6 | @bold{Tests.} The examples, run. Then a symbol, which is every example at once. | @bold{Checks.} The special rays, the invariant, a theorem, a second way.
}

Every program in the book is designed by the left-hand column, with every step on the page: data definition, signature, purpose, examples, template, definition, tests. Every lens is designed by the right-hand column. Watch the two columns keep step. By the end you will not be able to do one without the other.

The left-hand recipe is re-read for each kind of data, as in HtDP: atomic data, enumerations, itemizations, structures, lists, natural numbers, functions as values, generative recursion, accumulators. Each has its own template, and each turns up here because the optics needs it.

“It works” is not something this book allows anyone to say. A function is done when its examples pass, a symbol passes, and a theorem agrees. That last check is possible because of something unusual. The facts about Glaser's lens that this book leans on (the image at exactly 1/4, the magnification of exactly −1/4, the aberration coefficient 102/5 + 867π/32) are theorems checked by a proof assistant, in the @code{electron-optics} corpus. When your program prints @code{0.25}, you are not agreeing with another program. You are agreeing with a proof.

@heading{What you need}

@itemlist[
@item{DrRacket, which you have, and two packages that do not come with it: @code{rktsicm}, which is the language @code{sicm}, and @code{little-opticist}, the folder of that name beside this book, which is the book's own language. The setup page that comes with the book says how each is installed. On the machine this book was made on, that has been done.}
@item{A folder for your files, and one file in it for each chapter. Begin the file with @code{#lang little-opticist}, write the chapter's definitions and examples in it, and press Run.}
@item{No calculus. The book builds the two ideas it needs, slope and sum, as functions you can run.}
@item{No physics. The book states four laws of nature in plain words and asks you to trust them until you have read SICM, where they are derived. Everything else it derives in front of you.}
]

@heading{A debt}

The creed of this book is borrowed from @emph{Structure and Interpretation of Classical Mechanics}: that writing physics as programs forces you to say exactly what you mean. The form is borrowed from Friedman and Felleisen's @emph{The Little Schemer}; the method, from @emph{How to Design Programs}. The last chapter tells you which sections of SICM to open when you are done.

@heading{The road}

@grid{
Chapter | You build | You learn to see
0. A New Dialect | nothing much | fractions, symbols, tuples
1. Toys | @code{drift}, @code{kick} | a ray is two numbers
2. The Image | @code{toy}, @code{image-distance} | where rays meet again
3. A Column Is a List | @code{through}, @code{trace-ray} | tracing is a fold
4. Two Rays Tell All | @code{G}, @code{H} | nothing is ever squared
5. Four Numbers | @code{stack->transfer} | a column, compiled
6. What No Lens Can Change | @code{then}, @code{determinant} | the first invariant
7. Thick Lenses Are Many Thin Ones | @code{slice-lens} | a lens with length
8. Two Old Friends | @code{wave} | sine and cosine are rays
9. The Slope Machine | @code{D} | the lens equation
10. Laws | @code{euler-step}, @code{rk4-step} | a law is a function
11. The Bell | @code{bell}, @code{find-zero} | Glaser's lens, by brute force
12. The Watcher | @code{gaze}, @code{apparent} | the same lens, undisguised
13. Glaser in Disguise | @code{glaser-h}, @code{glaser-image} | a theorem, proved by @code{D}
14. The Turn | @code{integrate}, @code{glaser-turn} | why the picture rotates
15. Area Is Forever | @code{area} | what lenses cannot shrink
16. The Price of a Small Spot | @code{transmit}, @code{acceptance} | what an aperture costs
17. One Function to Rule the Ray | @code{hamiltonian->law} | laws, derived
18. The True Ray | @code{true-H}, @code{landing} | the image is not a point
19. What the Straight Line Forgot | @code{cs-by-rays}, @code{cs-by-integral} | spherical aberration
20. Colour | @code{off-colour}, @code{cc-by-integral} | chromatic aberration
21. The Probe | @code{probe}, @code{best-angle} | how small the spot can be
22. The Fine Print | nothing | what Scherzer assumed
23. Two Directions | @code{ray2}, @code{turn} | a ray out of its plane
24. Poles | @code{pole}, @code{push} | lenses that are not round
25. Three Corners | @code{flip} | two wrongs that cancel
26. The Kick of a Kick | @code{thick}, @code{corrector} | an error of the forbidden sign
27. Four Corners | @code{iso}, @code{stretched} | the other road, and a theorem
28. The Corrected Probe | @code{corrected}, @code{row-budget} | what a corrector buys, and for whom
29. The Wishlist | nothing | what to build next
}

Three interludes stand between chapters: after @Chapter[3], after @Chapter[8], and after the end. They are one story, and it is about this book.

A chapter is an evening, and most are short ones. Do not start the next until every frame of this one feels obvious.

@snack{Make tea first.}
