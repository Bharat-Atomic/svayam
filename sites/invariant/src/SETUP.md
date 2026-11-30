# Setting up *The Little Opticist*

The book is read with DrRacket open beside it. This page takes a computer with nothing installed to the point where the book's first program runs. The steps are the same on Windows, macOS and Linux; where they differ, the difference is stated.

You need about fifteen minutes, an internet connection for steps 1 and 4, and one download:

**[the-little-opticist.zip](the-little-opticist.zip)**

| In the zip | What it is |
|---|---|
| `the-little-opticist.pdf` | The book. |
| `little-opticist.zip` | The book's language, as a Racket package. Leave it zipped. |
| `book/` | Every chapter, as a Scribble file that is both the page and its program. |
| `code/` | The same programs with the prose taken out. |
| `SETUP.md` | This page. |

## 1. Install Racket

Download Racket from <https://download.racket-lang.org>. Take the regular distribution, which includes DrRacket. Do not take "Minimal Racket".

The book was tested with **Racket 9.3**. Use that version or a newer one.

- **Windows.** Run the installer and accept its defaults.
- **macOS.** Choose Apple Silicon or Intel to match your Mac. Open the disk image and drag the Racket folder into Applications.
- **Linux.** Take the `.sh` installer from the same page and run it with `sh`. The Racket in your distribution's package manager may be years old.

## 2. Unpack the download

Unzip `the-little-opticist.zip` and put the folder `the-little-opticist` where you keep your work.

- **Windows.** Right-click the zip and choose *Extract All*. Double-clicking only looks inside it, and DrRacket cannot open files from there.
- Leave `little-opticist.zip`, inside the folder, as it is. DrRacket installs it zipped.

## 3. Start DrRacket and choose the language

Start DrRacket. Open *Language → Choose Language…*, select **The Racket Language**, and press OK. The bottom-left corner of the window now reads *Determine language from source*.

You do this once. From now on the first line of each file says which language it is written in.

## 4. Install `sicm`

The book's language is built on `sicm`, a Racket port of the tools of *Structure and Interpretation of Classical Mechanics*.

Open *File → Install Package…*. Paste this into the *Package Source* box, all of it, as one line:

```text
https://github.com/bdeket/rktsicm.git?path=rktsicm#ff240c26b1d48f866f96f5626d1a9ed266c7dd8b
```

Press **Install** and wait until the output stops and the button reads **Close**. It takes under a minute. The long code at the end of the address names the exact version the book was tested against.

## 5. Install the book's language

Open *File → Install Package…* again. Press **Browse…**, choose the file `little-opticist.zip` in the folder you unpacked, and press **Install**. This takes a few seconds.

## 6. Raise the memory limit

DrRacket gives a program 128 megabytes unless told otherwise, and `sicm` alone needs about that much.

Open *Racket → Limit Memory…*, choose **Unlimited**, and press OK.

## 7. Run a first program

Open a new file (*File → New*) and type this into the upper window. Save it in your folder as `first.rkt`.

```racket
#lang little-opticist
; double : Number -> Number
; twice a number
(check-expect (double 4) 8)
(define (double x) (* 2 x))

((D double) 'a)
((D sin) 'x)
```

Press **Run**. The first Run takes a few seconds while `sicm` loads. The lower window answers:

```text
2
(cos x)
All 1 tests passed!
```

Now type at the prompt in the lower window:

```text
> (double 'a)
(* 2 a)
```

A function that doubles numbers has doubled a symbol, and its derivative is 2. You are ready for Chapter 0.

## 8. Run a chapter

Every chapter of the book is a program, in two forms.

- `code/01-toys.rkt` is Chapter 1's program. Open it and press Run. Everything the book has defined up to the end of that chapter is now at the prompt, and the chapter's tests have run.
- `book/01-toys.scrbl` is the chapter itself, prose and all. Open it in DrRacket with *File → Open…* and press Run. It answers

  ```text
  All 13 tests passed!
  All 6 interactions agree with the page.
  ```

  The second line means that everything the page claims the prompt prints was put to the prompt and compared.

Two things to know:

- Each chapter's file begins by loading the one before it. Keep the files of a folder together, and keep their names.
- The first Run of a late chapter compiles all the earlier ones. Chapter 28 took 25 seconds on the test machine. Later Runs are quick.

To write your own programs, start a file with `#lang little-opticist`, as in step 7. Chapter 0 says what that line gives you.

## If something goes wrong

**"The program ran out of memory", or DrRacket stops the program during Run.**
Step 6 was missed. Set the limit to Unlimited and press Run again.

**`collection not found for module path: little-opticist/lang/reader`**
The book's language is not installed in this copy of Racket. Repeat step 5. If you have two versions of Racket, you installed it in the other one.

**`collection not found` for a path that mentions `sicm`**
Repeat step 4.

**Step 4 fails with a network error.**
The install fetches from `github.com`. Some school and office networks block it. Do step 4 once on a network that does not; the package stays installed.

**DrRacket says no language is chosen, or asks you to choose one.**
Step 3 was missed.

**A chapter complains that a name is not defined.**
A file is missing from its folder, or one was renamed. Unpack the zip again into a fresh folder.

## Without the menus

The same setup from a terminal. `raco` is installed with Racket:

- Windows: `C:\Program Files\Racket\raco.exe`
- macOS: `/Applications/Racket v9.3/bin/raco`
- Linux: `bin/raco` inside the folder the installer made

In the unpacked folder:

```bash
raco pkg install "https://github.com/bdeket/rktsicm.git?path=rktsicm#ff240c26b1d48f866f96f5626d1a9ed266c7dd8b"
```

```bash
raco pkg install little-opticist.zip
```

```bash
raco test code/01-toys.rkt
```

The memory limit of step 6 belongs to DrRacket and does not apply here.

## Updating and removing

To install a newer `little-opticist.zip`, remove the old one first: open *File → Package Manager…*, choose the *Currently Installed* tab, select `little-opticist`, and press **Remove**. Then repeat step 5.

To remove everything, remove `little-opticist` and `rktsicm` the same way, then uninstall Racket as you would any program.

## What was tested

These steps were run from an empty package setup with Racket 9.3 on macOS (Apple Silicon), using the terminal commands above. Windows and Linux use the same packages and the same files, but were not tested.
