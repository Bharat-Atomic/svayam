; Electron Gun: Base Definitions

; The base definitions used by the electron-gun data definitions:
; units (atomic data) and enumerations. Every leaf of the gun tree
; is one of them.
; 
; Units: length m, voltage V, current A, temperature K, angle rad,
; energy eV, power W, time s. Positions are measured along the optic axis
; z (0 at the emitter, increasing toward the specimen).

; --- Values ---

; Numbers (Informal)
; Programs may use natural numbers, integers, rational numbers,
; real numbers, complex numbers. It's important to distinguish between
; exact and inexact numbers (#i prefix before a number warns of a lack of
; precision). We may refine our data definitions by using appropriate
; words like Integer, Rational, PositiveNumber, NonnegativeNumber, and so on. End.

; --- Strings (Informal) ---

; Programs may use strings: text written between double quotes. A data
; definition may list a few fixed string
; values; that is an enumeration.
; A "one of" data definition may also list other data definitions,
; like a Module that is an Aperture or an Electrode; that is an
; itemization, and its cases are not strings. A "one of" may
; even mix the two, such as a literal value and a structure. End.

; A Boolean is one of:
; - true
; - false
; interpretation boolean values represent the status of a switch: 
; yes or no.

; --- Data Definitions ---

; An N is a Natural number (Are whole counting numbers starting from 0 excluding negative numbers, fractions, and decimals.)

; An RTN is a Rational Number (any real number that includes real numbers that can be written in the form p/q where p and q are integers and q is not 0. Their decimals either terminate or repeat forever.)

; An I is an Integer comprising all natural numbers and negatives. 

; An IRTN is an irrational number (real number that cannot be written as p/q and their decimals go on forever without repeating)

; An NNN is a Non-negative number (comprises of RTN and IRTN that are positive) 

; A PN is a Non-negative number (comprises of RTN and IRTN that are positive excluding 0)

; An RN is a Real Number (comprises of RTN and IRTN)


Proper data definitions for numbers cannot be constructed without going into understanding how computers represent numbers. If you’re interested in the rigorous definition of floating point arithmetic, check out IEEE Std 754. For now, I’ll describe numbers properly in the Number Data Definitions tab.  

; A Length is an NNN
; interpretation a size or distance in metres (m); sizes use PositiveLength. 


; A PositiveLength is a PN
; interpretation a physical size in metres that must be larger than 
; zero: a radius, a diameter, a thickness, a spacing, a wavelength. 
; Zero or negative would describe no object at all.

; A Distance is a NNN
; interpretation a distance in metres between two points; 0 means 
; they are the same point.

; An AxialPosition is an RN
; interpretation a position, in metres, along the optic axis. 0 is the ; emitter apex; in the CNT gun it is the emitting plane. AxialPosition ; increases down the column, towards the specimen: negative values are ; above the emitter top, positive values below it.

; A TransversePosition is an RN
; interpretation one sideways coordinate, in metres, in a plane 
; perpendicular to the optic axis; 0 is on the axis. The two sideways 
; coordinates and the AxialPosition form a right-handed system.

; A Radius is an NNN
; interpretation a distance, in metres, from the optic axis: the square 
; root of the sum of the squares of the two TransversePosition 
; coordinates. Because the gun is (nearly) rotationally symmetric, 
; many quantities depend only on the Radius and the AxialPosition. 0 
; is on the axis.

; An Area is a NNN
; interpretation a surface area in square metres (m^2). A 
; CurrentDensity times an Area gives a Current.

; An Angle is an RN
; interpretation an angle in radians (rad); 1 mrad = 0.001 rad, 
; about 0.057 degrees. Degrees to radians: multiply by pi/180. Beam 
; half-angles are typically 1e-4 to 1e-2 rad; emission angles at the 
; cathode can be much larger (up to pi/2).

; A PolarAngle is an Angle
; interpretation how far a direction leans away from the optic axis, 
; in radians: 0 points straight down the column, pi/2 points 
; sideways, pi points straight up.
; constraint at least 0 and at most pi.

; An AzimuthAngle is an Angle
; interpretation which way round the axis a direction faces, in 
; radians, measured in the sideways plane from the X axis 
; toward the Y axis.
; constraint at least 0 and below 2pi.

; A SolidAngle is an RN 
; interpretation the 3D width of a cone, in steradians (sr). For a 
; narrow cone it is about pi times the square of the cone's 
; half-angle (an Angle); a full sphere is 4 pi sr.
; constraint at most 4 pi.

; A Voltage is an RTN
; interpretation an electrode voltage in volts (V), measured 
; relative to the emitter, not to ground. Negative repels electrons 
; (wehnelt, suppressor); positive attracts and accelerates them 
; (extractor, anode).

; An AcceleratingVoltage is an NNN
; interpretation the total voltage, in volts, between the emitter 
; and the grounded anode. It equals the beam energy in eV
; constraint between 0 and 100,000, both inclusive.

; A NormalizedPotential is a NNN
; interpretation the electric potential of the gun field, scaled so 
; that it is 0 on cathode metal and 1 on grounded metal. The real 
; potential relative to ground is the AcceleratingVoltage times 
; (this value minus 1), so one field solve serves every 
; AcceleratingVoltage.
; constraint at most 1.

