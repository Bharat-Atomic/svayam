#lang little-opticist

(require 2htdp/image)
(require 2htdp/universe)


(define SCENE-X 1000)
(define SCENE-Y 1000)


(define-struct ws [scene particle ray])
; WorldState is a structure:
;   (make-ws Scene Ray)


; A Ray is a tuple: (up Number Number)
; interpretation (up x s) is an electron crossing
; a plane: it is x above the axis, and it climbs
; s for each unit it flies along the axis.

; make-ray : Number Number -> Ray
(define (make-ray x s) (up x s))

; ray-x : Ray -> Number
(define (ray-x r) (ref r 0))

; ray-s : Ray -> Number
(define (ray-s r) (ref r 1))


(check-expect (ray-x (make-ray 3 1/2)) 3)
(check-expect (ray-s (make-ray 3 1/2)) 1/2)

; (define-struct posn (x y))

(define scene (empty-scene SCENE-X SCENE-Y))

(define particle (circle 5 "outline" "black"))

(define line0 (line 50 0 "black"))
(define line1 (line 0 50 "black"))
(define axis (line 1000 0 "red"))


(define particle-x 35)
(define particle-y 67)

(define (particle-on-scene scene)
  (place-image particle particle-x particle-y scene))

(define (axis-on-scene scene)
  (place-image axis 500 50 scene))

(define (line-on-screen scene)
  (place-image line0 53 22 scene))

(define (line-on-screen2 scene)
  (place-image line1 62 23 scene))
  
(line-on-screen2 (line-on-screen (particle-on-scene (axis-on-scene scene))))

(define (tock ws)
  ws)

(define (render ws)
  (empty-scene 10 10))

(define (stop ws)
  ws)


(define (main ws)
  (big-bang ws
    [on-tick tock]
    [to-draw render]
    [stop-when stop]))
  