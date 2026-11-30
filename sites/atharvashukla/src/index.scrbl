#lang scribble/manual

@(require scribble/core
          scribble/html-properties
          "../../common.rkt")

@(define site-url        "https://atharvashukla.com")
@(define bharatatomic-url "https://bharatatomic.com")
@(define invariant-url   "https://invariant.co.in")
@(define htdp-url        "https://github.com/atharvashukla/htdp")
@(define svayam-url      "https://github.com/Bharat-Atomic/svayam")
@(define buildindia-url  "https://buildindia.club")
@(define racket-url      "https://racket-lang.org")

@(define github-url      "https://github.com/atharvashukla")
@(define signing-key
   "sk-ecdsa-sha2-nistp256@openssh.com AAAAInNrLWVjZHNhLXNoYTItbmlzdHAyNTZAb3BlbnNzaC5jb20AAAAIbmlzdHAyNTYAAABBBGMHABBwEZHQR8ALxdcaRHmOIHNjYWJGfChBjHQmD2DnbdYg2krJmI9SD5+QrtlL/4Mn/lV4OmWKab5g0VL5eosAAAAEc3NoOg== svayam-macbook-pro")
@(define gpg-fingerprint "7269 2559 94B4 1EC1 8E50  8FA3 A73E F238 C413 F7A7")

@(define personal-email "ved@atharvashukla.com")
@(define work-email     "atharva@bharatatomic.com")

@(define (url-link url)
   (hyperlink url (regexp-replace #rx"^https?://" url "")))

@(define (email-link addr)
   (hyperlink (string-append "mailto:" addr) addr))

@(define page-style
   (style #f
          (list (head-extra
                 '(meta ((name "description")
                         (content "Atharva Shukla — personal website."))))
                (head-extra
                 `(link ((rel "canonical")
                         (href ,(string-append site-url "/"))))))))

@title[#:style page-style #:version ""]{Atharva Shukla}

@image["propic.jpg" #:style
       (style #f (list (attributes '((width . "100")))))]{Atharva Shukla}

Welcome! I'm Atharva Shukla.

@section[#:tag "about"]{About}

I work at Bharat Atomic Labs, Bhopal where we're building cool stuff!

@section[#:tag "work"]{Work}

@itemlist[
  @item{@hyperlink[bharatatomic-url]{Bharat Atomic} (@hyperlink[svayam-url]{@tt{svayam}})}
  @item{@hyperlink[invariant-url]{@italic{The Little Opticist}}}
  @item{@hyperlink[buildindia-url]{Guiding Principle}}
  @item{@hyperlink[htdp-url]{Solutions to HtDP}}
]

@section[#:tag "contact"]{Contact}

@itemlist[
  @item{Personal email: @email-link[personal-email]}
  @item{Work email: @email-link[work-email]}
  @item{Web: @url-link[site-url]}
]

@section[#:tag "keys"]{Keys}

Commits and builds of my sites are signed with these keys.

@itemlist[
  @item{GPG: @url-link[(string-append github-url ".gpg")]}
  @item{SSH: @url-link[(string-append github-url ".keys")]}
  @item{SSH signing: @url-link["https://api.github.com/users/atharvashukla/ssh_signing_keys"]}
]

@subsection[#:tag "signing-key"]{Signing key (Secure Enclave, svayam-macbook-pro)}

@verbatim{@(ssh-fingerprint signing-key)}

@verbatim{@|signing-key|}

@subsection[#:tag "gpg"]{GPG}

@verbatim{@|gpg-fingerprint|}

@verbatim|{
-----BEGIN PGP PUBLIC KEY BLOCK-----

mDMEawrqXxYJKwYBBAHaRw8BAQdAjfIS7YHyArDXFfar1FYOrv4d0jGswfYJ3T0Q
J4dq+SK0JkF0aGFydmEgU2h1a2xhIDx2ZWRAYXRoYXJ2YXNodWtsYS5jb20+iK8E
ExYKAFcWIQRyaSVZlLQewY5Qj6OnPvI4xBP3pwUCawrqXxsUgAAAAAAEAA5tYW51
MiwyLjUrMS4xMiwwLDMCGwMFCwkIBwICIgIGFQoJCAsCBBYCAwECHgcCF4AACgkQ
pz7yOMQT96fkiQD8CL56GYnPAx27YITk/Nf9PzS2hu1cy3hnZ38KP9N1MvQA/3Ug
9xlelED1HZKsKrVRHCyPIOtF567MNlnUfVjvQNMC
=vr0q
-----END PGP PUBLIC KEY BLOCK-----
}|

@italic{Built with @hyperlink[racket-url]{Racket}.}

@(build-footer)
