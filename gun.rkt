; Electron Gun: Data Definitions

; The electron gun as one tree of data definitions. Every branch ends
; in a base definition from "Base Data Definitions" (Length, Voltage, Angle, ...). Names from that document are shown in blue.

; The Gun

; A Gun is a structure:
;   (make-gun Name GunOrientation EmitterAssembly ElectrodeStack
;     InsulationStack Enclosure Vacuum)
; interpretation (make-gun name gun-orientation emitter-assembly electrodes
; insulators enclosure vacuum) is one complete electron 
; gun: name labels it; gun-orientation places the gun in the column 
; (where its reference origin should be, and how far it is tilted 
; and shifted); emitter-assembly is the emitter with its mount and 
; its supply; electrodes are the electrodes from top to bottom; 
; insulators hold the electrodes apart; enclosure is the grounded 
; housing, with its beam tube, ports and feedthrough; and vacuum is 
; the vacuum the gun runs in.
; constraint the gun frame starts at the gun's reference origin: the 
; point on the mechanical axis of the housing where the emitter apex 
; should be, with z down that axis. Every child of the gun is placed 
; in this frame by its own Orientation.

; A CartesianPosn is a structure:
;   (make-cartesian-posn TransversePosition TransversePosition
;     AxialPosition)
; interpretation (make-cartesian-posn x y z) is a point given by 
; three straight distances from the origin:z is along the optic axis. A 
; point on the axis has x and y both 0.

; A CylindricalPosn is a structure:
;   (make-cylindrical-posn Radius AzimuthAngle AxialPosition)
; interpretation (make-cylindrical-posn r phi z) is a point given by 
; its distance r from the optic axis, the direction phi it lies in
; around the axis, and its height z along the axis. 
; As a CartesianPosn it is x = r cos phi, y = r sin phi, z = z. 
; A rotationally symmetric part looks the same for every phi.
; constraint when r is 0 the point is on the axis and phi is 0.

; A SphericalPosn is a structure:
;   (make-spherical-posn Distance PolarAngle AzimuthAngle)
; interpretation (make-spherical-posn rho theta phi) is a point 
; given by its straight-line distance rho from the origin, how far 
; theta the line to it leans from the optic axis, and the direction 
; phi it leans toward. As a CartesianPosn it is x = rho sin theta 
; cos phi, y = rho sin theta sin phi, z = rho cos theta. Used about 
; a pivot, theta and phi are a tilt and rho is the lever arm.
; constraint when rho is 0, theta and phi are 0; when theta is 0 or 
; pi, phi is 0.

; A Misalignment is a structure:
;   (make-misalignment CartesianPosn SphericalPosn CartesianPosn)
; interpretation (make-misalignment pivot tilt shift) is how far one 
; part sits from where it should be. The part turns about pivot; 
; tilt is where the part's reference point (its apex or centre) has 
; gone after leaning, seen from pivot: its lever arm, how far it leans
; from the axis and toward which direction (tilt is about leaning the
; part about the pivot by theta, toward phi. The reference point swings
; on an arm of length rho); then the whole part, pivot 
; included, is moved sideways by shift, measured from where pivot 
; should be (shift is sliding everything sideways by the shift's x and
; y). A tilt that leans by 0 and a shift of 0 everywhere is a 
; perfectly placed part.
; constraint the lean of tilt is below pi/2 because a part may lean,
; but not lie sideways or turn upside down. Real misalignments are a
; few mrad. 
; constraint the z of shift is 0: the screws shift a part only 
; sideways (x and y), never along the axis.

; An Orientation is a structure:
;   (make-orientation CylindricalPosn Misalignment)
; interpretation (make-orientation datum misalignment) is where one 
; part sits inside its parent: datum is where the part's reference 
; origin (its reference pinhole or datum point) should be, in the 
; parent's frame, and misalignment is how far the part actually is 
; from there. The part's own frame starts at its reference origin 
; with z along the part's own axis, and the part's children are 
; placed in that frame. So every level of the gun carries its own 
; orientation, and the error of a part deep in the tree builds up 
; from the errors of all its parents.
; constraint the pivot of misalignment is given in the part's own 
; frame.


; Module Orientations

; Each module has its own kind of orientation, so the gun, the emitter
; and the electrodes are never misplaced. Each is an Orientation; its
; name says which part it places, in which parent frame, and which
; point of the part is its reference origin.

; A GunOrientation is an Orientation
; interpretation places the whole gun module in the column: the 
; datum is where the gun's reference origin should be in the column 
; frame, and the misalignment is the tilt and shift of the whole 
; gun.

; An EmitterAssemblyOrientation is an Orientation
; interpretation places the emitter assembly in the gun frame: the 
; datum is where the assembly's reference origin should be, and the 
; misalignment is what the alignment screws correct.

; A MountOrientation is an Orientation
; interpretation places the emitter mount in the frame of the 
; emitter assembly; its reference origin is the centre of the 
; mount's face.

; An EmitterOrientation is an Orientation
; interpretation places the emitter in the frame of the mount; its 
; reference origin is the emitter apex.

; An ElectrodeOrientation is an Orientation
; interpretation places one electrode in the gun frame; its 
; reference origin is the centre of the electrode's upper face (for 
; a Cup, the underside of its roof).
; constraint the datum is on the axis: its r and phi are 0. Meaning no
; distance from the axis and on the axis there is no direction to point
; to, so phi is fixed at 0 to keep it unique. Only z (electrode’s
; design height can vary).

; An InsulatorOrientation is an Orientation
; interpretation places one insulator in the gun frame; its 
; reference origin is the centre of the insulator's upper end.
; constraint the datum is on the axis: its r and phi are 0.

; A FeedthroughOrientation is an Orientation
; interpretation places the high-voltage feedthrough in the gun 
; frame; its reference origin is the centre of its flange face.

; Emitter

; An EmitterAssembly is a structure:
;   (make-emitter-assembly Orientation EmitterMount)
; interpretation (make-emitter-assembly orientation mount) is the 
; emitter module the alignment screws move: orientation places it in 
; the gun frame, and mount is the base it carries, with the emitter 
; on it.

; An EmitterMount is a structure:
;   (make-emitter-mount MountOrientation Dielectric PositiveLength
;     PositiveLength Emitter)
; interpretation (make-emitter-mount mount-orientation base diameter 
; height emitter) is the base the emitter is built on: 
; mount-orientation places it in the frame of the emitter assembly; 
; it is a disc of base with diameter diameter, whose face sits 
; height above the emitter apex; and it carries emitter.

; An Emitter is a structure:
;   (make-emitter EmitterOrientation EmitterKind HighVoltageSupply)
; interpretation (make-emitter emitter-orientation kind supply) is 
; the emitting element: emitter-orientation places its apex in the 
; frame of the mount; kind is the kind of cathode with its physics; 
; and supply holds it at the accelerating voltage.

; A HighVoltageSupply is a structure:
;   (make-hv-supply AcceleratingVoltage Voltage Frequency NNN
;     Current)
; interpretation (make-hv-supply v-acc ripple ripple-frequency drift 
; current-limit) is the supply that holds the emitter below ground: 
; its nominal voltage is v-acc (the beam energy in eV); a ripple of 
; ripple (RMS) at ripple-frequency rides on it; it drifts slowly by 
; the fraction drift per hour; and it delivers at most current-limit.
; constraint ripple is at least 0 and much smaller than v-acc.
