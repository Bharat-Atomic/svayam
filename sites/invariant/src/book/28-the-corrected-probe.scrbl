#lang little-opticist/book
@chapter[28]{The Corrected Probe}

@lede{What a corrector buys, and for whom.}

@frame{
You have a corrector. @Chapter[26] built one from hexapoles, @Chapter[27] another from quadrupoles and octupoles. Each removes the round cubic error of an objective. In @Chapter[21] that error had a column of its own in the budget. Which?

@reply{
@code{sph}. Half of Cs times the cube of the arrival slope.
}}

@frame{
Design the function that says what a perfect corrector does to an Optics.

@reply{
It consumes an Optics and produces one. The magnification stays. The chromatic coefficient stays: nothing in the last six chapters touched colour. Cs becomes zero.

@scheme|{
; corrected : Optics -> Optics
; the same lens, with its spherical aberration
; removed and nothing else changed
(check-expect (corrected (make-optics -1/4 2 3))
              (make-optics -1/4 0 3))
(define (corrected opt)
  (make-optics (optics-m opt) 0 (optics-cc opt)))
}|
}}

@frame{
One example. Is one enough?

@reply{
An Optics is a structure with no cases, so the function has no @code{cond}. One example with three different numbers in it shows which field goes where.
}}

@frame{
Before you run anything. The needle and the objective of @Chapter[21] made a probe of 1.6 nanometres. The corrector deletes one of four blurs. What do you expect?

@reply{
A quarter off?

No. The blurs add as squares, so the largest ones rule. At the best angle the budget was 0.71, 0.35, 0.88, 1.08. The spherical term was the @emph{smallest}. I expect very little.
}}

@frame{
Run it.

@reply{
I want the budget at the best angle, and the best angle will move.

@scheme|{
; best-probe : Source Optics -> [List-of Number]
; the budget, in nanometres, at the arrival slope
; that makes the probe smallest
(check-expect (best-probe NEEDLE OPT)
              (budget (probe NEEDLE OPT
                             (best-angle NEEDLE OPT))))
(define (best-probe src opt)
  (budget (probe src opt (best-angle src opt))))
}|

@repl|{
> (best-probe NEEDLE OPT)
(list 0.71 0.35 0.88 1.08 1.6)
> (best-probe NEEDLE (corrected OPT))
(list 0.71 0 0.96 0.98 1.55)
}|

From 1.60 to 1.55.
}}

@frame{
Three parts in a hundred, for a device the world needed fifty years to build. Read the second line and say why.

@reply{
With @code{sph} gone the best angle opened a little: nothing cubic punished it. Diffraction fell from 1.08 to 0.98. But the chromatic blur grows with the angle, and it rose from 0.88 to 0.96. Colour took the place the cube left.
}}

@frame{
Scherzer proved two sums of squares. We broke one.

@reply{
And the other was waiting behind it.
}}

@law["The Law of the Budget."]{
A correction is worth what the corrected term was worth in the sum. Read the budget before you build.
}

@frame{
Then find a machine in which the cube @emph{is} a large term. Which numbers in a Source make the other three blurs small?

@reply{
@code{geo} is the size of the source: make it finer. @code{chr} is the energy spread: make it narrower. @code{dif} is the wavelength: make the electrons faster.
}}

@frame{
Make one. Two nanometres across, three tenths of a volt, two hundred thousand volts.

@reply{
@scheme|{
; a fine, cold source of fast electrons
(define SHARP (make-source 2e-9 .3 200000))
}|

@repl|{
> (best-probe SHARP OPT)
(list 0.07 0.17 0.02 0.28 0.34)
> (best-probe SHARP (corrected OPT))
(list 0.07 0 0.07 0.07 0.13)
> (best-angle SHARP OPT)
0.00537...
> (best-angle SHARP (corrected OPT))
0.02041...
}|

Now the cube is the second-largest term. Removing it lets the angle open four times wider, and the probe falls from 0.34 nanometres to 0.13.
}}

@frame{
By what factor?

@reply{
2.6. And 0.13 nanometres is about the distance between two atoms in a crystal.
}}

@frame{
That is the instrument the corrector was invented for: a fine source, fast electrons, a thin specimen. Now a machine of the other kind. Your colleagues have studied a real column with a tungsten hairpin for a source. At ten thousand volts their table gives it a magnification of 7.88e-5 on a source fifty micrometres across, Cs of 76.6 millimetres, Cc of 20.3, and a half-angle of 2.7 thousandths. Whose conventions is their table in?

@reply{
Not @Chapter[21]'s. I have read it. Their diffraction disc is 1.22 wavelengths over the half-angle, and their chromatic disc is Cc times the half-angle times the energy spread over the energy. So I must not reuse @code{probe}. Two budgets with one name and two meanings is how a factor of two gets into a meeting.
}}

