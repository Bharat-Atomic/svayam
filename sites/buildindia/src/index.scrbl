#lang scribble/manual
@(require racket/list "../../common.rkt")

@(define (stanza . lines)
   (nested #:style 'inset
           (para (add-between (remove* '("\n") lines) (linebreak)))))

@title[#:version ""]{Bootstrap}

@stanza{
We build a tool; the tool builds more,
and every tool rebuilds its source.
The end is where the first parts form,
and ending, it begins again.}

@stanza{
The beam that comes to see writes too;
the image is a change it made.
It's all paths till we look; one stays -
the asking shapes what answer comes.}

@stanza{
Collect each set that leaves out self,
then ask if this set holds itself:
inside, it must be kept outside;
kept out, it must be taken in.}

@stanza{
The smallest number none can name
in fewer than a hundred words.
We just named it, in twelve words flat -
it's named; therefore it isn't named.}

@stanza{
We swap each part the old tool had
with parts that it has made itself.
Once all are new, the old tool stands,
unchanged, and changed in every part.}

@stanza{
Three plates, all warped. We rub each pair
against the others, turn by turn.
They had no flat to learn flat from,
and flat is what they all become.}

@stanza{
No rule can prove its own rules sound;
it needs a ground it cannot reach.
So we ask atoms. Those don't drift -
but we built tools to ask them with.}

@stanza{
The line you guessed is no news, so
each line here is a small surprise.
But all surprise and no sense? noise.
The signal lives between the two.}

@stanza{
Unseen, we stand in all roles. Look -
and each of us becomes a name.
The list below is your own act
of measuring. Before, we blurred.}

@stanza{
To reach us, bring us one new thing,
a question we have not yet asked.
We'll answer, and the trade comes out
with both of us now holding more.}

@stanza{
Each step must cross the halfway first,
and halves of haves, without an end.
Yet in eight beats each line stands whole,
the last beat is the first again.}

@para{
Written by @hyperlink["https://atharvashukla.com"]{Atharva Shukla}
@linebreak[]
Built with @hyperlink["https://racket-lang.org"]{Racket}
@linebreak[]
@hyperlink["https://proof.in"]{proof.in}}

@section[#:tag "maintainer"]{Maintainer}

Commits and builds are
signed with the keys listed at @hyperlink["https://atharvashukla.com"]{https://atharvashukla.com}.

@(build-footer)
