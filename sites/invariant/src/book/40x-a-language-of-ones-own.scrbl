#lang little-opticist/book
@interlude[#:tag "a-language-of-one-s-own"]{A Language of One's Own}

@lede{The first line of every file names a language. Somebody wrote it.}

@frame{
Read @code{TOY} aloud.

@reply{
@code{(list (make-gap 3) (make-thin 1/2) (make-gap 6))}. “Make”, three times. I am describing a column. I am not making anything. I want to write this.

@sketch|{
(column (gap 3) (thin 1/2) (gap 6))
}|
}}

@frame{
Can a function called @code{column} give you that? What happens to the arguments of a function?

@reply{
They are worked out before the function sees them. So @code{(gap 3)} would have to be a call that exists, and I never defined @code{gap}. No function can do it. I need something stronger than a function: a macro.
}}

@frame{
Are you sure?

@reply{
Yes.

@repl|{
> (gap 3)
(make-gap 3)
}|

No.
}}

@frame{
The @code{define-struct} of this language is Racket's, and it lets @code{gap} stand for @code{make-gap}. Nobody told you. So your @code{column} is?

@reply{
@code{list}. I have designed nothing.
}}

@frame{
Then want something that a function cannot give you. What are the first two Laws called?

@reply{
The Drift and the Kick. Those are the words I use when I talk about a column.

@sketch|{
(column (drift 3) (kick 1/2) (drift 6))
}|
}}

@frame{
Can a function give you that?

@reply{
@repl|{
> (drift 3)
drift: arity mismatch;
 the expected number of arguments does not match the given number
  expected: 2
  given: 1
}|

No. @code{drift} is taken: it consumes a distance and a ray. And @code{(drift 3)} is worked out before @code{column} is called. A function sees values. It never sees what I wrote.
}}

@frame{
What would have to see what you wrote?

@reply{
Something that runs before the program runs, and whose data is the program's text.
}}

@frame{
That is a @emph{macro}: a function from program text to program text. It is designed by the recipe, like any function. What does this one consume, and what does it produce?

@reply{
It consumes the text @code{(column (drift 3) (kick 1/2))}. It produces text that the language already understands. The word must not be worked out, so the macro puts a quote on it, and it becomes a symbol. The number must be worked out as usual, so the macro leaves it alone.

@sketch|{
(column (drift 3) (kick 1/2))
; becomes, before the program runs,
(list (column-module 'drift 3)
      (column-module 'kick 1/2))
}|

That is my example. It leaves a wish: @code{column-module}, an ordinary function.
}}

@frame{
Grant the wish first. What kind of data is the word?

@reply{
One of three words: an enumeration. One @code{cond} clause for each, and a last clause for everything else, which complains in our words.

@scheme|{
; column-module : Symbol Number -> Module.v2
; the module that word names, with n for its number;
; word is one of 'drift, 'kick, 'stop
(check-expect (column-module 'drift 3) (make-gap 3))
(check-expect (column-module 'kick 1/2)
              (make-thin 1/2))
(check-expect (column-module 'stop 1) (make-stop 1))
(define (column-module word n)
  (cond
    ((equal? word 'drift) (make-gap n))
    ((equal? word 'kick) (make-thin n))
    ((equal? word 'stop) (make-stop n))
    (else
     (error 'column
            "~a is not a kind of module" word))))
}|
}}

@frame{
Now the macro. @code{define-syntax-rule} takes a pattern and what the pattern becomes. Three dots after a part of the pattern mean: any number of these.

@reply{
@scheme|{
; column : program text -> program text
; (column (word e) ...) becomes, before the program
; runs, (list (column-module 'word e) ...)
(define-syntax-rule (column (word e) ...)
  (list (column-module 'word e) ...))

(check-expect (column (drift 3) (kick 1/2) (drift 6))
              TOY)
(check-expect
 (column (drift 3) (stop 1) (kick 1/2) (drift 6))
 STOPPED)
(check-expect (column (drift 'u) (kick 'p))
              (list (make-gap 'u) (make-thin 'p)))
}|

The two ways of writing the toy are the same list. And I can read the column aloud without saying “make”.
}}

@frame{
Misspell a word.

@reply{
@repl|{
> (column (drift 3) (lens 1/2))
column: lens is not a kind of module
}|

My own sentence, from the last clause of the @code{cond}. The @code{arity} a moment ago was the machine's.
}}

@frame{
Matthias Felleisen, in an essay called “Developing Developers”, states that as a theorem: compilers and run-time systems write their error messages assuming that the programmer knows the whole language. His corollary is a series of small languages, each of which knows only what its student knows. Who decides which language a file is in?

@reply{
Its first line. @code{#lang little-opticist}.
}}

@frame{
Which is what?

@reply{
A library. Four small files, printed in the last chapter, “The Kit”. It is @code{sicm}, and @code{check-expect}, and tidy printing, and @code{follows}, and a @code{define-struct} that can be seen into.
}}

@frame{
And the first line of the chapter you are in?

@reply{
@code{#lang little-opticist/book}. So this chapter is a program. The tests of @code{column} ran when the chapter ran.
}}

@frame{
And these sentences? What runs them?

@reply{
Nothing. The reader of that language blanks out every line that is not program text, and hands the rest to @code{#lang little-opticist}. I am a comment.
}}

@frame{
You have been called worse. Where is that reader?

@reply{
In the last chapter: the last of the four files, some hundred and fifty lines of plain Racket. So the book contains the program that reads the book. And that program reads the chapter it is printed in.
}}

@frame{
It reads every chapter twice. What is the second reading for?

@reply{
The page. The same reader hands the whole file, sentences and all, to Scribble, and Scribble sets the type. One file, read twice: Run takes what it computes, and the press takes what it says.
}}

@frame{
And the answers printed after each @code{>}?

@reply{
The same reader collects them, and Run compares each with what the prompt says. @code{(gap 3)} answered @code{(make-gap 3)} on this page because it answers so at the prompt. Had I printed what I was sure of, the chapter would not pass.
}}

@frame{
Your colleagues are building a small language of their own, for column design. Their Data Definitions document states that theorem as its motivation, and then gives a grammar: definitions, applications, @code{cond}, atomic data, structures. An application begins with a primitive or a variable. @code{drift}, @code{kick} and @code{through} can be written in it as they stand. What can that grammar not say?

@reply{
A function as an argument. A function as an answer. Every function there has a name, and every name is applied.
}}

@frame{
When did the optics of this book first demand a function as an argument?

@reply{
@Chapter[7]. A lens with length is described by its stiffness, and the stiffness is a function of @code{z}. Then a Law was a function. Then @code{D} consumed a function and produced one. A language for optics needs @code{lambda}.
}}

@frame{
The corollary was a series, each language adding one idea when the problems demand it. Their problems have reached the next one.

@reply{
One thing more. The prime, the dot over a letter, the long S of the integral, @emph{d/dz}. Each of those is a little language too.
}}

@frame{
Mathematicians and physicists have been inventing them for three hundred years, and not one came with a grammar.

@reply{
We write the grammar. And their lenses focus.
}}

@frame{
They do. The joke is theirs to keep. Now count. Three times in this book a thing has been handed itself.

@reply{
A function, in @code{Y}. A column, settled by one of its own cells. And a book, read by a program that is printed in it. Is that all?
}}

@frame{
That is all.
}

@snack{Make tea. Then open the last chapter and read the reader.}

@exercises{
@ex{L.1} The other people who say “lens” are down the corridor. To a functional programmer, a lens is two functions for one field of a structure: a getter, which consumes the whole and produces the field, and a setter, which consumes a new value for the field and the whole, and produces a new whole. Design one for @code{ray-s}. It should obey three laws: set what you got, and nothing changes; get what you set, and it is what you set; set twice, and only the second counts. State each as a @code{check-expect} with symbols.

@ex{L.2} Teach @code{column} a fourth word, @code{lens}, for a thick lens of stiffness 1: @code{(lens 2)} stands for a uniform lens of length 2 in 100 slices. One word now names a hundred slices. Which function changes, what does it produce now, and what must the macro do with the answers?

@ex{L.3} @emph{In your mind.} @Chapter[0] said: “Here a language is a library, and a file names the one it wants.” Open “The Kit” and find the two lines that make that sentence true.
}
