#lang racket/base

;; Shared values for the site pages, computed when a page is built.

(require racket/port racket/string racket/system racket/runtime-path
         net/base64 file/sha1 scribble/base)

(provide repo-url build-commit build-footer ssh-fingerprint)

(define repo-url "https://github.com/Bharat-Atomic/svayam")

(define-runtime-path here ".")

(define (git . args)
  (string-trim
   (with-output-to-string
     (λ () (apply system* (find-executable-path "git") "-C" here args)))))

;; The commit this page was built from, marked -dirty if the tree had
;; uncommitted changes at build time.
(define build-commit
  (string-append (git "rev-parse" "-q" "--verify" "HEAD")
                 (if (string=? (git "status" "--porcelain") "") "" "-dirty")))

;; The SHA256 fingerprint of an OpenSSH public key line, as ssh-keygen -l
;; and GitHub print it.
(define (ssh-fingerprint key)
  (define blob (base64-decode (string->bytes/utf-8 (cadr (string-split key)))))
  (string-append "SHA256:"
                 (string-trim (bytes->string/utf-8 (base64-encode (sha256-bytes blob) #""))
                              "=" #:left? #f #:repeat? #t)))

(define (build-footer)
  (para "Built from "
        (hyperlink (string-append repo-url "/commit/" build-commit)
                   (tt build-commit))
        " of "
        (hyperlink repo-url "svayam")
        "."))
