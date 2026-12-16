;; The first three lines of this file were inserted by DrRacket. They record metadata
;; about the language level of this file in a form that our tools can easily process.
#reader(lib "htdp-beginner-reader.ss" "lang")((modname gun-data-definitions) (read-case-sensitive #t) (teachpacks ((lib "image.rkt" "teachpack" "2htdp") (lib "universe.rkt" "teachpack" "2htdp"))) (htdp-settings #(#t constructor repeating-decimal #f #t none #f ((lib "image.rkt" "teachpack" "2htdp") (lib "universe.rkt" "teachpack" "2htdp")) #f)))
; ------------------- COORDINATES -------------------


(define-struct cartesian-posn
  (x y z))

(define my-cartesial-posn (make-cartesian-posn 1 2 3))

(define-struct spherical-posn
  (rho theta phi))

(define my-spherical-posn
  (make-spherical-posn 4 pi (/ pi 3)))

(define-struct cylindrical-posn
  (r phi z))

(define example-posn
  (make-cylindrical-posn 5 pi 30))

; ------------------- ORIENTATION -------------------

(define-struct misalignment
  (pivot tilt shift))

(define misagnment1
  (make-misalignment my-cartesial-posn my-spherical-posn my-cartesial-posn))

(define-struct orientation
  (cylindrical-posn misalignment))

(define orientation1
  (make-orientation example-posn misagnment1)) 

; --------------------- SUPPLIES ---------------------

; volts; 

(define-struct voltage-supply
  (setpoint-v current-limit drift ripple ripple-frequency))

(define volts-supply (make-voltage-supply 12 1 0 2 3))

(define-struct current-supply
  (setpoint-i compliance-v drift ripple ripple-frequency))

(define curr-supply (make-current-supply 12 1 0 2 3))


(define-struct load-current
  (leakage-current emission-current))

; --------------------------------------------------

  
(define-struct emission-surface
  (work-function richardson emissivity))

(define ex-emission-surface
  (make-emission-surface 10 23 13))
  
 
(define-struct tungsten-wire
  (emission-surface));;!!

(define tungstenw (make-tungsten-wire ex-emission-surface))

(define-struct hairpin
  (wire bend leg spread)) ; !!!

(define filament-shape1 (make-hairpin 3 1 19 (/ pi 10)))


(define-struct filament-heating
  (temperature filament-supply resistance))

(define heated-filament
  (make-filament-heating 3000 curr-supply 1))


(define-struct thermionic
  (material filament heating))

(define thermionic-ex
  (make-thermionic tungstenw filament-shape1 heated-filament))


(define-struct emitter-assembly
  (make-emitter-assembly orientation emitter-mount))

(define-struct emitter-mount
  (mount-orientation material diameter height emitter))


(define emitter-orientation
  (make-orientation example-posn misagnment1 ))


(define-struct emitter
  (emitter-orientation kind accelerator-supply))

(define our-emitter
  (make-emitter emitter-orientation thermionic-ex volts-supply))
