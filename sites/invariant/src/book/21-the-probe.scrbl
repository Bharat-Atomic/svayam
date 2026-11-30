#lang little-opticist/book
@chapter[21]{The Probe}

@lede{In which lengths get their metres back, and four blurs fight over one spot.}

@frame{
A scanning electron microscope forms an image of its source on the specimen. That image is called the @emph{probe}, and the smaller it is, the finer the detail the microscope can show. You now know three things that keep it from being a point. Name them.

@reply{
The source itself has some size, and the probe is its image, so it has the size of the source times the magnification. Spherical aberration smears it by an amount that goes as the cube of the arrival slope. Chromatic aberration smears it by an amount that goes as the slope times the spread of colour.
}}

@frame{
So close the aperture and let the slopes be tiny. What stops you?

@reply{
Current: @Chapter[16]. But if I were patient, nothing. The probe would shrink to the image of the source.
}}

@frame{
Something does stop you, and it is the fourth and last law I shall ask you to take on trust. An electron is also a wave. Its wavelength is a constant of nature, named after Max Planck, divided by its momentum. And a wave that converges in a cone of half-angle @code{b} cannot be brought to a spot much smaller than 0.61 wavelengths divided by @code{b}.

@reply{
Divided by @code{b}? Then a @emph{narrower} cone makes a @emph{bigger} spot. That is the opposite of everything else.
}}

@frame{
It is called @emph{diffraction}. So there will be a best angle, neither too open nor too closed, and finding it is the first task of every column designer. First we need metres. So far every length was in half-widths and every momentum was 1. Here are four constants of nature.

@scheme|{
(define E-CHARGE 1.602176634e-19) ; coulombs
(define E-MASS 9.1093837015e-31)  ; kilograms
(define LIGHT 299792458.)         ; metres a second
(define PLANCK 6.62607015e-34)    ; joule seconds
}|

An electron accelerated through @code{v} volts has gained an energy of its charge times @code{v}. For a slow electron the momentum is the square root of twice the mass times that energy. For a fast one, relativity adds a term. The word @code{momentum} already means something in @code{mechanics}, so pick another name.

@reply{
@scheme|{
; volts->momentum : Number -> Number
; the momentum, in kilogram metres a second, of
; an electron accelerated through v volts
(check-within (volts->momentum 10000)
              5.4291e-23 1e-26)
(define (volts->momentum v)
  (let ((t (* E-CHARGE v))
        (mc2 (* E-MASS (square LIGHT))))
    (/ (sqrt (+ (square t) (* 2 t mc2))) LIGHT)))

; wavelength : Number -> Number
; the wavelength, in metres, of such an electron
(check-within (wavelength 10000) 1.2205e-11 1e-15)
(define (wavelength v)
  (/ PLANCK (volts->momentum v)))
}|

At ten thousand volts the wavelength is 12 millionths of a millionth of a metre. An atom is twenty times bigger.
}}

@frame{
Which is why people build electron microscopes. Now redeem a promise from @Chapter[11]. The strength @code{q} is the square of: charge, times peak field, times half-width, over twice the momentum. Turn it around.

@reply{
@scheme|{
; peak-field : Number Number Number -> Number
; the field, in tesla, at the centre of a Glaser
; lens of strength q and half-width a metres,
; for electrons of v volts
(check-within (peak-field 3 .002 10000) .587 1e-3)
(define (peak-field q a v)
  (/ (* 2 (sqrt q) (volts->momentum v))
     (* E-CHARGE a)))
}|

.587 tesla, as you said.
}}

@frame{
And the spread of colour. In @Chapter[20] you said the momentum is off by half the fraction the energy is off by. With relativity the half becomes a little more.

@reply{
@scheme|{
; momentum-spread : Number Number -> Number
; the fraction by which momentum varies in a beam
; of v volts whose energies are spread over de volts
(check-within (momentum-spread 10000 .6)
              3.029e-5 1e-8)
(define (momentum-spread v de)
  (let ((t (/ (* E-CHARGE v)
              (* E-MASS (square LIGHT)))))
    (* (/ de v) (/ (+ 1 t) (+ 2 t)))))
}|
}}

@frame{
Now data definitions for the two ends of a column. Each is a few numbers with names.

@reply{
Two structures.

@scheme|{
; A Source is (make-source Number Number Number)
; interpretation (make-source d de v) is an
; electron source that appears d metres across,
; whose electrons have energies spread over de
; volts, accelerated through v volts.
(define-struct source (d de v))

; An Objective is
;   (make-objective Number Number Number)
; interpretation (make-objective a zo zi) is a
; Glaser lens of half-width a metres that images
; the plane at zo onto the specimen at zi; zo and
; zi are in half-widths from the centre of the lens.
(define-struct objective (a zo zi))
}|

The Objective has no strength?
}}

