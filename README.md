# How to Talk Math with an LLM

This repository contains the slides for a talk, given on December 16, 2026, that introduces the Lean theorem prover to undergraduate mathematics majors, together with the Lean code from the talk and a set of exercises.
The talk is concerned with how to trust a proof written by a language model.
In particular, Lean checks every step of a proof, so a proof that Lean accepts follows from what Lean has been allowed to assume, no matter who or what wrote it.
However, a person must still check what the proof assumes and whether the statement says what was intended.
For these reasons, the talk argues that doing mathematics with a language model requires the ability to read and write Lean.

The slides are written in Lean using [verso-slides](https://github.com/leanprover/verso-slides), which produces a [`reveal.js`](https://revealjs.com) presentation.
Every piece of Lean code on the slides is checked when the slides are built.

## Contents

- `Slides.lean` contains the slides and the speaker notes.
- `Slides/Incremental.lean` defines the `incremental` directive, which reveals the items of a list one at a time.
- `Main.lean` sets the theme and the slide size, and it generates the presentation.
- `latech.css` sets the colors and the fonts.
- `Demo.lean` contains the Lean code from the talk.
- `Exercises.lean` contains four theorems to prove.
- `Solutions.lean` contains proofs of the exercises.
- `latech-logo.png`, `fct.svg`, `zeta.svg`, and `rh.svg` are the images on the slides.

## Building

The project uses the version of Lean named in `lean-toolchain`, which [elan](https://github.com/leanprover/elan) installs automatically.
To build the slides, run the following command.

```
lake exe generate-slides
```

The output is written to the `_slides/` directory.

## Viewing

The presentation must be served over HTTP.

```
python3 -m http.server -d _slides
```

The slides are then available at `http://localhost:8000`.
Press `S` to open the speaker view, which displays the notes for each slide.
On a slide with Lean code, clicking on a part of the code displays its type or the current goal in the panel on the right.

## Stepping Through the Code

Paste the contents of `Demo.lean` into [live.lean-lang.org](https://live.lean-lang.org) and move the cursor through the code to see the goal at each step.

## The Exercises

Paste the contents of `Exercises.lean` into [live.lean-lang.org](https://live.lean-lang.org) and replace each `sorry` with a proof.
The tactics `obtain`, `exists`, `rw`, `omega`, `induction`, and `grind` are sufficient.
