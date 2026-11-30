#lang racket/base
;; #lang little-opticist/book
;; A chapter of this book is one file with two readings.
;; Read as a program, every line that is not program text is
;; blanked out and the rest is handed to #lang little-opticist;
;; the interactions the chapter prints are collected, so that
;; Run can check the page against the prompt.
;; Read as a page, the whole file is a Scribble document. It
;; is kept in a module of its own, called doc, inside the
;; program, where raco scribble looks for it.
(require racket/list racket/string racket/port racket/file
         (only-in scribble/reader read-syntax-inside))
(provide (rename-out [chapter-read read]
                     [chapter-read-syntax read-syntax])
         get-info)

;; A Kind is one of 'prose, 'code, 'repl.

;; classify : [List-of String] -> [List-of (list Kind String)]
;; each line of a chapter, with the kind of block it is in;
;; the lines that open and close a block are prose
(define (classify lines)
  (let loop ([ls lines] [in 'prose] [out '()])
    (cond
      [(null? ls) (reverse out)]
      [else
       (define l (car ls))
       (cond
         [(and (eq? in 'prose) (equal? l "@scheme|{"))
          (loop (cdr ls) 'code (cons (list 'prose l) out))]
         [(and (eq? in 'prose) (equal? l "@repl|{"))
          (loop (cdr ls) 'repl (cons (list 'prose l) out))]
         [(and (not (eq? in 'prose)) (equal? l "}|"))
          (loop (cdr ls) 'prose (cons (list 'prose l) out))]
         [else
          (loop (cdr ls) in (cons (list in l) out))])])))

;; program-text : [List-of (list Kind String)] -> String
;; the chapter with every line that is not code turned to
;; spaces, so that each parenthesis stays where it was
(define (program-text classified)
  (string-join
   (map (lambda (kl)
          (if (eq? (car kl) 'code)
              (cadr kl)
              (make-string (string-length (cadr kl)) #\space)))
        classified)
   "\n"))

;; interactions-of :
;;   [List-of (list Kind String)] Number -> [List-of Interaction]
;; In a repl block, a line that begins "> " is typed; lines
;; after it that begin with two spaces continue it; the
;; rest, up to the next "> ", is the answer on the page.
(define (interactions-of classified first-line)
  (let loop ([ls classified] [n first-line] [cur #f] [out '()])
    (define (closed)
      (if cur
          (cons (list (car cur) (cadr cur)
                      (string-join (reverse (caddr cur)) "\n"))
                out)
          out))
    (cond
      [(null? ls) (reverse (closed))]
      [else
       (define kind (car (car ls)))
       (define l (cadr (car ls)))
       (cond
         [(not (eq? kind 'repl))
          (loop (cdr ls) (add1 n) #f (closed))]
         [(string-prefix? l "> ")
          (loop (cdr ls) (add1 n)
                (list n (substring l 2) '()) (closed))]
         [(and cur (null? (caddr cur)) (string-prefix? l "  "))
          (loop (cdr ls) (add1 n)
                (list (car cur)
                      (string-append (cadr cur) "\n" l)
                      '())
                out)]
         [cur
          (loop (cdr ls) (add1 n)
                (list (car cur) (cadr cur) (cons l (caddr cur)))
                out)]
         [else (loop (cdr ls) (add1 n) cur out)])])))

;; previous-chapter : Any -> (or String #f)
;; the nearest earlier chapter in the same folder that has
;; program text in it: the one this chapter follows
(define (previous-chapter src)
  (cond
    [(path? src)
     (define-values (dir name must-be-dir?) (split-path src))
     (define folder (if (path? dir) dir (current-directory)))
     (define me (path->string name))
     (define earlier
       (filter
        (lambda (f)
          (and (regexp-match? #rx"^[0-9][0-9].*[.]scrbl$" f)
               (string<? f me)
               (regexp-match? #rx"\n@scheme[|]{\r?\n"
                              (file->string (build-path folder f)))))
        (sort (map path->string (directory-list folder))
              string<?)))
     (if (null? earlier) #f (last earlier))]
    [else #f]))

;; read-all : Any String (-> Port Any) Any Any Any -> Any
;; what read-one makes of text, as if text stood in the file
;; src at the given place
(define (read-all src text read-one line col pos)
  (define in (open-input-string text))
  (port-count-lines! in)
  (when line (set-port-next-location! in line col pos))
  (read-one in))

(define (chapter-read-syntax src in)
  (define-values (line col pos) (port-next-location in))
  (define text (port->string in))
  (define classified (classify (regexp-split #rx"\r?\n" text)))
  (define program
    (read-all src (program-text classified)
              (lambda (code)
                (let loop ()
                  (define form (read-syntax src code))
                  (if (eof-object? form) '() (cons form (loop)))))
              line col pos))
  (define page
    (read-all src text
              (lambda (words)
                (syntax->list (read-syntax-inside src words)))
              line col pos))
  (define previous (previous-chapter src))
  (datum->syntax
   #f
   `(module chapter little-opticist/main
      ,@(if previous `((follows ,previous)) '())
      ,@program
      (interactions
       ,@(interactions-of classified (or line 1)))
      (module doc scribble/doclang2
        (require little-opticist/press)
        ,@page))))

(define (chapter-read in)
  (syntax->datum (chapter-read-syntax #f in)))

;; get-info : what DrRacket asks a language about itself.
;; Colour a chapter as Scribble does, and offer its buttons.
(define (get-info in mod line col pos)
  (lambda (key default)
    (case key
      [(color-lexer)
       (dynamic-require 'syntax-color/scribble-lexer
                        'scribble-inside-lexer)]
      [(drracket:toolbar-buttons)
       (dynamic-require 'scribble/tools/drracket-buttons
                        'drracket-buttons)]
      [else default])))