@frame{
Does it need one?

@reply{
No: @code{strength-for} gives it, from @code{zo} and @code{zi}. The operator has already focused.
}}

@frame{
Here is a source of a common kind, a hot zirconium-coated tungsten needle, and a plausible objective: two millimetres of half-width, the source 80 millimetres up the column, the specimen 2 millimetres below the centre of the lens.

@scheme|{
(define NEEDLE (make-source 2e-8 .6 10000))
(define OBJ (make-objective .002 -40 1))
}|

What do you need to know about the lens, to compute the probe?

@reply{
Its magnification, and its two aberration coefficients, referred to the image, in metres. Those do not depend on the aperture, so I should compute them once and keep them. A compiler again, as in @Chapter[5].

@scheme|{
; An Optics is (make-optics Number Number Number)
; interpretation (make-optics m cs cc) is what a
; lens does at its image: it magnifies by m, with
; spherical and chromatic aberration coefficients
; cs and cc, in metres, both referred to the
; slopes at the image.
(define-struct optics (m cs cc))

; objective->optics : Objective -> Optics
(define (objective->optics o)
  (let* ((zo (objective-zo o))
         (zi (objective-zi o))
         (q (strength-for zo zi))
         (m (glaser-mag q zo)))
    (make-optics
     m
     (* (objective-a o)
        (cs-at-image (cs-by-integral q zo zi) m))
     (* (objective-a o)
        (square m)
        (cc-by-integral q zo zi)))))

(define OPT (objective->optics OBJ))
}|

@repl|{
> OPT
(make-optics
 -0.03534429...
 0.00213946...
 0.00419029...)
> (peak-field (strength-for -40 1) .002 10000)
0.3061198... 
}|

It demagnifies 28 times. Cs is 2.1 millimetres and Cc is 4.2 millimetres. The field is .31 tesla.

@scheme|{
(check-within (optics-m OPT) -.035344 1e-6)
(check-within (optics-cs OPT) .0021395 1e-7)
(check-within (optics-cc OPT) .0041903 1e-7)
}|
}}

@frame{
Those are respectable numbers for a real instrument. Now the budget. Your colleagues have already written its data definition.

@reply{
@scheme|{
; A Blur is
;   (make-blur Number Number Number Number)
; interpretation (make-blur geo sph chr dif) is
; the probe-size budget where the source is imaged.
; Each number is the diameter, in metres, the probe
; would have if only that effect acted: geo from
; the size of the source, sph from spherical
; aberration, chr from chromatic aberration, dif
; from diffraction.
(define-struct blur (geo sph chr dif))
}|
}}

@frame{
For rays that arrive at slopes up to @code{b}: the image of the source is its size times the magnification. The spherical disc, at the plane where it is narrowest, has a diameter of half of Cs times @code{b} cubed. The chromatic disc is Cc times @code{b} times the momentum spread. The diffraction disc is 0.61 wavelengths over @code{b}.

@reply{
@scheme|{
; probe : Source Optics Number -> Blur
; the blur budget of the probe when rays arrive
; at slopes up to b
(define (probe src opt b)
  (make-blur
   (* (abs (optics-m opt)) (source-d src))
   (* 1/2 (optics-cs opt) (cube b))
   (* (optics-cc opt) b
      (momentum-spread (source-v src)
                       (source-de src)))
   (/ (* .61 (wavelength (source-v src))) b)))
}|
}}

@frame{
A caution. The factors 1/2 and 0.61, and a factor of 1 that you cannot see in the chromatic term, depend on what one means by the diameter of a fuzzy disc. These are the ones your colleagues' corpus uses. Their data definition speaks of the disc that holds half the current, for which the usual factors are a little different. When they settle it, you change four numbers.

@reply{
And the total? Do I add the four?
}}

@frame{
If four independent causes each nudge an electron sideways at random, the nudges do not line up. They combine as the sides of a right triangle do: square, add, take the root.

@reply{
@scheme|{
; blur-total : Blur -> Number
; the diameter of the probe when all four act
(check-expect (blur-total (make-blur 2 4 5 6)) 9)
(define (blur-total bl)
  (sqrt (+ (square (blur-geo bl))
           (square (blur-sph bl))
           (square (blur-chr bl))
           (square (blur-dif bl)))))

; in-nm : Number -> Number
; metres as nanometres, to two decimal places
(check-within (in-nm 1.234e-9) 1.23 1e-9)
(define (in-nm x) (/ (round (* x 1e11)) 100))

; budget : Blur -> [List-of Number]
; geo, sph, chr, dif and the total, in nanometres
(define (budget bl)
  (map in-nm
       (list (blur-geo bl) (blur-sph bl)
             (blur-chr bl) (blur-dif bl)
             (blur-total bl))))
}|

@repl|{
> (budget (probe NEEDLE OPT .002))
(list 0.71 0.01 0.25 3.72 3.8)
> (budget (probe NEEDLE OPT .005))
(list 0.71 0.13 0.63 1.49 1.77)
> (budget (probe NEEDLE OPT .01))
(list 0.71 1.07 1.27 0.74 1.95)
> (budget (probe NEEDLE OPT .02))
(list 0.71 8.56 2.54 0.37 8.96)
}|

At two thousandths the probe is 3.8 nanometres and nearly all of it is diffraction. At twenty thousandths it is 9 nanometres and nearly all of it is spherical. In between it dips below 2.
}}

