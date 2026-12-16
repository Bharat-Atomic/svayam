;; The first three lines of this file were inserted by DrRacket. They record metadata
;; about the language level of this file in a form that our tools can easily process.
#reader(lib "htdp-beginner-reader.ss" "lang")((modname tracer) (read-case-sensitive #t) (teachpacks ((lib "image.rkt" "teachpack" "2htdp") (lib "universe.rkt" "teachpack" "2htdp"))) (htdp-settings #(#t constructor repeating-decimal #f #t none #f ((lib "image.rkt" "teachpack" "2htdp") (lib "universe.rkt" "teachpack" "2htdp")) #f)))


(define HEIGHT 500)
(define WIDTH 1000)

; WorldState (WS) is a NE-List-of-posn
; ASSUMPTION: each posn connects to the subsequent one and the last posn
; connects to the first. 


; List-of-posn is one of:
; - empty-list
; - (cons Posn List-of-posn)

; Posn is a structure:
;   (make-posn x y)
; interpretation: (r, z) of the objective lens

(define ws1
  (list
   (make-posn 20 139)
   (make-posn 62 139)
   (make-posn 62 58)
   (make-posn 25 14)
   (make-posn 22 12)
   (make-posn 3.5 12)
   (make-posn 3.5 17)
   (make-posn 21.5 17)
   (make-posn 52 57)
   (make-posn 52 130)
   (make-posn 30 130)
   (make-posn 30 51)
   (make-posn 18 22)
   (make-posn 15 22)
   (make-posn 15 30)
   (make-posn 20 51)))



; NE-List-of-posn is one of:
; - (cons Posn '())
; - (cons Posn NE-List-of-posn)

(define MT (empty-scene WIDTH HEIGHT))


; WS -> Image
; render the world state 
(define (render ws)
  (add-line (render-all-but-last ws)
            (posn-x (first ws))
            (posn-y (first ws))
            (posn-x (last ws))
            (posn-y (last ws))
            "red"))


; NEList-of-posn -> Posn
(define (last nelst)
  (cond [(empty? (rest nelst)) (first nelst)]
        [else (last (rest nelst))]))

; WS -> Image
; render the nelop
(define (render-all-but-last ws)
  (cond [(empty? ws) MT]
        [(empty? (rest ws)) (place-point (first ws) MT)]
        [else (place-points  (first ws) (first (rest ws)) (render-all-but-last (rest ws)))]))


(define (place-point pt im)
  (place-image (circle 1 "solid" "black") (posn-x pt) (posn-y pt) im))


; Posn Image -> Image
; places a circle at the posn position onto im
(define (place-points fst snd im)
  (add-line
   (place-point fst (place-point snd im))
   (posn-x fst)
   (posn-y fst)
   (posn-x snd)
   (posn-y snd)
   "red"))





; WS -> WS
; initial function
(define (main init)
  (big-bang init
    (to-draw render)))
