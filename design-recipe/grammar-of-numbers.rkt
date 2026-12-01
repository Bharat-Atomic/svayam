; general-number = radix exactness number
;                | exactness radix number
; 
; radix = empty | #b | #o | #d | #x
; 
; exactness = empty | #e | #i
; 
; number = exact 
;        | inexact
; 
; exact = exact-rational
;       | exact-complex
; 
; exact-rational = optional-sign unsigned-rational
; 
; unsigned-rational = unsigned-integer
;                   | unsigned-integer / unsigned-integer
; 
; exact-integer = optional-sign unsigned-integer
; 
; unsigned-integer = digit digit ...
; 
; exact-complex = sign i
;               | sign unsigned-rational i
;               | exact-rational sign i
;               | exact-rational sign unsigned-rational i
; 
; inexact = inexact-real
;         | inexact-complex
; 
; inexact-real = optional-sign inexact-normal
;              | sign inexact-special
; 
; inexact-unsigned = inexact-normal
;                  | inexact-special
; 
; inexact-normal = inexact-simple
;                | inexact-simple exp-mark exact-integer
; 
; inexact-simple = digits#
;                | digits# . # ...
;                | . digits#
;                | unsigned-integer . digits#
;                | digits# / digits#
; 
; digits# = digit digit ... # ...
; 
; inexact
