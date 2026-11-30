#lang little-opticist/book
@chapter[15]{Area Is Forever}

@lede{A beam is a list of rays. Lenses can reshape it and cannot shrink it.}

@frame{
One electron is not a microscope. A source sends out millions, from slightly different places, in slightly different directions. What is a beam?

@reply{
@scheme|{
; A Beam is one of:
; - '()
; - (cons Ray Beam)
; interpretation the rays of many electrons,
; all at the same plane.

; trace-beam : ModuleStack Beam -> Beam
; every ray of b, carried through ms
(check-expect
 (trace-beam TOY (list (make-ray 0 1) (make-ray 1 0)))
 (list (make-ray 0 -1/2) (make-ray -2 -1/2)))
(define (trace-beam ms b)
  (map (lambda (r) (trace-ray ms r)) b))
}|
}}

@frame{
Now a way of seeing a beam. Take a sheet of paper. For each ray make a dot: its height @code{x} across, its slope @code{s} up. Call the sheet the @emph{chart}. Where on the chart is the ray @code{(make-ray 1 0)}?

@reply{
One to the right, on the middle line. And @code{(make-ray 0 1)} is one up from the centre. A ray on the axis flying level is the centre itself.
}}

@frame{
A source reaches one unit either side of the axis, and sends electrons at slopes up to one either way. What does its beam look like on the chart?

@reply{
Every height from −1 to 1, and for each, every slope from −1 to 1. A filled square. I cannot list every ray, but I can list its corners.

@scheme|{
(define SQUARE
  (list (make-ray -1 -1) (make-ray 1 -1)
        (make-ray 1 1) (make-ray -1 1)))
}|
}}

@frame{
Send the corners through a gap of 3. Before you run it: which way does the top edge of the square move?

@reply{
The top edge is the rays with slope 1. They climb, so after 3 units their heights have grown by 3. The top edge slides right. The bottom edge is the rays that sink: it slides left.

@repl|{
> (trace-beam (list (make-gap 3)) SQUARE)
(list (up -4 -1) (up -2 -1) (up 4 1) (up 2 1))
}|

The square has become a leaning parallelogram.
}}

@frame{
And are the rays that were inside the square still inside the parallelogram?

@reply{
By the Law of Two Rays, a ray halfway between two corners stays halfway between them. So edges go to edges and the inside stays inside. I only ever need the corners.
}}

@frame{
How much of the chart does the beam cover now? There is an old recipe for the area of a figure with straight sides, from its corners taken in order. It uses this, for one corner and the next:

@scheme|{
; cross : Ray Ray -> Number
; x of the first times s of the second, minus
; x of the second times s of the first
(check-expect (cross (make-ray 1 0) (make-ray 0 1)) 1)
(check-expect (cross (make-ray 2 3) (make-ray 4 6)) 0)
(define (cross a b)
  (- (* (ray-x a) (ray-s b))
     (* (ray-x b) (ray-s a))))
}|

Compute @code{cross} for each corner and the one after it, the last corner being followed by the first. Add them all up, and halve.

@reply{
A list of corners, so the list template. In the last clause I need the first corner again, so I keep the whole beam within reach.

@scheme|{
; area : Beam -> Number
; the area of the chart region whose corners,
; in anticlockwise order, are the rays of b
; assume: b has at least one ray
(check-expect (area SQUARE) 4)
(check-expect
 (area (list (make-ray 0 0) (make-ray 4 0)
             (make-ray 0 3)))
 6)
(define (area b)
  ; Beam -> Number
  ; the crosses of each corner with the next,
  ; and of the last with the first of b
  (define (go l)
    (cond
      ((null? (cdr l))
       (cross (car l) (car b)))
      (else (+ (cross (car l) (cadr l))
               (go (cdr l))))))
  (/ (go b) 2))
}|

The square is 2 by 2: area 4. The triangle is half of 4 by 3: area 6. The recipe works.
}}

@frame{
Before you run anything more. The square had area 4. After the gap it is a parallelogram four times as wide at its widest. What is its area?

@reply{
It is wider but it leans, so I cannot tell by eye. The Third Commandment: name the invariant. Is it the area?
}}

@frame{
Look at @code{cross} again. You have computed that quantity before, under another name.

@reply{
@code{x} of one times @code{s} of the other, minus the other way round. If the two rays are what became of G and H, that is @code{g·dh − h·dg}.

@code{cross} is the determinant!
}}

@frame{
And what are G and H, on the chart?

@reply{
One step to the right and one step up: two sides of a little square of area 1. So the Law of the Determinant says: that unit square is carried to a parallelogram whose @code{cross} is exactly 1. Area 1.

Every little square is. So any region keeps its area.

@scheme|{
(check-expect
 (area (trace-beam (list (make-gap 3)) SQUARE)) 4)
(check-expect (area (trace-beam TOY SQUARE)) 4)
(check-expect (area (trace-beam TWO SQUARE)) 4)
(check-expect
 (area (trace-beam (slice-lens (bell-kk 3) -4 1/4 8)
                   SQUARE))
 4)
}|

Four, four, four, four. Exactly. Through gaps, lenses, and eight slices of Glaser's bell.
}}

@frame{
And for parts you have not chosen?

@reply{
@scheme|{
(check-expect
 (area (trace-beam ANY-COLUMN SQUARE))
 4)
}|

For every gap, lens, gap.
}}

@law["The Law of Area."]{
No column of gaps and lenses changes the area a beam covers on the chart. It can only change the shape.
}

@frame{
Opticists call that area the @emph{emittance} of the beam, and the law is Liouville's theorem. Look at the shape at the image plane of @code{TWO}, where the magnification is 1/6.

@reply{
@repl|{
> (trace-beam TWO SQUARE)
(list (up -1/6 -8) (up 1/6 -4) (up 1/6 8) (up -1/6 4))
}|

All the heights are within 1/6 of the axis: six times narrower. But the slopes now reach 8. A tall thin sliver, with the same area as the square.
}}

@figure["chart.svg"]{One beam on the chart at three planes, all drawn to one scale: height across, slope up. The gap shears it, the column squeezes it into a sliver, and its area is 4 throughout.}

@frame{
So a column designer who wants a spot six times smaller…

@reply{
…gets slopes at least six times steeper, because the area will not shrink. @Chapter[6] said it for one ray. This says it for the whole beam.
}}

@frame{
A microscope needs a small spot @emph{and} gentle slopes, because steep rays are the ones lenses treat worst, as you will see in @Chapter[19]. No lens can shrink the area. What can?

@reply{
Nothing that is made of gaps and lenses. I would have to throw some of the electrons away.
}}

@frame{
That is tomorrow, and it has a price.
}

@exercises{
@ex{15.1} Design @code{width} and @code{spread}, the largest distance from the axis and the largest steepness among the rays of a beam. For @code{SQUARE}, the product of the two is 1 at the source. Compute it at the image plane of @code{TWO}. It is not 1. The area is still 4. Sketch the chart at both planes and explain how both can be true.

@ex{15.2} Take the corners of @code{SQUARE} in @emph{clockwise} order. What does @code{area} produce? What has that to do with the sign of a magnification?

@ex{15.3} A thin lens of power @code{p} acts on @code{SQUARE}. Before running anything, say which way each edge moves on the chart. Then check with @code{(trace-beam (list (make-thin 'p)) SQUARE)}.

@ex{15.4} @emph{In your mind.} A beam covers a region of the chart 1/1000 wide and 1/100 tall, where it leaves the source. A column brings it to a spot 1/100000 wide. How tall, at least, is its region of the chart there?
}