@figure["probe.svg"]{The four blurs and their total against the arrival slope, for the needle source and the objective of this chapter. Diffraction falls, the aberrations rise, and the probe is smallest where they trade places.}

@frame{
Find the bottom of the dip.

@reply{
I could do something clever. But a list of candidate angles and a fold that remembers the best one so far will do.

@scheme|{
; ANGLES : [List-of Number]
; slopes from 1 to 100 thousandths, 100 to a decade
(define ANGLES
  (build-list
   201
   (lambda (i) (* 1/1000 (expt 10 (/ i 100))))))

; best-angle : Source Optics -> Number
; the arrival slope that makes the smallest probe
(define (best-angle src opt)
  (define (total b) (blur-total (probe src opt b)))
  (foldl
   (lambda (b best) (if (< (total b) (total best)) b best))
   (car ANGLES)
   (cdr ANGLES)))
}|

@repl|{
> (best-angle NEEDLE OPT)
0.006918...
> (budget (probe NEEDLE OPT (best-angle NEEDLE OPT)))
(list 0.71 0.35 0.88 1.08 1.6)
}|

A probe of 1.6 nanometres, with rays arriving at slopes up to seven thousandths.

@scheme|{
(check-within (best-angle NEEDLE OPT) .0069 2e-4)
(check-within
 (blur-total (probe NEEDLE OPT (best-angle NEEDLE OPT)))
 1.6e-9
 1e-11)
}|
}}

@frame{
Sixteen ångströms, from a needle, a coil and some iron. Read the budget at the best angle like a designer. Who is to blame?

@reply{
Diffraction is the largest, then colour, then the source, and spherical aberration last. Nobody dominates. That must be what “best” means: if one term were far bigger than the rest, I could trade it down against the others.
}}

@frame{
What would you change to do better?

@reply{
Raise the voltage. The wavelength shrinks, so diffraction shrinks. The same 0.6 volts is a smaller fraction, so colour shrinks. Both of my biggest terms improve.
}}

@frame{
And what does it cost?

@reply{
For the same strength, @code{peak-field} must rise in proportion to the momentum. At 30 000 volts…

@repl|{
> (peak-field (strength-for -40 1) .002 30000)
0.5353... 
}|

More current in the coil, and more heat.
}}

@frame{
And iron stops helping at about two tesla, so a smaller or stronger lens soon has nowhere to go. And there are specimens that 30 000 volts will burn or see straight through. Every term in the budget is somebody's constraint. What else?

@reply{
Bring the specimen closer to the lens, so that the lens is stronger and its aberrations smaller. Exercise 19.3 hinted at it. Or move the source further away, to shrink its image, and pay in current. Or buy a source with less energy spread.
}}

@frame{
You are speaking as an opticist does. Look at the signature of what you have built: a Source and an Objective go in, a Blur comes out, and in between are a field, two rays, two sums, and a square root. Every piece of it you designed from a data definition and tested against a number you could trust.

@reply{
Most of them against theorems. And some of them I proved.
}}

@frame{
That is the part your colleagues will envy.
}

@exercises{
@ex{21.1} Run the same column at 1000, 3000 and 30 000 volts, refocusing each time (the Objective stays the same; why?). Tabulate the best angle and the budget. Which term is to blame at low voltage?

@ex{21.2} Vary the working distance: keep the source at −40 and put the specimen at @code{zi} = 0, 1/2, 1 and 2. For each, compute the Optics, the best probe, and the peak field. Explain the trend using the weight @code{h} to the fourth power from @Chapter[19].

@ex{21.3} The current in the probe is the brightness of the source, times the area of the image of the source, times the solid angle of the cone, which for a narrow cone is π times @code{b} squared. Design @code{probe-current}. Our needle has a brightness of about 5·10¹¹ amperes per square metre per unit solid angle at 10 000 volts. How many electrons a second arrive in the 1.6 nanometre probe? (One ampere is 6.24·10¹⁸ electrons a second.)

@ex{21.4} The aperture that sets @code{b} is a real hole in a real plate. Suppose it sits at the centre of the lens, @code{z} = 0. Use @code{glaser-h}, the magnification, and the half-width to design @code{hole-radius}, which consumes an Objective and an arrival slope @code{b} and produces the radius of the hole in metres. How big is the hole for the best angle? Could you drill it?
}
