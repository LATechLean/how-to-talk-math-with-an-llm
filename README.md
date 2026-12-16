# How to Talk Math with an LLM

This repository contains the slides and the supporting Lean files for a talk that introduces the Lean theorem prover to undergraduate mathematics majors.
The talk argues that a proof written in Lean can be trusted no matter who or what wrote it, because Lean checks every step, and that reading and writing Lean is therefore the way to do mathematics with a language model.

The slides are written in Lean using [verso-slides](https://github.com/leanprover/verso-slides), which produces a [`reveal.js`](https://revealjs.com) presentation.
Every piece of Lean code on the slides is checked when the slides are built.

## Contents

- `Slides.lean` contains the slides and the speaker notes.
- `Main.lean` sets the theme and the slide size, and it generates the presentation.
- `latech.css` sets the colors and the fonts, which follow the white PowerPoint template from University Communications, and it is read each time the slides are generated.
- `Demo.lean` contains the proofs that I type live during the talk.
- `Exercises.lean` contains four theorems for the audience to prove.
- `Solutions.lean` contains proofs of the exercises.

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

## The Demo

Open `Demo.lean` in VS Code with the Lean extension installed.
The file has three parts.

1. A proof that the sum of two even numbers is even.
2. The same proof with a mistake in it, which is commented out, so that the audience can see what Lean reports when a step is wrong.
3. A proof by induction that the sum of the first `n` odd numbers is `n ^ 2`.

## The Exercises

The audience works in a browser at [live.lean-lang.org](https://live.lean-lang.org), so nothing needs to be installed.
Paste in the contents of `Exercises.lean` and replace each `sorry` with a proof.
The tactics from the demo are sufficient, namely `obtain`, `exists`, `rw`, `omega`, `induction`, and `grind`.
