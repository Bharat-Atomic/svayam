#lang little-opticist/book
@chapter[29]{The Wishlist}

@lede{What you have, what you were told, and what to build next.}

@frame{
When you design a large program, and a function you need does not exist yet, what do you do?

@reply{
I write its signature and purpose on the wishlist, pretend it exists, and carry on.
}}

@frame{
This book did that with nature. Four times I said “take this on trust”. Each was an entry on a wishlist: something to be derived later. Read them back to me.

@reply{
@itemlist[#:style 'ordered
@item{A magnetic field pushes a moving electron sideways, across its motion and across the field. (@Chapter[11].)}
@item{In a round magnetic lens, seen from a turntable turning at the rate @code{k}, the ray obeys the lens law with stiffness @code{k} squared. (Chapters 11 and 14.)}
@item{The law of motion can be derived from one function by Hamilton's recipe, and for a round magnetic lens that function is @code{true-H}. (Chapters 17 and 18.)}
@item{An electron is a wave, with a wavelength of Planck's constant over its momentum. (@Chapter[21].)}
]
}}

@frame{
The fourth belongs to quantum mechanics, and is another journey. The first three are one fact seen from three distances, and SICM derives them in this order. You have been using its tools all along, so you can read it as a user, not a tourist.
}

@grid{
To discharge | Read in SICM | You already use
Why Hamilton's recipe is right | 1.1–1.5 (the action, Lagrange's equations); 3.1 (Hamilton's equations) | @code{partial}, @code{Hamiltonian->state-derivative}
Where the sideways push and @code{true-H} come from | 1.6 (how to find a Lagrangian); 3.1 (the Legendre transform) | @code{true-H}
Why @code{z} may be used as the clock | 1.7 (evolution of state); 5.4 | @code{state-advancer}, @code{(up z x p)}
Why a round lens must turn the image | 1.8 (conserved quantities, Noether); 3.4 | @code{glaser-turn}
Why area on the chart is conserved | 3.8 (Liouville); 5.2 (symplectic maps) | @code{determinant}, @code{area}
Why changing the description solved the lens | 5.1 (canonical transformations) | @code{gaze}, @code{apparent}
Why Cs is a sum along the paraxial ray | 5.9–5.11 (Lie series); chapter 6 (perturbation theory) | @code{cs-law}
}

@frame{
The section numbers are those of the second edition, which is free to read on the publisher's site. The copy on your desk is the first; its chapters are the same and its sections nearly so.

@reply{
SICM writes its states as @code{(up t q p)}, with the time first. Ours were @code{(up z x p)}.
}}

@frame{
The same tuple. In this book the distance along the axis played the part of time: it was the clock. When SICM says “time”, read “@code{z}”; when it says “coordinate”, read “@code{x}”. Its first three chapters build Hamiltonians out of an older kind of function, the Lagrangian. The first thing to try, when you get there, is to recover @code{lens-H} from a Lagrangian with @code{Lagrangian->Hamiltonian}.
}

@frame{
Now your own wishlist. What does our simulator not do?

@reply{
Let me write them as wishes.

@sketch|{
; field-on-axis : Lens -> [Number -> Number]
; the k of a real lens, from its coils and iron
}|

We only ever had the bell. But @code{lens-law}, @code{slice-lens}, @code{cs-law} and @code{cc-law} all consume @code{k} or @code{kk} as a @emph{function}. None of them knows about Glaser. If a field solver hands me @code{k} as a function of @code{z}, they all work at once.
}}

@frame{
That is your colleagues' @code{Generate_Field}. With one caution: @code{state-advancer} wants a law-maker whose knobs are numbers. For a solved field the knob might be the coil current. And off the axis?

@reply{
@sketch|{
; field-off-axis :
;   [Number -> Number] -> [Number Number -> Number]
; the disc-averaged field in the bore, from
; the field on the axis
}|

@code{bell-off} was handed to me. You said the field in an empty bore is fixed by its values on the axis. There must be a function that does that for any @code{k}.
}}

@frame{
There is, and it is an integral, due to Whittaker. Exercise 18.3 gave you its first two terms, which you could write today with @code{D}. With it, @code{true-H} works for any lens. Next.

@reply{
@sketch|{
; trace-3d : Field State6 Number -> State6
; the true path in space: three positions and
; three momenta, with the time as the clock
}|

Our true ray started on the axis, and we rode the turntable. A ray that starts off the axis, aimed to one side, is not confined to a plane through the axis. To follow it I need all six numbers. And then I can see the aberrations that only off-axis points suffer.
}}

@frame{
That is your colleagues' @code{Ray_Tracer}. There is a stepper for it, named after Boris, which keeps the electron's speed @emph{exactly} constant at every step, as your slices kept the determinant. You know why one would choose such a stepper.

@reply{
Because the first law says the speed cannot change. An approximation should keep the truths I care about. Chapters 8 and 10.

@sketch|{
; a true law that state-advancer can swallow whole
; electric lenses, where the speed does change
; a Beam of Beamlets that carry current and energy
; a Column that is a list of Lenses and Apertures
;   at positions, as the team defines it
; a corrector for colour, which needs an electric field
}|
}}

@frame{
Each of the last four is a variant added to a data definition you already have, and you know what happens then.

@reply{
The functions tell me where they must change.
}}

@frame{
Here is how what you built lines up with your colleagues' definitions.
}

@grid{
Their definition | In this book | Chapter
@code{Initial_Beam_Specs}, a Beam of Beamlets | @code{Source}, @code{Beam}, @code{fan} | 15, 16, 21
@code{Lens}, @code{Generate_Field} | @code{bell}, @code{bell-off} (one analytic lens) | 11, 18
@code{Paraxial_diff_eqn} | @code{lens-law}, @code{lens-H} | 10, 17
the two principal rays | @code{H} and @code{G}; @code{glaser-h} | 4, 13
@code{Image_Plane} | @code{find-zero} on @code{h}; @code{glaser-image} | 11, 13
@code{Demagnification} | @code{magnification}; @code{glaser-mag} | 5, 13
@code{Ray_Tracer} | @code{runge-kutta} on the compiled @code{true-H} law (rays from the axis only) | 18
@code{Aberration_Coefficients}, by @code{Scherzer_Integral} | @code{cs-by-integral}, @code{cc-by-integral} | 19, 20
@code{Aberration_Coefficients}, by @code{Ray_Tracer} | @code{cs-by-rays}, @code{CC-BY-RAYS} | 19, 20
@code{Probe_Sizes}, @code{Blur} | @code{probe}, @code{blur-total}, @code{best-angle} | 21
@code{Transmission_Current} | @code{transmit}, @code{acceptance} | 16
}

@frame{


@reply{
One thing puzzles me in their document. It calls the ray that starts at height 1 with slope 0 the @emph{axial} ray, and the one that starts on the axis with slope 1 the @emph{field} ray. We have it the other way round.
}}

@frame{
So does their own proof, and so do most books: the axial ray is the one that leaves the axial point of the object. Mention it to them. Getting two names crossed in a data definition is exactly the kind of mistake that a test against a theorem catches and a meeting does not.
}

@frame{
One last question. In the preface I claimed that three habits you already had were most of optics. Were they?

@reply{
The data definition told me what a ray is and what a column is, and after that @code{trace-ray} wrote itself. The examples were where I learned things: I did not understand an image until three fractions all came out zero. And the tests…

The tests changed character, twice. In HtDP a test said “my function does what I meant”. Here the good ones said “nature does what the theorem says”: the determinant is 1; the area is 4; the image is at one quarter. And then, when I stopped choosing numbers, a test became a proof.
}}

@frame{
And what did optics teach you about programming that you did not know?

@reply{
That a function consuming a function is not an advanced topic. It is how the subject is spoken. A lens is a function. A law is a function made from it. @code{D} is a function that reads functions.

That an unchosen number is still a number, and a program that works on one has been tested on all of them.

And that before writing a loop I should ask what the loop cannot change.
}}

@frame{
Then you are an opticist. A little one. Go and build the column.
}

@snack{The end. Have whatever you like.}
