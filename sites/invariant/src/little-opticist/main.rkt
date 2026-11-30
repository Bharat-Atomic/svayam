#lang racket/base
;; #lang little-opticist
;; It is sicm, and the kit, and five kindnesses to a student
;; who learned to program from How to Design Programs.
(require (for-syntax racket/base)
         (except-in sicm #%module-begin #%top-interaction)
         (only-in racket/list
                  first rest second third empty empty?)
         (only-in racket/local local)
         "kit.rkt")
(provide (except-out (all-from-out sicm) define-struct)
         (all-from-out "kit.rkt")
         first rest second third empty empty? local sqr
         (rename-out [module-begin #%module-begin]
                     [define-clear-struct define-struct]))

;; 1. The tests of a file run when the file is run.
;; 2. What the definitions window prints is tidied too.
;; And every file hands on what it defines, so that
;; another file may follow it.
(define-syntax (module-begin stx)
  (syntax-case stx ()
    [(_ form ...)
     (with-syntax ([mine (datum->syntax stx '(all-defined-out))])
       #'(#%module-begin
          (install-tidy-printer!)
          (provide mine)
          form ...
          (run-tests)))]))

;; 3. A structure can always be looked into, to compare it
;;    and to print it, as in the student languages.
(define-syntax (define-clear-struct stx)
  (syntax-case stx ()
    [(_ name (field ...))
     #'(define-struct name (field ...) #:transparent)]))

;; 4. The old words still work: first, rest, empty?, local.
;; 5. And sqr.
(define (sqr x) (square x))
