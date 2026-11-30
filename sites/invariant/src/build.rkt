#lang racket/base

;; build.rkt: make the site.
;;
;;   racket build.rkt          ../out/: index.html, the PDF and the zip
;;   racket build.rkt test     run every chapter: its tests, and every
;;                             interaction it prints against the prompt
;;   racket build.rkt site     one step alone: site, pdf or zip
;;
;; site   index.scrbl, printed by Scribble as one page: out/index.html
;; pdf    that page, printed by Chrome: out/the-little-opticist.pdf
;; zip    what a student downloads: the PDF, SETUP.md, the language as a
;;        Racket package, every chapter, and every chapter's program
;;        without its prose: out/the-little-opticist.zip
;;
;; out/ is deployed as it is. The programs this runs see this folder first
;; on PLTCOLLECTS, so little-opticist is the copy here, whatever is installed.

(require racket/file racket/path racket/string racket/system
         racket/runtime-path file/zip setup/dirs)

;; ---------------------------------------------------------------------------
;; where things are

(define-runtime-path HERE ".")
(define OUT (simplify-path (build-path HERE 'up "out")))
(define BOOK (build-path HERE "book"))
(define FIGURES (build-path BOOK "figures"))
(define LANG (build-path HERE "little-opticist"))
(define SETUP "SETUP.md")
(define PAGE "index.html")
(define PDF "the-little-opticist.pdf")
(define ZIP "the-little-opticist.zip")
(define TOP "the-little-opticist") ; the folder inside the zip

(define CHROME
  (or (getenv "CHROME")
      "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"))
(define RACO
  (build-path (find-console-bin-dir)
              (if (eq? (system-type) 'windows) "raco.exe" "raco")))

;; A date long past for the package's files. Racket's installer reads a
;; zip's times as UTC, so a file zipped at local noon east of Greenwich
;; would arrive "in the future", and raco setup would refuse to compile it.
(define LONG-AGO 1767225600) ; 1 January 2026, in seconds

;; ---------------------------------------------------------------------------
;; helpers

;; use-this-language! : -> Void
;; puts this folder first on PLTCOLLECTS for every program run from here
(define (use-this-language!)
  (define separator (if (eq? (system-type) 'windows) ";" ":"))
  (void (putenv "PLTCOLLECTS"
                (string-append (path->string (path->complete-path HERE)) separator))))

;; run : String Path-String String ... -> String
;; runs the program in this folder; its output, or the build stops
(define (run what program . args)
  (define out (open-output-string))
  (define ok?
    (parameterize ([current-directory HERE]
                   [current-output-port out]
                   [current-error-port out])
      (apply system* program args)))
  (unless ok?
    (display (get-output-string out))
    (error 'build "~a failed" what))
  (get-output-string out))

;; out-path : String -> Path
;; the file of that name in out/
(define (out-path name)
  (build-path OUT name))

;; report-size : String -> Void
;; prints the size of the file of that name in out/
(define (report-size name)
  (printf "out/~a: ~a kB\n" name (quotient (file-size (out-path name)) 1024)))

;; empty-directory! : Path -> Void
;; makes dir exist and have nothing in it, keeping dir itself
(define (empty-directory! dir)
  (make-directory* dir)
  (for ([f (in-list (directory-list dir #:build? #t))])
    (delete-directory/files f)))

;; files-matching : Path Regexp -> [List-of Path]
;; the files directly in dir whose names match, sorted by name
(define (files-matching dir pattern)
  (sort (for/list ([f (in-list (directory-list dir #:build? #t))]
                   #:when (regexp-match? pattern (path->string f)))
          f)
        string<? #:key path->string))

;; copy-into : Path Path -> Void
;; copies file into dir, under its own name
(define (copy-into file dir)
  (copy-file file (build-path dir (file-name-from-path file))))

;; chapters : -> [List-of Path]
;; the chapters' files, in the book's order
(define (chapters)
  (files-matching BOOK #rx"[.]scrbl$"))

;; compile-book : -> Void
;; compiles the page and every chapter it includes
(define (compile-book)
  (void (run "compiling the chapters" RACO "make" "index.scrbl")))

;; ---------------------------------------------------------------------------
;; test

;; sum-matches : Regexp String -> Number
;; the sum of the numbers the pattern finds
(define (sum-matches pattern text)
  (for/sum ([n (in-list (regexp-match* pattern text #:match-select cadr))])
    (string->number n)))

;; run-chapter-tests : -> String
;; runs every chapter as a test; what they said
(define (run-chapter-tests)
  (apply run "the chapters' tests" RACO "test" (map path->string (chapters))))

;; check-passed : String -> Void
;; stops the build if the tests' output reports a failure
(define (check-passed said)
  (when (regexp-match? #rx"FAILED|DIFFER" said)
    (display said)
    (error 'build "the book does not pass")))

;; report-tests : String -> Void
;; prints how many tests and interactions passed
(define (report-tests said)
  (printf "~a tests passed and ~a interactions agree with the page, in ~a chapters\n"
          (sum-matches #rx"All ([0-9]+) tests passed" said)
          (sum-matches #rx"All ([0-9]+) interactions agree" said)
          (length (chapters))))

(define (test)
  (compile-book)
  (define said (run-chapter-tests))
  (check-passed said)
  (report-tests said))

;; ---------------------------------------------------------------------------
;; site

;; render-page : -> Void
;; prints index.scrbl as one HTML page into out/
(define (render-page)
  (void (run "printing the page" RACO "scribble" "--html" "--quiet"
             "--dest" (path->string OUT) "--dest-name" "index" "index.scrbl")))

(define (site)
  (compile-book)
  (empty-directory! OUT) ; keep the folder: it is what gets deployed
  (render-page)
  (report-size PAGE))

;; ---------------------------------------------------------------------------
;; pdf

;; print-pdf : -> Void
;; prints the page to out/ with Chrome. index.html?print is the same page
;; with the whole book showing; the @page rules of press.css cut it into
;; pages and leave the site's own title and sections behind.
(define (print-pdf)
  (void (run "printing the PDF" CHROME
             "--headless" "--disable-gpu" "--no-pdf-header-footer"
             "--virtual-time-budget=60000"
             (format "--print-to-pdf=~a" (path->complete-path (out-path PDF)))
             (format "file://~a?print" (path->complete-path (out-path PAGE))))))

(define (pdf)
  (unless (file-exists? (out-path PAGE)) (site))
  (print-pdf)
  (report-size PDF))

;; ---------------------------------------------------------------------------
;; zip

;; chapter-blocks : String -> [List-of String]
;; the program blocks, @scheme|{ ... }|, of a chapter's text
(define (chapter-blocks text)
  (regexp-match* #px"(?s:(?m:^)@scheme\\|\\{\n(.*?)\n\\}\\|(?m:$))" text
                 #:match-select cadr))

;; chapter-title : String -> String
;; the title of a chapter's text
(define (chapter-title text)
  (cadr (regexp-match #px"(?m:^@(?:chapter|interlude|matter)\\[[^]]*\\]\\{(.*)\\}$)"
                      text)))

;; program-of : Path (or String #f) -> (or String #f)
;; the chapter's program without its prose, following the program named
;; previous; #f if the chapter has no program text
(define (program-of chapter previous)
  (define text (file->string chapter))
  (define blocks (chapter-blocks text))
  (and (pair? blocks)
       (string-append
        "#lang little-opticist\n"
        ";; The Little Opticist. " (chapter-title text) "\n"
        ";; The program of book/" (path->string (file-name-from-path chapter))
        ", without its prose.\n"
        ";; Open it in DrRacket and press Run.\n"
        (if previous (format "\n(follows ~s)\n" previous) "")
        "\n"
        (string-join blocks "\n\n")
        "\n")))

;; program-name : Path -> String
;; the name of a chapter's program: 01-toys.scrbl is 01-toys.rkt
(define (program-name chapter)
  (path->string (path-replace-extension (file-name-from-path chapter) #".rkt")))

;; language-files : -> [List-of Path]
;; the language's source files, relative to its folder, without compiled/
(define (language-files)
  (parameterize ([current-directory LANG])
    (sort (for/list ([f (in-directory)]
                     #:when (regexp-match? #rx"[.](rkt|css|js)$" (path->string f))
                     #:unless (regexp-match? #rx"compiled" (path->string f)))
            f)
          string<? #:key path->string)))

;; add-language : Path -> Void
;; zips the language into top as a package DrRacket installs from its File
;; menu: info.rkt at the root of the zip
(define (add-language top)
  (define files (language-files))
  (parameterize ([current-directory LANG])
    (apply zip (build-path top "little-opticist.zip")
           #:timestamp LONG-AGO #:utc-timestamps? #t
           files)))

;; add-figures : Path -> Void
;; copies the chapters' figures into top/book/figures
(define (add-figures top)
  (define dir (build-path top "book" "figures"))
  (make-directory* dir)
  (for ([f (in-list (files-matching FIGURES #rx"[.]svg$"))])
    (copy-into f dir)))

;; add-chapters : Path -> Void
;; copies every chapter into top/book
(define (add-chapters top)
  (define dir (build-path top "book"))
  (make-directory* dir)
  (for ([chapter (in-list (chapters))])
    (copy-into chapter dir)))

;; add-programs : Path -> Void
;; writes every chapter's program into top/code, each following the one
;; before it
(define (add-programs top)
  (define dir (build-path top "code"))
  (make-directory* dir)
  (for/fold ([previous #f]) ([chapter (in-list (chapters))])
    (define program (program-of chapter previous))
    (cond
      [program (define name (program-name chapter))
               (display-to-file program (build-path dir name))
               name]
      [else previous]))
  (void))

;; stage-download : Path -> Void
;; puts everything a student downloads into top
(define (stage-download top)
  (make-directory* top)
  (add-language top)
  (copy-into (build-path HERE SETUP) top)
  (copy-into (out-path PDF) top)
  (add-figures top)
  (add-chapters top)
  (add-programs top))

;; zip-folder : Path String Path -> Void
;; zips the folder named name, inside parent, into the file out
(define (zip-folder parent name out)
  (when (file-exists? out) (delete-file out))
  (parameterize ([current-directory parent])
    (zip out name)))

(define (zip-it)
  (unless (file-exists? (out-path PDF)) (pdf))
  (define stage (make-temporary-file "opticist~a" 'directory))
  (stage-download (build-path stage TOP))
  (zip-folder stage TOP (path->complete-path (out-path ZIP)))
  (delete-directory/files stage)
  (report-size ZIP))

;; ---------------------------------------------------------------------------

;; do-step : String -> Void
;; does the step of that name
(define (do-step step)
  (case step
    [("test") (test)]
    [("site") (site)]
    [("pdf") (pdf)]
    [("zip") (zip-it)]
    [else (error 'build "no such step: ~a (test, site, pdf, zip)" step)]))

(module+ main
  (define asked (vector->list (current-command-line-arguments)))
  (use-this-language!)
  (for-each do-step (if (null? asked) '("site" "pdf" "zip") asked)))
