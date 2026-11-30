#lang racket/base
;; The Little Opticist. The press: what a chapter's words mean when
;; the chapter is printed.
;;
;; A chapter of the book is one file with two readings. Read as a
;; program (Run in DrRacket) its prose is blank and its program text
;; runs. Read as a page (raco scribble) every form below is called,
;; and what comes out is a Scribble document. Scribble sets it as
;; HTML; press.css and press.js, beside this file, are the type.
(require scribble/base scribble/core scribble/decode
         scribble/html-properties
         racket/runtime-path racket/string racket/list racket/path
         racket/file
         (for-syntax racket/base))
(provide (all-from-out scribble/base)
         chapter interlude matter lede heading Chapter
         frame reply
         scheme repl sketch look kit code
         law snack exercises ex figure grid
         cover colophon downloads download
         chapters paged here)

(define-runtime-path press.css "press.css")
(define-runtime-path press.js "press.js")

;; the type goes wherever any of these forms goes
(define type (list (css-addition press.css) (js-addition press.js)))
(define (div name) (style name (cons (alt-tag "div") type)))
(define (para-of name) (style name '()))
(define (span name . content) (element (style name '()) content))

;; ---------------------------------------------------------------
;; A chapter opens

;; chapter : Number PreContent ... -> TitleDecl
;; @chapter[28]{The Corrected Probe}
(define (chapter n . name)
  (opener (format "ch~a" n)
          (list (span "LOnum" (format "~a" n)) " ")
          name))

;; interlude : #:tag String PreContent ... -> TitleDecl
(define (interlude #:tag tag . name)
  (opener tag (list (span "LOkind" "Interlude") " ") name))

;; matter : #:tag String PreContent ... -> TitleDecl
;; a chapter with neither a number nor a kind: Preface, Coda
(define (matter #:tag tag . name)
  (opener tag '() name))

(define (opener tag before name)
  (apply title
         #:tag tag
         #:style (style #f (cons 'unnumbered type))
         (append before
                 (list (span "LOtitle" (decode-content name))))))

;; Chapter : Number -> Content
;; the words "Chapter 21", leading to Chapter 21
(define (Chapter n)
  (link-element #f (format "Chapter ~a" n)
                `(part ,(format "ch~a" n))))

;; lede : PreContent ... -> Block
;; the one line under a chapter's title
(define (lede . words)
  (paragraph (para-of "LOlede") (decode-content words)))

;; heading : PreContent ... -> PartStart
;; a heading inside a chapter; it stays out of the contents
(define headings 0)
(define (heading . words)
  (set! headings (add1 headings))
  (section #:tag (format "heading-~a" headings)
           #:style (style #f '(unnumbered toc-hidden))
           (span "LOhead" (decode-content words))))

;; ---------------------------------------------------------------
;; The frame: a rule, the question on the left, the reply on the right

(struct replied (blocks))

;; reply : PreFlow ... -> Replied
(define (reply . words)
  (replied (decode-flow words)))

;; frame : (or PreFlow Replied) ... -> Block
;; @frame{Is that all? @reply{That is all.}}
(define (frame . words)
  (define-values (asked answered)
    (splitf-at words (lambda (w) (not (replied? w)))))
  (nested-flow
   (div "LOframe")
   (list (nested-flow (div "LOquestion") (decode-flow asked))
         (nested-flow (div "LOanswer")
                      (if (null? answered)
                          '()
                          (replied-blocks (car answered)))))))

;; ---------------------------------------------------------------
;; Programs. Each takes its text verbatim: @scheme|{ ... }|

;; program : String [List-of String] -> Block
;; one line of the page for each line of the text
(define (program kind strings)
  (nested-flow
   (div (string-append "LOprogram LO" kind))
   (for/list ([line (in-list (regexp-split
                              #rx"\r?\n"
                              (apply string-append strings)))])
     (paragraph
      (style (if (and (equal? kind "repl")
                      (string-prefix? line "> "))
                 "LOln LOtyped"
                 "LOln")
             (list (alt-tag "div")))
      (list line)))))

(define (scheme . text) (program "scheme" text)) ; runs, and is tested
(define (repl . text) (program "repl" text))     ; is checked
(define (sketch . text) (program "sketch" text)) ; is only read
(define (look . text) (program "look" text))     ; is for you to try

;; kit : String -> Block
;; a whole file of the language, under its name. It is read from
;; beside this file, so the page prints what the machine runs.
(define-runtime-path beside-me ".")
(define (kit file)
  (nested-flow
   (div "LOkitfile")
   (list (paragraph (para-of "LOfilename")
                    (string-append "little-opticist/" file))
         (program "kit"
                  (list (string-trim (file->string (build-path beside-me file))
                                     #rx"\r?\n" #:left? #f))))))

;; code : String ... -> Content
;; program text inside a sentence
(define (code . text)
  (element (style "LOcode" type) (apply string-append text)))

;; ---------------------------------------------------------------
;; Laws, snacks, exercises

;; law : String PreFlow ... -> Block
;; @law["The Law of the Drift."]{Nothing happens, and it takes time.}
(define (law name . words)
  (nested-flow
   (div "LOlaw")
   (cons (paragraph (para-of "LOlawname") name)
         (decode-flow words))))

(define (snack . words)
  (paragraph (para-of "LOsnack") (decode-content words)))

(define (exercises . words)
  (nested-flow
   (div "LOexercises")
   (cons (paragraph (para-of "LOexhead") "Exercises")
         (decode-flow words))))

(define (ex . number) (span "LOex" number))

;; ---------------------------------------------------------------
;; Figures and tables

;; here : a path beside the file that says (here "...")
(define-syntax (here stx)
  (syntax-case stx ()
    [(_ file)
     #'(beside (variable-reference->module-source
                (#%variable-reference))
               file)]))

(define (beside source file)
  (simplify-path
   (build-path (or (and (path? source) (path-only source))
                   (current-directory))
               file)))

;; picture : Path String -> Content
;; the file is copied next to the page, and the page points at it
(define (picture path alt)
  (define-values (dir name must-be-dir?) (split-path path))
  (element (style #f (list (alt-tag "img")
                           (attributes `((src . ,(path->string name))
                                         (alt . ,alt)))
                           (install-resource path)))
           '()))

;; @figure["toy.svg"]{Rays leave a point ...}
(define-syntax (figure stx)
  (syntax-case stx ()
    [(_ file caption ...)
     #'(figure-of (beside (variable-reference->module-source
                           (#%variable-reference))
                          (string-append "figures/" file))
                  (list caption ...))]))

(define (figure-of path caption)
  (nested-flow
   (div "LOfigure")
   (list (paragraph plain
                    (picture path (content->string
                                   (decode-content caption))))
         (paragraph (para-of "LOcaption")
                    (decode-content caption)))))

;; grid : [#:headings? Boolean] PreContent ... -> Block
;; a table: one row to a line, a bar between cells, headings first
;; @grid{
;;  Chapter | Functions
;;  1 | @code{drift}, @code{kick}
;; }
(define (grid #:headings? [headings? #t] . words)
  (define rows
    (filter pair? (map cells-of (lines-of words))))
  (define width (apply max (map length rows)))
  (table
   (style (if headings? "LOgrid" "LOgrid LOplain") type)
   (for/list ([row (in-list rows)])
     (for/list ([cell (in-list
                       (append row
                               (build-list (- width (length row))
                                           (lambda (i) '()))))])
       (paragraph plain (decode-content (trimmed cell)))))))

;; lines-of : [List-of Content] -> [List-of [List-of Content]]
(define (lines-of words)
  (let loop ([ws words] [line '()] [out '()])
    (cond
      [(null? ws) (reverse (cons (reverse line) out))]
      [(equal? (car ws) "\n")
       (loop (cdr ws) '() (cons (reverse line) out))]
      [else (loop (cdr ws) (cons (car ws) line) out)])))

;; cells-of : [List-of Content] -> [List-of [List-of Content]]
;; a bar inside a string ends a cell; a blank line has no cells
(define (cells-of line)
  (cond
    [(andmap (lambda (w) (and (string? w)
                              (regexp-match? #px"^\\s*$" w)))
             line)
     '()]
    [else
     (let loop ([ws line] [cell '()] [out '()])
       (cond
         [(null? ws) (reverse (cons (reverse cell) out))]
         [(string? (car ws))
          (define parts (regexp-split #rx"[|]" (car ws)))
          (define-values (cell* out*)
            (for/fold ([cell (cons (car parts) cell)] [out out])
                      ([p (in-list (cdr parts))])
              (values (list p) (cons (reverse cell) out))))
          (loop (cdr ws) cell* out*)]
         [else (loop (cdr ws) (cons (car ws) cell) out)]))]))

;; trimmed : [List-of Content] -> [List-of Content]
(define (trimmed cell)
  (define (blank? w) (and (string? w) (regexp-match? #px"^\\s*$" w)))
  (define (edge f) (lambda (w) (if (string? w) (f w) w)))
  (define kept
    (reverse (dropf (reverse (dropf cell blank?)) blank?)))
  (cond
    [(null? kept) kept]
    [(null? (cdr kept))
     (list ((edge string-trim) (car kept)))]
    [else
     (append
      (list ((edge (lambda (s) (string-trim s #:right? #f)))
             (car kept)))
      (drop-right (cdr kept) 1)
      (list ((edge (lambda (s) (string-trim s #:left? #f)))
             (last kept))))]))

;; ---------------------------------------------------------------
;; The book: its title, its cover, its contents

;; cover : #:title String #:art Path #:alt String #:author String
;;         #:motto Content PreContent ... -> Block
;; the book's name, the line under it, the picture, who wrote it
(define (cover #:title name #:art art #:alt alt #:author who
               #:motto motto . line)
  (nested-flow
   (div "LOcover")
   (list (paragraph (para-of "LObook") name)
         (paragraph (para-of "LOsub") (decode-content line))
         (paragraph (para-of "LOart") (picture art alt))
         (paragraph (para-of "LOauthor") who)
         (paragraph (para-of "LOmotto") motto))))

(define (colophon . words)
  (paragraph (para-of "LOcolophon") (decode-content words)))

(define (downloads . words)
  (paragraph (para-of "LOdownloads") (decode-content words)))

;; download : String PreContent ... -> Content
;; a link to a file that the build puts next to the page
(define (download name . words)
  (element (style #f (list (make-target-url name)))
           (decode-content words)))

;; paged : -> Block
;; a mark. On a page that carries it, press.js shows one chapter
;; at a time and puts prev, contents and next around it. For a
;; book that must be one file.
(define (paged)
  (paragraph (para-of "LOpaged") '()))

;; chapters : the book's chapters, in order, after a list of them
;; (chapters #:then block "book/00-0-preface.scrbl" ...)
;; The block stands between the list and the first chapter.
;; Each file is a chapter in #lang little-opticist/book, which
;; keeps its page in a submodule called doc.
(define-syntax (chapters stx)
  (syntax-case stx ()
    [(_ #:then between file ...)
     (with-syntax ([(page ...) (generate-temporaries #'(file ...))]
                   [(doc ...) (map (lambda (f) (datum->syntax f 'doc))
                                   (syntax->list #'(file ...)))])
       #'(begin
           (require (only-in (submod file doc) [doc page])) ...
           (contents (list page ...))
           between
           page ...))]))

;; contents : [List-of Part] -> Block
(define (contents parts)
  (nested-flow
   (div "LOcontentspage")
   (list
    (paragraph (para-of "LOcontentshead") "Contents")
    (nested-flow
     (div "LOcontents")
     (for/list ([p (in-list parts)])
       (paragraph plain
                  (link-element #f
                                (part-title-content p)
                                (car (part-tags p)))))))))
