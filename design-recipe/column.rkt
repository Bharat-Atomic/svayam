; --- Motivation --- 

; Theorem: A compiler and the runtime of a language articulate error
; messages under the assumption that the programmer knows the entire language.

; Therefore we construct a small language by codifying notation from
; pre-algebra courses in middle-school: function definitions, function
; applications, conditionals. And we extend this small set with atomic data
; (numbers, booleans) plus structure definitions.


;; --- Grammar --- 

; program = definition-or-expression ...
; 
; definition-or-expression = definition
;                          | expression
; 
; definition = (define (variable variable variable ...) expression)
; 
; expression = variable 
;            | value
;            | (primitive expression expression ...)
;            | (variable expression expression ...)
;            | (cond [expression expression] ... [expression expression])
;            | (cond [expression expression] ... [else expression])
; 
; interpretation a grammar of a language dictates how to form sentences.  


;; --- Values ---

; Numbers Data Definitions


; A Boolean is one of:
; - true
; - false
; interpretation boolean values represent the status of a switch


; Any value is one of:
; - Number
; - Boolean
; - (make-column Beam ModuleStack)
; ...
; interpretation represents the universe of data



; empty : empty?
; The empty list: '()
; 
; 
; true : boolean?
; The true value. #true
; 
; 
; false : boolean?
; The false value: #false
;

;; --- Constructors ---
; 
; (cons x y) -> list?
;    x : any/c
;    y : list?
; Constructs a list.
; 
; 
; (list x ...) -> list?
;    x : any/c
; Constructs a list of its arguments.



;; --- Predicates --
; 
; (empty? x) -> boolean?
;    x : any/c
; Determines whether some value is the empty list.
; 
; 
; (boolean? x) -> boolean?
;    x : any/c
; Determines whether some value is a boolean.
; 
; 
; (cons? x) -> boolean?
;    x : any/c
; Determines whether some value is a constructed list.
; 
; 
; (list? x) -> boolean?
;    x : any/c
; Checks whether the given value is a list.
; 

;; --- Data Definitions ---


; An N is a Natural number
; An NNN is a Non-negative number
; A PN is a Positive number

; A Column is a structure
;   (make-column Beam ModuleStack)
; interpretation (make-column beam modulestack) is a charged-particle
; beam and an ordered sequence of optical elements - modulestack.

; A Beam is a List-of-beamlet
; A List-of-beamlet is one of:
; - '()
; - (cons Beamlet List-of-beamlet)
; interpretation the collection of elements that make up a beam.
; constraint no two beamlets cover the same position and energy bin.

; A Beamlet is a structure:
;   (make-beamlet NNN NNN N NNN N N PN NNN NNN)
; interpretation (make-beamlet r da z dz slope div e de curr) is one 
; element of a beam, shaped as a frustum of a cone around the optic 
; axis. Its cross-section at position z is a ring of radius r and area 
; da (it is a disc when r is 0). From there it extends dz along the
; axis in the direction of travel, its wall is tilted by slope and
; opens at half angle div (it is negative when converging), and it
; carries current curr from electrons with energy within de/2 of e.

; A ModuleStack is a List-of-module:
; A List-of-module is one of:
; - '()
; - (cons Module List-of-module)
; interpretation A sequence of lenses and apertures ordered from source
; to target.

; A Module is one of:
; - Aperture
; - Lens
; interpretation A module can either be an aperture or a lens.

; A Blur is a structure:
;   (make-blur NNN NNN NNN NNN)
; interpretation (make-blur geo sph chr dif) is the probe-size budget
; at a plane where the source is imaged. Each field is the diameter of
; the disc holding half the probe current if only that effect acted on 
; the beam: geo from the image of the source, sph from the spherical 
; aberration, chr from chromatic aberration, and dif from diffraction.

; ----------------------------------------------------------------------------

; Wishlist:
; - Lens
; - Aperture

; A lens is a structure: 
;   (make-lens List-of-body List-of-coil)

; A Body is a structure: 
;   (make-body Polygon Material N)
; n is the voltage here

; A Material is a structure: 
;   (make-material BHCurve)

; BHCurve is one of:
; - '()
; - (cons BHPoint BHCurve)

; BHPoint is a structure: 
;   (make-bh PN PN) 
; interp.

; Primary data for the curves:
; https://www.femm.info/doku/doku.php?id=softmagneticmaterials
