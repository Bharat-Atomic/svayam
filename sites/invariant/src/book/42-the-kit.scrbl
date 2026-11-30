#lang little-opticist/book
@matter[#:tag "the-kit"]{The Kit}

@lede{The files in this book that you did not write.}

The language of the book, @code{#lang little-opticist}, is four small files. They are printed here in full, so that nothing in the book is hidden from you, and so that the book contains its own language. They are written in plain Racket, and they use things HtDP did not teach: assignment (@code{set!}), macros (@code{define-syntax}), modules inside modules (@code{module+}), readers, and @code{eval}. @emph{The Seasoned Schemer} teaches the first; @emph{The Little Schemer} ends with the last; the Racket Guide has the rest. Read them when you are curious, not before.

@heading{The kit}

@code{check-expect}, @code{check-within}, the tidy answers at the prompt, @code{follows}, and two tools for @Chapter[18].

@kit["kit.rkt"]

@heading{The language}

@code{sicm}, the kit, and five kindnesses.

@kit["main.rkt"]

The reader of @code{#lang little-opticist} is two lines: read the file as usual, and hand it to the language above.

@kit["lang/reader.rkt"]

@heading{The book's own reader}

Every chapter of this book begins with the line @code{#lang little-opticist/book}. That makes the chapter a program: open @code{book/01-toys.scrbl} in DrRacket, press Run, and @Chapter[1] runs, tests and all, with everything it defines at your prompt.

It also makes the chapter a page. The words of a chapter are written for Scribble, the language in which Racket's own manuals are written: @code{raco scribble} asks the same file for its other reading and sets it in type. This is the reader that gives a file both.

@kit["book/lang/reader.rkt"]

The second reading needs one file more. @code{press.rkt} says what a frame, a law and a block of program text are when they are printed, and a style sheet beside it says how they look. That is typography and not language, so it is not printed here. It sits in the same folder as these four.