; An ElectricField is an NNN
; interpretation the magnitude of the electric field, in volts per 
; metre (V/m); 1 MV/m = 1e6 V/m = 1 kV/mm. At an emitter tip it 
; controls field and Schottky emission; elsewhere in the gun it is a 
; high-voltage stress, and very large fields can cause arcing.

; A Current is an NNN
; interpretation an electric current in amperes (A): how much charge 
; flows per second. Typical beam currents are 1e-12 A to 1e-6 A; 1 
; nA is about 6.24e9 electrons per second.

; A Resistance is a NNN
; interpretation electrical resistance in ohms. Used for the hot 
; resistance of a heated filament (heating power = current^2 x
; resistance) and for a wehnelt auto-bias resistor (the emission 
; current through it makes the wehnelt negative by current x
; resistance, which stabilises the beam current).

; A CurrentDensity is an NNN 
; interpretation emitted current per unit area of emitter surface, 
; in A/m^2. Multiplying by an Area gives a Current. 1 A/cm^2 = 1e4 
; A/m^2.

; A Temperature is a PN
; interpretation absolute temperature in kelvin (K). Room 
; temperature is about 300 K.

; An Energy is an NNN
; interpretation an energy in electron-volts (eV): the energy one 
; electron gains crossing 1 volt. 1 keV = 1000 eV.

; A WorkFunction is a PN
; interpretation the energy in eV that an electron needs to escape 
; the emitter surface. Lower means easier emission. It appears in an 
; exponent, so a small change is a huge change in current
; using Richardson-Dushman or Schottky emission or Fowler-Nordheim 
; constraint between 1 and 6, inclusive.

; A RichardsonValue is a PN
; interpretation the scale factor, in A/(m^2 K^2), of the Richardson 
; law for a particular emitter surface: the emitted CurrentDensity 
; is this value times the square of the Temperature times exp(-
; WorkFunction / (Boltzmann constant x Temperature)). The ideal 
; (free-electron) value is 1.20173e6; real surfaces are often lower.

; A Power is a NNN
; interpretation a power in watts (W). Used for the heating laser of 
; a LaserCNT emitter (the configuration gives it in mW) or heat analysis.

; A Wavelength is a PN
; interpretation the wavelength of the heating laser, in metres (the 
; configuration gives it in nm). A photon's energy is Planck's 
; constant times the speed of light divided by the wavelength: 650 
; nm gives 1.91 eV (red), 266 nm gives 4.66 eV (UV).

; An Irradiance is a NNN
; interpretation laser power per unit area falling on the emitter 
; surface, in W/m^2. 

; A ThermalConductivity is a PN
; interpretation how well heat flows sideways (radially) in the CNT 
; layer, in W/(m K): a material's ability to conduct heat along a 
; temperature gradient. Used only by the CNT model.

; A Conductance is a NNN
; interpretation heat lost per unit area per kelvin of temperature 
; rise, from the CNT layer into its substrate, in W/(m^2 K). Used 
; only by the CNT model.

; A RelativePermittivity is a PN
; interpretation the dielectric constant: how strongly an insulator 
; reduces the electric field passing through it, 
; compared to vacuum. At Vacuum RelativePermittivity is 1.
; constraint at least 1.

; A Brightness is a NNN
; interpretation current per source area per solid angle, in A/(m^2 
; sr): a Current divided by the product of an Area and a SolidAngle.

; A ReducedBrightness is a NNN
; interpretation brightness divided by the beam energy (in V), in 
; A/(m^2 sr V). It stays the same all the way down the column, so it 
; is the figure of merit of a source.

; A NormalizedMomentum is a PN
; interpretation one component of an electron's momentum divided by 
; the electron mass times the speed of light. 
; It is basically the momentum measured in units of mc. 
; It is the relativistic momentum.
; The sign gives the direction: 
; two components are sideways, one is along the axis 
; (positive = downstream).

; A Pressure is a PN
; interpretation gas pressure in pascals (Pa). Atmosphere is about 
; 1e5 Pa; electron guns need vacuum. Each emitter needs a minimum 
; vacuum: tungsten ~1e-3 Pa, LaB6 below 1e-4 Pa, Schottky ~1e-7 Pa, 
; cold FE 1e-6 to 1e-8 Pa. (1 mbar = 100 Pa; 1 Torr = 133.3 Pa.)

; A PumpingSpeed is an NNN
; interpretation how much gas volume a vacuum pump removes per 
; second, in cubic metres per second (m^3/s). Pumps are usually 
; quoted in litres per second: 1 L/s = 1e-3 m^3/s.

; A Duration is an NNN
; interpretation a length of time in seconds (s); 1 hour = 3600 s. 
; Used for emitter lifetimes.

; A Frequency is an NNN
; interpretation how often something repeats, in hertz (Hz, per 
; second). Used for the ripple of the high-voltage supply: a 
; switching supply ripples at kHz, a mains-derived one at 50 or 100 
; Hz.

; A Name is a String
; interpretation a human-readable label (a gun's name). Not used in any calculation.
