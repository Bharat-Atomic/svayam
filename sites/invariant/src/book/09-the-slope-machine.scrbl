#lang little-opticist/book
@chapter[9]{The Slope Machine}

@lede{A function that eats a path and returns its slope. With it, a lens is one sentence.}

@frame{
In @Chapter[1] a ray was two numbers at one plane. Now think of the whole flight of one electron. For each @code{z} there is a height. What kind of thing is that?

@reply{
A function from Number to Number. The @emph{path} of the electron.
}}

@frame{
Here is the path of an electron that starts at height 1 and climbs steadily at slope 1/2, in empty space.

@scheme|{
; line : Number -> Number
; the height at z of a ray that leaves height 1
; at z = 0 with slope 1/2 and meets nothing
(check-expect (line 0) 1)
(check-expect (line 4) 3)
(define (line z) (+ 1 (* 1/2 z)))
}|

Suppose I hand you only the function @code{line}, and not its definition. Can you find its slope?

@reply{
Rise over run. Take two values of @code{z} a little apart, see how much the height changed, and divide by how far apart they were.
}}

@frame{
Do it between @code{z} = 7 and @code{z} = 8.

@reply{
@code{(line 8)} is 5 and @code{(line 7)} is 9/2. The rise is 1/2, the run is 1. A half.
}}

@frame{
Make it a function. It consumes a path and a run. What does it produce?

@reply{
The slope may be different at every @code{z}. So it produces a slope @emph{for each} @code{z}: another function.

@scheme|{
; slope-near :
;   [Number -> Number] Number -> [Number -> Number]
; the function that gives, at each z, the rise of
; f between z and z + run, over the run
(check-expect ((slope-near line 1) 7) 1/2)
(check-expect ((slope-near line 1/10) -100) 1/2)
(define (slope-near f run)
  (lambda (z)
    (/ (- (f (+ z run)) (f z))
       run)))
}|
}}

@frame{
A function that consumes a function and produces a function. Does that frighten you?

@reply{
No. @code{(slope-near line 1)} is a function; @code{((slope-near line 1) 7)} is a number. Two pairs of parentheses, one for each step.
}}

@frame{
For a straight line the run does not matter. Try a path that bends: @code{square}. What is its slope near 3?

@reply{
@repl|{
> ((slope-near square 1) 3)
7
> ((slope-near square 1/10) 3)
61/10
> ((slope-near square 1/100) 3)
601/100
> ((slope-near square 1/1000) 3)
6001/1000
}|

It depends on the run. 7, then 6.1, 6.01, 6.001.
}}

@frame{
Which of those is @emph{the} slope of @code{square} at 3?

@reply{
None of them. Each is the slope of a straight line drawn between two points on the curve. But as the two points close up, the answers close in on 6. I would say the slope @emph{at} 3 is 6: what the answers approach as the run shrinks to nothing.
}}

