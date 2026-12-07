# SEM_Simulator_V1_Bhargava_Code

Atharva's REVIEW IN PROGRESS 

Run SEM_Simulator_V1.py to launch the GUI for the ray-trace simulation


- Download FEMM
  - I have `Finite Element Method Magnetics, Version 5.0.20261112 (build 1157)` installed on my mac
- let's init a [`uv`](https://docs.astral.sh/uv/) project here. I'm using `CPython 3.14.5`
- need to install packages now.


```sh
bhargava v0.1.0 ........................ 2,159       (Python)
├── matplotlib v3.11.2 ............... 229,129       (Py 163k · C++ 64k · Obj-C 2k)
│   ├── contourpy v1.4.0 .............. 14,460       (Py 8k · C++ 6k)
│   │   └── numpy v2.5.5 ................ (see below)
│   ├── cycler v0.12.1 ................... 257       (Py)
│   ├── fonttools v4.69.1 ............ 174,614       (Py)
│   ├── kiwisolver v1.5.1 .............. 8,534       (C++ 7k · Py 1k)
│   ├── numpy v2.5.5 .................... (see below)
│   ├── packaging v26.4 ................ 28,627       (Py)
│   ├── pillow v13.0.0 ................. 93,912       (Py 54k · C 40k)
│   ├── pyparsing v3.3.3 ............... 28,075       (Py 26k)
│   └── python-dateutil v4.0.0 ......... 16,410       (Py)
│       └── tzdata v2026.6 ................. 89       (Py; the rest is timezone data)
├── numpy v2.5.5 ..................... 915,983       (Py 291k · Asm 234k · C 177k · C/C++ hdr 149k · C++ 52k)
├── pyfemm v0.1.3 ...................... 1,492       (Py)
│   ├── matplotlib (*)
│   ├── pywin32 v312 ...................... n/a       (Windows only, no source release on PyPI)
│   └── six v1.17.0 .................... 1,543       (Py)
├── pyqt5 v5.15.11 ................... 121,064       (Py 96k · C++ 22k)
│   ├── pyqt5-qt5 v5.15.19 ................ n/a       (prebuilt Qt binaries, no source release on PyPI)
│   └── pyqt5-sip v12.20.1 ............ 12,261       (C)
└── scipy v1.18.1 .................... 911,896       (Py 325k · C/C++ hdr 284k · C 156k · C++ 115k · Cython 21k)
    └── numpy (*)
```

millions of lines of code.

- the main 3rd party piece of this is platform dependent
  - new multi-platform version of femm needs to be ported as the interface to the solver.
  - femm 5 is already out, which has cross-platform bindings. julia will be a lifesaver. 
  - femm has been embedding lua in it. Oh, it's to drive the GUI server >_<
    - okay, a headless version of qt is available so we can - they have literally written a "language" to interact with their GUI
      - "Internally the launcher runs the bundled interpreter with a small preamble prepended" p3.
      - wow, for each run you have to create a new port
      - "for  scripting backwards compatibility"
      - ... can't I just treat it as a simple batch program? Pursuing this. 
  - stack: python <-> julia or lua
- uv is integrated. imports had to be reordered to not complain.
- the existing designs now compile. there are some missing designs here. 



