#lang scribble/manual
@(require "../../common.rkt")

@;; A team member row: linked name, then role.
@(define (person name url role)
   (list (hyperlink url name) role))

@title[#:style 'hidden]{Bharat Atomic}

@image["bharatatomic-logo.svg" #:scale 0.15]{Bharat Atomic. It Matters.}

An electron beam is one of the few probes that can both see and write at
the atomic scale. Bharat Atomic is building scanning electron microscope
and e-beam lithography (SEM+EBL) machines. Beyond electron optics, we
work on calibration-free, atomic-scale quantum sensing.

@hyperlink["https://buildindia.club"]{Guiding Principle}

@section[#:tag "team"]{Team}

Our team spans charged particle optics, laser and X-ray physics,
accelerator systems, precision electronics, vacuum instrumentation, and
formal methods in software verification.

@tabular[#:sep @hspace[3]
 (list
  (person "Atharva Shukla"
          "https://www.linkedin.com/in/atharvashukla/"
          "Founder & Software Engineer")
  (person "Dr. Sudipta Das"
          "https://www.linkedin.com/in/sudipta-das-phd/"
          "Lead Scientist")
  (person "Vishnukumar Chaudhary"
          "https://www.linkedin.com/in/vishnukumar-chaudhary-1831401ba/"
          "Lead Systems Architect, Electronics")
  (person "Dr. Bhargava Ram"
          "https://www.linkedin.com/in/bhargava-ram-niraghatam-83434a39/"
          "Electron Optics Engineer & Scientist")
  (person "Prerana Chakrabarti"
          "https://www.linkedin.com/in/prerana-chakrabarti-417b84b0/"
          "Research Engineer"))]

@subsection[#:tag "advisors"]{Advisors}

@tabular[#:sep @hspace[3]
 (list
  (person "Dr. Avanish Kumar Srivastava"
          "https://iitgn.ac.in/faculty/guestprof/avanish"
          "Former Director, CSIR-AMPRI")
  (person "Dr. Anil Kumar Mishra"
          "https://iitr.ac.in/Departments/Chemistry%20Department/People/Faculty/800049.html"
          "Former Director, INMAS-DRDO"))]

@section[#:tag "contact"]{Contact}

@hyperlink["https://atharvashukla.com"]{Atharva Shukla}
@linebreak[]
@hyperlink["mailto:atharva@bharatatomic.com"]{atharva@"@"bharatatomic.com}
@linebreak[]
Bhopal, Madhya Pradesh, India

Built with @hyperlink["https://racket-lang.org"]{Racket}

@section[#:tag "maintainer"]{Maintainer}

Commits and builds are
signed with the keys listed at @hyperlink["https://atharvashukla.com"]{https://atharvashukla.com}.

@(build-footer)