@frame{
Then the first step again.

@reply{
A data definition, with every convention in its interpretation.

@scheme|{
; A Row is
;   (make-row Number Number Number Number
;             Number Number Number)
; interpretation (make-row v m d0 cs cc de alpha) is
; one line of the column study: beam voltage v in
; volts; magnification m; source diameter d0, and
; coefficients cs and cc at the image, in metres;
; energy spread de in volts; half-angle alpha at
; the image.
(define-struct row (v m d0 cs cc de alpha))

(define TUNGSTEN
  (make-row 10000 7.88e-5 50e-6 .0766 .0203 1 .0027))

; row-budget : Row -> [List-of Number]
; the study's four discs and the root of the sum of
; their squares, in nanometres: source, spherical,
; chromatic, diffraction, total
(define (row-budget r)
  (let* ((a (row-alpha r))
         (four
          (list (* (abs (row-m r)) (row-d0 r))
                (* 1/2 (row-cs r) (cube a))
                (* (row-cc r) a (/ (row-de r) (row-v r)))
                (/ (* 1.22 (wavelength (row-v r))) a))))
    (map in-nm
         (append four
                 (list (sqrt (foldl + 0
                                    (map square four))))))))
}|

@repl|{
> (row-budget TUNGSTEN)
(list 3.94 0.75 5.48 5.51 8.75)
}|

Their table says 3.9, 0.7, 5.5, 5.6 and 8.8. It is their row.
}}

@frame{
Which step of the recipe was that?

@reply{
The sixth. Their table was the example, and it came before the function.
}}

@frame{
Correct the row.

@reply{
@scheme|{
; row-corrected : Row -> Row
; the same line with the spherical aberration removed
(define (row-corrected r)
  (make-row (row-v r) (row-m r) (row-d0 r) 0
            (row-cc r) (row-de r) (row-alpha r)))
}|

@repl|{
> (row-budget (row-corrected TUNGSTEN))
(list 3.94 0 5.48 5.51 8.72)
}|

8.75 to 8.72.
}}

@frame{
Three hundredths of a nanometre. The coefficient of that lens is 77 millimetres. In @Chapter[21] two millimetres seemed large. How can 77 not matter?

@reply{
Because it is multiplied by the cube of 2.7 thousandths. The aperture keeps the beam so narrow that the cube never bites. And the aperture is that narrow because of the other two terms: 5.48 and 5.51. They are balanced already.
}}

@frame{
That is an assertion. Open the aperture and look.

@reply{
@scheme|{
; row-at : Row Number -> Row
; the same line seen through another aperture
(define (row-at r a)
  (make-row (row-v r) (row-m r) (row-d0 r) (row-cs r)
            (row-cc r) (row-de r) a))
}|

@repl|{
> (row-budget (row-at TUNGSTEN .002))
(list 3.94 0.31 4.06 7.44 9.36)
> (row-budget (row-at (row-corrected TUNGSTEN) .004))
(list 3.94 0 8.12 3.72 9.76)
> (row-budget (row-at (row-corrected TUNGSTEN) .006))
(list 3.94 0 12.18 2.48 13.04)
}|

Narrower, and diffraction takes over: 9.36. Wider and corrected, and colour takes over: 9.76, then 13. Whoever chose 2.7 thousandths knew where the two terms cross.
}}

@frame{
So what limits that machine?

@reply{
Colour and the wave, in equal parts, and behind them the size of the source. A hot hairpin a volt wide, at ten thousand volts. To make its probe smaller: a colder, finer source, or faster electrons, or a smaller Cc. A corrector for Cs is the one thing that would not help.
}}

@frame{
And you know it from one line of a budget.

@reply{
Before building anything.
}}

@frame{
One more reading. In the corrected sharp instrument, what is left?

@reply{
0.07, 0, 0.07, 0.07. Source, colour and the wave, in equal parts. To halve it, all three must fall together.
}}

@frame{
And colour needs a corrector of its own, which we have not built. A hexapole does not touch the first-order rays, and Scherzer's second sum stays positive until an electric quadrupole joins the magnetic ones. That corrector exists. It is a harder machine than the one in @Chapter[26], and it asks more of the power supplies: for a probe under a tenth of a nanometre, fields steady to one part in ten million.

@reply{
Each sum of squares that is broken uncovers the next thing that was hiding behind it.
}}

@frame{
That is the whole history of the microscope.

@reply{
Is that all?
}}

@frame{
That is all.
}

@snack{The kettle has been on since Chapter 22.}

@exercises{
@ex{28.1} @Chapter[26]'s @code{k-for} consumes the round cubic error @code{c} of a thin lens. A real lens is described by its coefficient Cs and its focal length @code{f}, and it errs toward the axis by Cs over the fourth power of @code{f}, times the cube of the height. Design @code{k-for-lens}, which consumes Cs, @code{f} and the length of each hexapole and produces the strength that cancels. Write one of its examples with symbols only, so that it is the purpose statement, run.

@ex{28.2} For a corrected lens only two terms of the total depend on the angle, one growing and one shrinking. Find the best angle on paper, as the angle at which they are equal, and design @code{corrected-best-angle}. Compare it with @code{best-angle} on @code{(corrected OPT)}. How close is close enough, given how @code{ANGLES} was built?

@ex{28.3} Design @code{dominant}, which consumes a budget and produces the name of its largest blur: one of @code{'source}, @code{'spherical}, @code{'chromatic}, @code{'diffraction}. That is an enumeration; write its data definition first. What should it say of the corrected sharp instrument?

@ex{28.4} @code{row-at} and @code{row-corrected} are one template filled in twice: each copies six fields and changes one. Abstract them, and say which recipe from HtDP you used.
}