@frame{
Can you see why 6? Do not choose the run.

@reply{
@repl|{
> ((slope-near square 'run) 3)
(+ 6 run)
}|

Six plus the run. So with a run of 1/1000 it is 6.001, and with no run at all it would be 6.

But I cannot put in a run of zero. That would divide by zero.
}}

@frame{
You cannot. But you have a formula now, and in the formula you can see what happens. Do not choose the place either.

@reply{
@repl|{
> ((slope-near square 'run) 'z)
(+ run (* 2 z))
}|

Twice @code{z}, plus the run. When the run shrinks to nothing, twice @code{z} is left. The slope of @code{square} at any @code{z} is @code{2·z}.
}}

@frame{
Try the cube.

@reply{
@repl|{
> ((slope-near cube 'run) 'z)
(+ (expt run 2) (* 3 run z) (* 3 (expt z 2)))
}|

Three terms. Two of them have the run in them and will vanish with it. What is left is @code{3·z²}.
}}

@frame{
“Find the formula, then let the run vanish” is the first idea of the calculus. @code{sicm} has a function that does both steps. It is called @code{D}.

@reply{
@repl|{
> ((D square) 'z)
(* 2 z)
> ((D cube) 'z)
(* 3 (expt z 2))
> ((D line) 'z)
1/2
> ((D square) 3)
6
}|

No run anywhere. It gives the slope @emph{at} the place, exactly.
}}

@frame{
@code{D} consumes a function and produces its @emph{slope function}.

@scheme|{
(check-expect ((D line) 7) 1/2)
(check-expect ((D square) 3) 6)
(check-expect ((D square) 'z) (* 2 'z))
(check-expect ((D cube) 'z) (* 3 (square 'z)))
}|

Now a function you met yesterday. What is the slope of the sine?

@reply{
With @code{slope-near} first.

@repl|{
> ((slope-near sin .001) 0)
0.9999998333333416
> ((slope-near sin .001) 1)
0.5398814803603269
> (cos 1)
0.5403023058681398
}|

Near 0 the slope is nearly 1, which is right: H leaves the axis with slope 1. Near 1 it is close to @code{(cos 1)}. Is the slope function of the sine the cosine?
}}

@frame{
Ask @code{D}.

@reply{
@repl|{
> ((D sin) 'z)
(cos z)
> ((D cos) 'z)
(* -1 (sin z))
}|

The slope of @code{sin} is @code{cos}. The slope of @code{cos} is minus @code{sin}.

But I knew that already! In @Chapter[8], the bottom row of the table was the slopes: H had height @code{sin} and slope @code{cos}, and G had height @code{cos} and slope minus @code{sin}.
}}

@frame{
You measured it with a thousand slices. @code{D} knows it as a rule. How does @code{D} know?

@reply{
I cannot guess. For @code{square} I could see the run cancel. For @code{sin} there is nothing to cancel.
}}

@frame{
@code{D} does not measure anything. It carries a small book of rules, such as “the slope of @code{sin} is @code{cos}”, “the slope of a sum is the sum of the slopes”, and a rule for a function inside a function. It reads the program you hand it and applies the rules, piece by piece. It is an interpreter for your function that computes slopes instead of values.

@reply{
A function that reads my function as data. Like @code{trace-ray} reading a column.
}}

@frame{
Now we can say what a lens does in one sentence. Call the path @code{x} and its slope function @code{s}. That is: @code{s} is @code{(D x)}. In a gap, what is @code{(D s)}?

@reply{
In a gap the slope stays. A function that stays has slope 0. So @code{(D s)} is 0 everywhere.
}}

@frame{
In a thick lens of stiffness @code{kk}, look at one slice of length @code{dz}. By how much does the slope change across it?

@reply{
The slice kicks with power @code{dz·kk}, so the slope is lowered by @code{dz·kk} times the height.
}}

@frame{
Rise over run, for the slope.

@reply{
The rise of the slope is minus @code{dz·kk·x}. The run is @code{dz}. Divide: minus @code{kk·x}. And that does not depend on how thin the slice is, so it is what is left when @code{dz} vanishes.

@code{(D s)} is minus @code{kk} times @code{x}.
}}

@frame{
Put your two sentences together.

@reply{
@code{s} is @code{(D x)}. And @code{(D s)} is minus @code{kk} times @code{x}. So @code{(D (D x))} is minus @code{kk} times @code{x}.

The slope of the slope of the path is minus the stiffness times the path.
}}

@law["The Law of the Round Lens, first half."]{
Inside a lens, the slope of the slope of a ray is minus the stiffness times its height.
}

@frame{
Books write that as x″ = −k²·x and call it the @emph{paraxial ray equation}. It says everything @code{slice-lens} says, with no slices. Test it on the ray you know.

@reply{
With stiffness 1 the axial ray is the sine. So the slope of the slope of the sine must be minus the sine.

@repl|{
> ((D (D sin)) 'z)
(* -1 (sin z))
}|

@scheme|{
(check-expect ((D (D sin)) 'z) (- (sin 'z)))
(check-expect ((D (D cos)) 'z) (- (cos 'z)))
}|

Both rays of the uniform lens obey the sentence. Exactly, at every @code{z}.
}}

@frame{
And the lens of pace @code{k}, whose axial ray you guessed yesterday from one measurement?

@reply{
@code{(/ (sin (* k z)) k)}, with stiffness @code{k} squared. Let me leave @code{k} unchosen.

@scheme|{
; h-uniform : Number -> [Number -> Number]
; the axial ray of a uniform lens of pace k
(define (h-uniform k)
  (lambda (z) (/ (sin (* k z)) k)))

(check-expect
 (+ ((D (D (h-uniform 'k))) 'z)
    (* (square 'k) ((h-uniform 'k) 'z)))
 0)
(check-expect ((h-uniform 'k) 0) 0)
(check-expect ((D (h-uniform 'k)) 0) 1)
}|

The slope of the slope, plus the stiffness times the height, is zero. It starts on the axis. It starts with slope 1. For every pace.

Yesterday that formula was a guess checked at one point with a thousand slices. Today it is proved.
}}

@frame{
That is the difference between simulating and knowing, and you will feel it most in @Chapter[13].
}

@exercises{
@ex{9.1} Use @code{slope-near} with a symbolic run to find the slope function of @code{(lambda (z) (/ 1 z))}. What is left when the run vanishes? Compare with @code{D}.

@ex{9.2} What is @code{((D (D line)) 'z)}? Say why in terms of rays, without computing.

@ex{9.3} Design @code{g-uniform}, the field ray of a uniform lens of pace @code{k}, and prove with three symbolic @code{check-expect}s that it obeys the lens equation, starts at height 1, and starts level.

@ex{9.4} @emph{In your mind.} The slope function of a path is negative everywhere. What is the ray doing? The slope of the slope is negative everywhere. What can you say about the ray then?
}
