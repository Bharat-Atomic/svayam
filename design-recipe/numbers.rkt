;; Numbers
;;
;; Type and Exactness are independent concepts. 
;;

; Number                         number?  complex?
;   Real                         real?
;     Rational                   rational?
;       Integer                  integer?
; 
; interpretation each level is a subset of the level above it.
; integer? => rational? => real? => number? Where "=>" is an implication.
; Each level holds both exact and inexact numbers.


;; Grammar

;; See: Grammar of Numbers

; A Number is one of:
; - Real
; - ExactComplex
; - InexactComplex
; interpretation a point in the complex plane.

; A Real is one of:
; - ExactRational
; - Flonum
; interpretation a point on the number line.

; A Rational is one of:
; - ExactRational
; - FiniteFlonum
; interpretation Real other than +inf.0, -inf.0 and +nan.0.

; An Integer is one of:
; - ExactInteger
; - FiniteFlonum
; interpretation a whole number, may or may not be exact

; An ExactNumber is one of:
; - ExactRational
; - ExactComplex
; interpretation a number with no rounding error

; An InexactNumber is one of:
; - Flonum
; - InexactComplex
; interpretation a number that may carry rounding error

; An ExactRational is (/ n d) where:
; - n is an ExactInteger
; - d is an ExactPositiveInteger
; interpretation a fraction with no rounding error
; constraint n and d share no common factor

; An ExactInteger is one of:
; - Natural
; - (- ExactPositiveInteger)
; interpretation a whole number of unlimited size

; A Natural is one of:
; - 0
; - (add1 Natural)
; interpretation a counting number

; An ExactPositiveInteger is (add1 Natural)

; A Fixnum is an ExactInteger n where: 
; n is more than or equal to the most negative fixnum and less than
; or equal to the most positive fixnum.
; interpretation a whole number that fits in a machine word so that no
; allocation is required when doing arithmetic

; A Flonum is one of:
; - FiniteFlonum
; - +inf.0
; - -inf.0
; - +nan.0
; interpretation IEEE double

; A FiniteFlonum is
; an IEEE double with a finite value
; interpretation (* m (expt 2 e)) for ExactIntegers m and e in a fixed 
; range. Approximates numbers. 0.0 and -0.0 are distinct Flonums.

; An ExactComplex is
;   (make-rectangular ExactRational ExactRational)
; constraint the imaginary part is not 0

; An InexactComplex is
;   (make-rectangular Flonum Flonum)
; interpretation the imaginary part may be 0.0
; constraint both parts must be the same in exactness

;; Constructors

; (add1 z) -> number?
; Adds 1 to a number


; (make-rectangular x y) -> number?
; Constructs the number with real part x and imaginary part y.
; When y is an exact 0, the result is x (Real).



