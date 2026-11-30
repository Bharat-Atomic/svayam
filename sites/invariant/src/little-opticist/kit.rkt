#lang racket/base
(require (for-syntax racket/base)
         racket/pretty racket/string
         (only-in racket/class object?)
         (only-in racket/math pi)
         (only-in sicm
                  simplify expression up
                  literal-number? matrix? down?
                  matrix->array))
(provide check-expect check-within run-tests interactions
         install-tidy-printer!
         follows pi compile-law formula-size
         (rename-out [top-interaction #%top-interaction]))

;;; ------------------------------------------------------------
;;; Testing: check-expect, check-within, run-tests
;;; ------------------------------------------------------------

;; A Check is
;;   (list expression line actual-thunk expected-thunk judge)
;; Checks are only remembered where they are written; they are
;; run by (run-tests). That is why an example may come before
;; the definition it is an example of.

(define *checks* '())

(define (remember-check! c)
  (set! *checks* (cons c *checks*)))

;; a formula, a tuple or a matrix: something that sicm
;; knows how to simplify
(define (formula? x)
  (or (literal-number? x) (matrix? x) (down? x) (vector? x)))

(define (quantity? x)
  (or (number? x) (symbol? x) (formula? x)))

;; structure? : Any -> Boolean
;; is x made by a transparent define-struct? (A picture
;; from the plot library is not: leave those alone.)
(define (structure? x)
  (and (struct? x) (not (object? x))))

;; fields : Structure -> [List-of Any]
;; the name of a structure, then what is in its fields
(define (fields s)
  (vector->list (struct->vector s)))

;; same? : Any Any -> Boolean
;; are a and b the same, once every formula is simplified?
(define (same? a b)
  (cond [(equal? a b) #t]
        [(and (quantity? a) (quantity? b))
         (equal? (simplify a) (simplify b))]
        [(and (pair? a) (pair? b))
         (and (same? (car a) (car b))
              (same? (cdr a) (cdr b)))]
        [(and (structure? a) (structure? b))
         (same? (fields a) (fields b))]
        [else #f]))

;; close? : Any Any Number -> Boolean
;; are a and b the same to within tol, number by number?
(define (close? a b tol)
  (cond [(and (number? a) (number? b))
         (<= (magnitude (- a b)) tol)]
        [(and (matrix? a) (matrix? b))
         (close? (matrix->array a) (matrix->array b) tol)]
        [(and (vector? a) (vector? b))
         (close? (vector->list a) (vector->list b) tol)]
        [(and (pair? a) (pair? b))
         (and (close? (car a) (car b) tol)
              (close? (cdr a) (cdr b) tol))]
        [(and (structure? a) (structure? b))
         (close? (fields a) (fields b) tol)]
        [else (equal? a b)]))

;; The checks of a file go into a part of it called "test".
;; DrRacket runs that part when you press Run in that file,
;; and not when a later chapter requires the file. So Run
;; tests the chapter you are looking at, and no other.

(define-syntax (check-expect stx)
  (syntax-case stx ()
    [(_ actual expected)
     (with-syntax ([line (syntax-line stx)])
       #'(module+ test
           (remember-check!
            (list 'actual 'line
                  (lambda () actual)
                  (lambda () expected)
                  same?))))]))

(define-syntax (check-within stx)
  (syntax-case stx ()
    [(_ actual expected tol)
     (with-syntax ([line (syntax-line stx)])
       #'(module+ test
           (remember-check!
            (list 'actual 'line
                  (lambda () actual)
                  (lambda () expected)
                  (lambda (a b) (close? a b tol))))))]))

(define-syntax (run-tests stx)
  (syntax-case stx ()
    [(_) #'(module+ test (run-remembered-checks!))]))

;; run-check : Check -> Number
;; runs one check; says what went wrong, if anything did;
;; produces 0 if it passed and 1 if it did not
(define (run-check c)
  (define-values (what line actual expected judge)
    (apply values c))
  (define outcome
    (with-handlers
        ([exn:fail? (lambda (e) (list 'stopped (exn-message e)))])
      (let ([a (actual)] [e (expected)])
        (if (judge a e) 'passed (list 'differ a e)))))
  (cond
    [(eq? outcome 'passed) 0]
    [else
     (printf "FAILED, line ~a: ~s\n" line what)
     (if (eq? (car outcome) 'stopped)
         (printf "  it stopped with: ~a\n" (cadr outcome))
         (printf "  actual:   ~s\n  expected: ~s\n"
                 (tidy (cadr outcome)) (tidy (caddr outcome))))
     1]))

(define (run-remembered-checks!)
  (define cs (reverse *checks*))
  (set! *checks* '())
  (define bad (apply + (map run-check cs)))
  (cond [(null? cs) (void)]
        [(= bad 0)
         (printf "All ~a tests passed!\n" (length cs))]
        [else
         (printf "~a of ~a tests FAILED.\n" bad (length cs))])
  (run-remembered-interactions!))

;;; ------------------------------------------------------------
;;; Interactions: what the page says the prompt answers
;;; ------------------------------------------------------------

;; An Interaction is (list line typed expected): on that line
;; of a chapter, the page shows `typed` at the prompt and
;; `expected` as the answer. Three dots in an expected answer
;; stand for anything.

(define *interactions* '())

(define (remember-interactions! ns is)
  (set! *interactions*
        (append *interactions*
                (map (lambda (i) (cons ns i)) is))))

;; (interactions i ...) is written for you by the reader of
;; #lang little-opticist/book, once in each chapter.
(define-syntax (interactions stx)
  (syntax-case stx ()
    [(_ i ...)
     #'(begin
         (define here (#%variable-reference))
         (module+ test
           (remember-interactions!
            (variable-reference->namespace here)
            '(i ...))))]))

;; answer : Namespace String -> String
;; what the prompt of that module prints when you type that;
;; if it complains, the complaint
(define (answer ns typed)
  (define out (open-output-string))
  (with-handlers
      ([exn:fail?
        (lambda (e) (exn-message e))])
    (parameterize ([current-namespace ns])
      (call-with-values
       (lambda ()
         (eval (list* '#%top-interaction
                      (read (open-input-string typed)))))
       (lambda vs
         (for-each (lambda (v)
                     (unless (void? v) (print v out) (newline out)))
                   vs))))
    (get-output-string out)))

(define (squash s)
  (string-trim (regexp-replace* #px"\\s+" s " ")))

;; agrees? : String String -> Boolean
(define (agrees? expected actual)
  (regexp-match?
   (regexp
    (string-append
     "^"
     (string-join
      (map regexp-quote
           (regexp-split #rx"[.][.][.]" (squash expected)))
      ".*")
     "$"))
   (squash actual)))

;; run-interaction : (cons Namespace Interaction) -> Number
(define (run-interaction i)
  (define-values (ns line typed expected) (apply values i))
  (define actual (answer ns typed))
  (cond
    [(agrees? expected actual) 0]
    [else
     (printf "DIFFERS, line ~a: > ~a\n" line typed)
     (printf "  the page says: ~a\n  the prompt says: ~a\n"
             (squash expected) (squash actual))
     1]))

(define (run-remembered-interactions!)
  (define is *interactions*)
  (set! *interactions* '())
  (define bad (apply + (map run-interaction is)))
  (cond [(null? is) (void)]
        [(= bad 0)
         (printf "All ~a interactions agree with the page.\n"
                 (length is))]
        [else
         (printf "~a of ~a interactions DIFFER from the page.\n"
                 bad (length is))]))

;;; ------------------------------------------------------------
;;; Answers at the prompt
;;; ------------------------------------------------------------

;; ->written : Any -> S-expression
;; a value, as you would write it in a program
(define (->written v)
  (cond [(formula? v) (simplify v)]
        [(null? v) ''()]
        [(list? v) (cons 'list (map ->written v))]
        [(pair? v)
         (list 'cons (->written (car v)) (->written (cdr v)))]
        [(structure? v)
         (let ([fs (fields v)])
           (cons (string->symbol
                  (string-append
                   "make-"
                   (substring (symbol->string (car fs)) 7)))
                 (map ->written (cdr fs))))]
        [else v]))

;; A Shown is (shown S-expression): something that prints
;; as that expression and nothing more.
(struct shown (written)
  #:property prop:custom-write
  (lambda (v port mode)
    (parameterize ([pretty-print-columns 56])
      (pretty-write (shown-written v) port #:newline? #f))))

;; tidy : Any -> Any
;; numbers, booleans and strings as they are;
;; everything else, as you would write it
(define (tidy v)
  (if (or (symbol? v) (pair? v) (null? v)
          (formula? v) (structure? v))
      (shown (->written v))
      v))

(define (tidy-values thunk)
  (call-with-values
   thunk
   (lambda vs (apply values (map tidy vs)))))

;; install-tidy-printer! : -> Void
;; from now on, whatever is printed is tidied first. The
;; language calls this once, so that an expression in the
;; definitions window prints as it would at the prompt.
(define tidy-printer-installed? #f)
(define (install-tidy-printer!)
  (unless tidy-printer-installed?
    (set! tidy-printer-installed? #t)
    (let ([print-it (current-print)])
      (current-print (lambda (v) (print-it (tidy v)))))))

;; Everything typed in the interactions window passes
;; through here. A definition is left alone; the answer to
;; an expression is tidied.
(define-syntax (top-interaction stx)
  (syntax-case stx ()
    [(_ . form)
     (let ([e (local-expand
               #'form 'top-level
               (list #'define-values #'define-syntaxes
                     #'begin #'#%require))])
       (syntax-case e (define-values define-syntaxes
                        begin #%require)
         [(define-values . _) e]
         [(define-syntaxes . _) e]
         [(begin . _) e]
         [(#%require . _) e]
         [_ #`(tidy-values (lambda () #,e))]))]))

;;; ------------------------------------------------------------
;;; One chapter after another
;;; ------------------------------------------------------------

;; (follows "file.rkt") brings in everything that file
;; defines, and everything it brought in, and passes all of
;; it on to whichever file follows this one. (The language
;; passes on this file's own definitions.)
(define-syntax (follows stx)
  (syntax-case stx ()
    [(_ file)
     #'(begin (require file)
              (provide (all-from-out file)))]))

;;; ------------------------------------------------------------
;;; Speed: turning a derived law into a fast one (Chapter 18)
;;; ------------------------------------------------------------

;; compile-law : Law -> Law
;; A law that sicm derived from a Hamiltonian works out its
;; slopes afresh every time it is asked. This asks it once,
;; for the unchosen state (up z x p); the answer is a formula,
;; which is a list; and eval turns that list into a procedure
;; that only does arithmetic.
(define-namespace-anchor here)
(define plain-arithmetic (namespace-anchor->namespace here))

(define (compile-law law)
  (let ([formula (expression (law (up 'z 'x 'p)))])
    (eval `(lambda (y)
             (let ([z (vector-ref y 0)]
                   [x (vector-ref y 1)]
                   [p (vector-ref y 2)])
               (vector ,@(cdr formula))))
          plain-arithmetic)))

;; formula-size : Law -> Number
;; how many symbols and numbers there are in that formula
(define (formula-size law)
  (define (count e)
    (if (pair? e) (+ (count (car e)) (count (cdr e))) 1))
  (count (expression (law (up 'z 'x 'p)))))
