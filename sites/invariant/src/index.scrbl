#lang scribble/base
@; invariant.co.in: one page, with a book in it.
@;
@;   racket build.rkt        ../out/index.html, and beside it the PDF and the zip
@;
@; The forms are from little-opticist/press.rkt. Each chapter in book/ is a
@; program as well as a page: open one in DrRacket and press Run.
@(require little-opticist/press "../../common.rkt")

@(define owner       "Atharva Shukla")
@(define owner-site  "https://atharvashukla.com")

@title{Invariant}

@lede{The automaton: svayam.}

@; The site is one file, so @paged[] asks the page to show one chapter at a time.
@paged[]

@cover[#:title "The Little Opticist"
       #:art (here "lotus.svg")
       #:alt "A lotus in line: the paths of twenty-four electron rays as the focus is swept."
       #:author owner
       #:motto @list{(@bold{define} (opticist you) (opticist (read you)))}]{
Electron optics, one question at a time}

@chapters[
 #:then
 @list{
  @colophon{On the cover: a lotus, drawn by a program. Twenty-four rays leave one point of the axis, and the plane of focus is swept from the object to the image. Each curve is the path of one ray across the sample. It curls because a magnetic lens turns what it focuses (@Chapter[14]).}
  @downloads{@download["the-little-opticist.pdf"]{The book as a PDF} · @download["the-little-opticist.zip"]{The book, its language and every chapter as a program}}}
 "book/00-0-preface.scrbl"
 "book/00-a-new-dialect.scrbl"
 "book/01-toys.scrbl"
 "book/02-the-image.scrbl"
 "book/03-a-column-is-a-list.scrbl"
 "book/03x-a-column-with-no-name.scrbl"
 "book/04-two-rays-tell-all.scrbl"
 "book/05-four-numbers.scrbl"
 "book/06-what-no-lens-can-change.scrbl"
 "book/07-thick-lenses.scrbl"
 "book/08-two-old-friends.scrbl"
 "book/08x-the-endless-column.scrbl"
 "book/09-the-slope-machine.scrbl"
 "book/10-laws.scrbl"
 "book/11-the-bell.scrbl"
 "book/12-the-watcher.scrbl"
 "book/13-glaser-in-disguise.scrbl"
 "book/14-the-turn.scrbl"
 "book/15-area-is-forever.scrbl"
 "book/16-the-price-of-a-small-spot.scrbl"
 "book/17-one-function.scrbl"
 "book/18-the-true-ray.scrbl"
 "book/19-what-the-straight-line-forgot.scrbl"
 "book/20-colour.scrbl"
 "book/21-the-probe.scrbl"
 "book/22-the-fine-print.scrbl"
 "book/23-two-directions.scrbl"
 "book/24-poles.scrbl"
 "book/25-three-corners.scrbl"
 "book/26-the-kick-of-a-kick.scrbl"
 "book/27-four-corners.scrbl"
 "book/28-the-corrected-probe.scrbl"
 "book/40-the-wishlist.scrbl"
 "book/40x-a-language-of-ones-own.scrbl"
 "book/40y-coda.scrbl"
 "book/41-laws-and-commandments.scrbl"
 "book/42-the-kit.scrbl"
]

@section{Maintainer}

Commits and builds are
signed with the keys listed at @hyperlink[owner-site]{@|owner-site|}.

@(build-footer)
