# How to Talk Math with an LLM

This repository contains the slides and the supporting Lean files for a talk that introduces the Lean theorem prover to undergraduate mathematics majors.
The talk argues that a proof written in Lean can be trusted no matter who or what wrote it, because Lean checks every step, and that reading and writing Lean is therefore the way to do mathematics with a language model.

The slides are written in Lean using [verso-slides](https://github.com/leanprover/verso-slides), which produces a [`reveal.js`](https://revealjs.com) presentation.
Every piece of Lean code on the slides is checked when the slides are built.

## Contents

- `Slides.lean` contains the slides and the speaker notes.
- `Slides/Incremental.lean` defines the `incremental` directive, which reveals the items of a list one at a time.
- `Main.lean` sets the theme and the slide size, and it generates the presentation.
- `latech.css` sets the colors and the fonts, which follow the white PowerPoint template from University Communications, and it is read each time the slides are generated.
- `Demo.lean` contains the Lean code from the talk, with comments, so that it can be stepped through after the talk.
- `Exercises.lean` contains four theorems to prove, which are not part of the talk.
- `Solutions.lean` contains proofs of the exercises.
- `latech-logo.png`, `fct.svg`, `zeta.svg`, and `rh.svg` are the images on the slides.

None of these files depends on Mathlib.

## Building

The project uses the version of Lean named in `lean-toolchain`, which [elan](https://github.com/leanprover/elan) installs automatically.
To build the slides, run the following command.

```
lake exe generate-slides
```

The output is written to the `_slides/` directory, which is not tracked by git.

## Viewing

The presentation must be served over HTTP.

```
python3 -m http.server -d _slides
```

The slides are then available at `http://localhost:8000`.
Press `S` to open the speaker view, which displays the notes for each slide.
On a slide with Lean code, clicking on a part of the code displays its type or the current goal in the panel on the right.

## Stepping Through the Code

Since `Demo.lean` imports nothing, its contents can be pasted into [live.lean-lang.org](https://live.lean-lang.org), so nothing needs to be installed.
Alternatively, install VS Code and the Lean 4 extension, open this folder with File > Open Folder, and then open `Demo.lean`.
In that case, the Lean extension uses the version of Lean named in `lean-toolchain`.
Moreover, the first time a file is opened, Lake downloads `verso-slides` and its dependencies, even though `Demo.lean` imports nothing, so the goal display does not appear until the download has finished.
The file follows the slides, and it has four parts.

1. A proof that the sum of two even numbers is even.
2. The same proof with the mistake from the second slide, which uses the same witness for both numbers, so that the reader can see what Lean reports when a step is wrong.
3. A proof of Fermat's Last Theorem that declares the theorem as an axiom and then cites it, together with `#print axioms`, which shows that the proof depends on that axiom.
4. A definition of the harmonic numbers with values in `Nat`, for which `/` rounds down, so that Lean accepts a proof that every harmonic number is at most 1, followed by the corrected definition with values in `Rat`.

Lean reports an error on the proof in the second part, which is intended.

## The Exercises

The exercises are not part of the talk, and they are intended for anyone who wants to try writing proofs in Lean afterward.
They can be done in a browser at [live.lean-lang.org](https://live.lean-lang.org), so nothing needs to be installed.
Paste in the contents of `Exercises.lean` and replace each `sorry` with a proof.
The tactics `obtain`, `exists`, `rw`, `omega`, `induction`, and `grind` are sufficient.
