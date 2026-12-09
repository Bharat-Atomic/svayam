# svayam

![svayam logo](./tree.png)

The evaluator, which determines the meaning of expressions in a programming language, is just another program. - SICP (Ch4)

Free ~and Open Source~ OPTICS Simulators:

- Schottky FEG/Cold-field/Carbon-nanotubes/Tungsten-filament
- Column simulator - 2d, 3d, electrostatic + magnetic
  - only magnetic + electrostatic
- monte carlo (at the gun), monte carlo (at the sample) (todo, scattering)
- detector simulator (todo)
- simple UI (2htdp/image, 2htdp/universe)

Web development plans for this repo: 

An open source git/http server implementation 

Desires:
- To start with, I only want to maintain a single repo (aka a monorepo) rather than a collection of repos spread across the org. (See 1.)
  - I also want it to be a fully self-hosted server, a simple HTTP server on a secure OS like sel4
- I want to be able to manage contributions (especially to the `main` branch) - 
- I want to be able to write security policies in a reliable way for this system (proofs)

1. I want to be able to run my CI for my sites and host the sites, and have a set of rules allowing me to make changes (such as approving or disapproving patches)
   I should be able to 'spawn' new machines over the local or remote network with varying security policies (what kind of contracts do these spawned machines have amongst each other?)

Quick design of the language stack: 

- compiler: source to machine code correctness
- runtime: memory safety and defined execution semantics
- processor: ISA refinement
- sel4: insolation and capability enforcement
- networking: protocol correctness
- HTTP: correct req/res behavior
- patch parser: safe interpretation of untrusted patches
- git manager: git repository consistency and authorization
- deployment: only approved artifacts publisehd

- current dependencies
  - git remote
  - cloudflare (hosting)

- need to check out adam chlipala's work on ur/web
- check bluespec and sel4 work

- assets:
  - RISC-V boards (hifive) x 2

---

analysis:

- electron optics proofs (connect glazer with H-flow)
- cases to be verified against existing simulators then lean-check
  - size of lean proofs is too large, takes too long. optimize. 
- add flexibility
- optimal experiment design - bayesian formulation
- market analysis
- ml models (autodiff) 


- added LICENSE: free software - AGPL V3

---

![3 logo](./3.png)
