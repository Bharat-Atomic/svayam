#lang little-opticist/book
@matter[#:tag "the-laws-and-the-commandments"]{The Laws and the Commandments}

@lede{To keep by the keyboard.}

@heading{The Commandments}

@grid[#:headings? #f]{
@bold{First} | Take your examples from numbers you can check exactly. Then try a symbol: it is every example at once.
@bold{Second} | Let the shape of the data be the shape of the function. A column is a list, so tracing is a fold, and the ray is what the fold remembers.
@bold{Third} | Name the invariant before you compute. What nothing can change tells you more than what something happens to do.
@bold{Fourth} | Exact numbers for theorems. Inexact numbers for journeys.
@bold{Fifth} | Know your order. Before you halve the step, say what the error must do. Then look.
@bold{Sixth} | When a problem is hard, change how you describe it, until it is one you have already solved.
@bold{Seventh} | Write one function for the system, and derive its law. Never copy out by hand what a machine can derive.
@bold{Eighth} | An aberration is a departure from the Law of Two Rays. To find one, look for what does not double when the ray doubles.
@bold{Ninth} | Compute every number that matters in two ways that share as little as possible.
@bold{Tenth} | To beat Scherzer, break one of his assumptions, on purpose and by name.
}

@heading{The Commandments are the two recipes}

Each Commandment is a step of a design recipe, said for physics.

@grid{
Commandment | In the recipe for a function | In the recipe for a piece of optics
First: exact examples, then a symbol | 3 Examples; 6 Tests | 3 Special rays; 6 Checks
Second: the shape of the data is the shape of the function | 4 Template |
Third: name the invariant before you compute |  | 4 Invariant
Fourth: exact for theorems, inexact for journeys | 6 Tests | 6 Checks
Fifth: know your order | 6 Tests, of a method that approximates | 6 Checks
Sixth: change the description until the problem is solved | 1 Data | 1 State
Seventh: one function for the system; derive its law | abstraction | 5 Law
Eighth: an aberration is a departure from the Law of Two Rays | refinement | 6 Checks
Ninth: every number that matters, two ways | 6 Tests | 6 Checks
Tenth: to beat Scherzer, break an assumption by name | 1 Data: read the definition of the thing you are told is impossible | 2 Planes and purpose
}

@heading{The Laws}

@grid{
 |  | Chapter
@bold{The Drift} | In empty space the slope stays. The height grows by the distance times the slope. | 1
@bold{The Kick} | A thin lens keeps the height. It lowers the slope by the power times the height. | 1
@bold{Two Rays} | The trace of a sum is the sum of the traces; the trace of a scaled ray is the scaled trace. | 4
@bold{The Image} | A column forms an image where @code{h} is zero. There, @code{g} is the magnification. | 5
@bold{The Determinant} | For every column, @code{g} times @code{dh} minus @code{h} times @code{dg} is exactly 1. | 6
@bold{The Round Lens} | On a turntable turning at the rate @code{k}, the slope of the slope of a ray is minus @code{k} squared times its height. | 9, 11, 14
@bold{Glaser} | By gaze and apparent height, every ray of the bell lens of strength @code{q} is a ray of the uniform lens of stiffness 1 + @code{q}. | 12, 13
@bold{Area} | No column of gaps and lenses changes the area a beam covers on the chart. | 15
@bold{Scherzer} | The aberrations of a round lens are sums of squares. They cannot be zero and cannot be negative. | 19, 20
@bold{The Round Test} | An element is round when turning the ray and then applying it equals applying it and then turning. | 23
@bold{Empty Space} | In empty space a static potential has no Laplacian: its second slope one way is minus its second slope the other. | 24
@bold{The Push} | A thin element keeps the height. It lowers the slope by its strength times the slopes of its potential. | 24
@bold{Two Wrongs} | A thin hexapole, a telescope of magnification minus one, and the same hexapole again, undo each other exactly. | 25
@bold{The Kick of a Kick} | A hexapole with length does not cancel. What survives is round, cubic, and pushes away from the axis. | 26
@bold{The Stretched Beam} | An octupole alone has no round part. On a beam stretched by quadrupoles it has one, of the sign the designer chooses. | 27
@bold{The Budget} | A correction is worth what the corrected term was worth in the sum. | 28
}

@heading{Proved, not only tested}

Each of these is a @code{check-expect} in the book in which nothing was chosen, so it holds for every number.

@grid{
Claim | For every | Chapter
A thin lens of power @code{p} brings level rays to the axis at 1/@code{p} | height, power | 1
@code{image-distance} is where the image is | power, distance, slope | 2
The Law of Two Rays | gap, lens, gap; two rays; a scale | 4
Following columns multiplies determinants | two tables of four numbers | 6
A column of five parts has determinant 1 | three gaps, two powers | 6
@code{(/ (sin (* k z)) k)} is the axial ray of a uniform lens | pace, place | 9
@code{glaser-h} is the axial ray of Glaser's lens | strength, object, place | 13
@code{h-exact} is that ray for strength 3 | place | 13
The slope of the gaze is the bell | place | 14
A gap, a lens and a gap keep the area of a square | gap, power, gap | 15
Hamilton's recipe gives the lens law | stiffness function, state | 17
A Hamiltonian that does not mention @code{z} is conserved | stiffness, state | 17
}

@heading{Numbers worth knowing by heart}

All for the Glaser lens of strength 3, with its object 4 half-widths before its centre. Each is a theorem in the proof corpus, and a passing test in this book.

@grid{
Quantity | Exactly | About | Tested in
image plane | 1/4 | .25 | 11, 13
magnification | −1/4 | −.25 | 11, 13
slope of the axial ray at the image | −4 | −4 | 11
turn of the image | √3 · π/2 | 2.7207 (156°) | 14
spherical aberration, at the object | 102/5 + 867π/32 | 105.5175 | 19
chromatic aberration, at the object | 51π/8 | 20.0277 | 20
}

@heading{The program}

The book is its own program. Every chapter in @code{book/} begins @code{#lang little-opticist/book}: open one in DrRacket, for example @code{13-glaser-in-disguise.scrbl}, and press Run. You have everything the book has built up to there, that chapter's tests are run, and every interaction it prints is checked against the prompt. The same file is the page: @code{raco scribble} prints it, and this book is what it printed. The folder @code{code/} holds the same programs with the prose taken out, one file per chapter. To run the whole book at once, type @code{raco test book} in a terminal.

In order of appearance:

@grid{
Chapter | Data definitions | Functions
1 | Ray | @code{make-ray}, @code{ray-x}, @code{ray-s}, @code{drift}, @code{kick}
2 |  | @code{toy}, @code{image-distance}
3 | Module, ModuleStack | @code{make-gap}, @code{make-thin}, @code{through}, @code{trace-ray}, @code{stack-length}
4 |  | @code{G}, @code{H}
5 | Transfer | @code{make-transfer}, @code{stack->transfer}, @code{apply-transfer}, @code{image?}, @code{magnification}
6 |  | @code{then}
7 |  | @code{slice-lens}
8 |  | @code{wave}
9 |  | @code{slope-near}, @code{h-uniform}
10 | State, Law | @code{lens-law}, @code{euler-step}, @code{flow}, @code{euler}, @code{rk4-step}, @code{runge-kutta}, @code{swing}, @code{uniform-law}
11 |  | @code{bell}, @code{bell-kk}, @code{glaser-law}, @code{glaser-ray}, @code{h-traced}, @code{g-traced}, @code{find-zero}
12 |  | @code{gaze}, @code{swept}, @code{apparent}, @code{watched}
13 | MaybeNumber | @code{pace}, @code{glaser-h}, @code{glaser-image}, @code{glaser-mag}, @code{h-exact}, @code{strength-for}
14 |  | @code{integrate}, @code{turn-traced}, @code{glaser-turn}
15 | Beam | @code{trace-beam}, @code{cross}, @code{area}
16 | Module.v2, MaybeRay | @code{make-stop}, @code{through.v2}, @code{trace-ray.v2}, @code{transmit}, @code{fan}, @code{acceptance}
17 | Hamiltonian | @code{lens-H}, @code{hamiltonian->law}
18 |  | @code{true-H}, @code{bell-off}, @code{landing}
19 |  | @code{cs-by-ray}, @code{cs-by-rays}, @code{cs-law}, @code{cs-by-integral}, @code{cs-at-image}
20 |  | @code{detuned}, @code{off-colour}, @code{cc-law}, @code{cc-by-integral}
21 | Source, Objective, Optics, Blur | @code{volts->momentum}, @code{wavelength}, @code{peak-field}, @code{momentum-spread}, @code{objective->optics}, @code{probe}, @code{blur-total}, @code{best-angle}
22 |  | @code{glaser-cs-far}
23 | Across, a Ray in two directions | @code{ray2}, @code{quarter}, @code{turn}
24 | Potential | @code{bowl}, @code{push}, @code{laplacian}, @code{round4}, @code{w-power}, @code{pole}
25 |  | @code{flip}, @code{spoiled}, @code{ring}, @code{unit-telescope}
26 |  | @code{thick}, @code{corrector}, @code{corrector-c}, @code{objective}, @code{k-for}, @code{lands}, @code{widest}, @code{shifted}
27 |  | @code{ring-mean}, @code{iso}, @code{stretched}
28 | Row | @code{corrected}, @code{best-probe}, @code{row-budget}, @code{row-corrected}, @code{row-at}
interludes |  | @code{Y}; @code{cells}, @code{forever}, @code{half-corner-sum}; @code{column}
}

From @code{sicm} itself the book uses: @code{up}, @code{ref}, @code{matrix-by-rows}, @code{matrix-ref}, @code{determinant}, @code{D}, @code{partial}, @code{literal-function}, @code{state-advancer}, @code{definite-integral}, and @code{Hamiltonian->state-derivative}. From the language itself: @code{check-expect}, @code{check-within}, @code{follows}, @code{pi}, @code{compile-law} and @code{formula-size}.
