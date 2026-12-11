module

public import VersoSlides
public meta import Slides.Incremental

open VersoSlides

set_option verso.code.warnLineLength 80

#doc (Slides) "How to Talk Math with an LLM" =>

# How to Talk Math with an LLM

Blake Farman

Louisiana Tech University

:::notes
Start with the next slide quickly.
The title is explained by the end of the talk, not at the beginning.
:::

# Is This Proof Correct?

*Claim.* The sum of two even numbers is even.

*Proof.* Let $`m` and $`n` be even numbers.
Then $`m = 2k` and $`n = 2k` for some integer $`k`.
Therefore $`m + n = 2k + 2k = 2(2k)`, which is twice an integer, and so $`m + n` is even.

:::fragment
The proof uses the same $`k` for both numbers, so it only shows that $`m + m` is even.
:::

:::notes
Give the room a full minute before revealing the last line.
I wrote this proof for the talk.
:::

# Fluent Is Not the Same as Correct

:::fragment
A language model will write a proof of nearly anything that you ask for.
:::

:::fragment
The proof will read well whether or not it is correct.
:::

:::fragment
Checking every line by hand is slow, and it is the part that nobody wants to do.
:::

:::fragment
*Who checks the proof?*
:::

# Lean

Lean is a programming language in which a proof is a program, and the computer checks every step.

```lean -stretch
example : 2 + 2 = 4 := by decide
```

```lean +error -stretch (name := twoTwoFive)
example : 2 + 2 = 5 := by decide
```

Lean accepts the first and refuses the second.
Every piece of Lean in these slides was checked when the slides were built.

:::notes
Click on `decide` in the second example to show the error.
The point is only that Lean says no.
:::

# Live

Let us prove the claim from the second slide, and this time let Lean check it.

:::notes
Switch to VS Code and open `Demo.lean`.
1. Type the definition of `IsEven` and read it aloud.
2. State `isEven_add` and stop on the goal display before typing any tactic.
3. `obtain`, `obtain`, `exists`, `rw`, `omega`, pausing on the goal after each one.
4. Change the witness to `2 * a` and show the unsolved goal.
5. If there is time, do `sumOdd_eq` by induction.
:::

# The Same Proof, One Step at a Time

```lean -stretch -panel
def IsEven (n : Nat) : Prop := ∃ k, n = 2 * k
```

```lean
theorem isEven_add {m n : Nat}
    (hm : IsEven m) (hn : IsEven n) :
    IsEven (m + n) := by
-- !fragment
  obtain ⟨k₁, hm⟩ := hm
-- ^ !click
-- !fragment
  obtain ⟨k₂, hn⟩ := hn
-- ^ !click
-- !fragment
  exists k₁ + k₂
-- ^ !click
-- !fragment
  rw [hm,
--    ^ !click
    hn,
--  ^ !click
    Nat.mul_add]
--  ^ !click
```

:::notes
Each advance reveals one line and then its goal.
The two numbers get two different witnesses, `a` and `b`, 
because Lean will not let me reuse a name by accident.
:::

# Lean Does Not Accept a Wrong Step

This is the mistake from the second slide, written in Lean.

```lean +error (name := sameWitness)
theorem isEven_add_wrong {m n : Nat}
    (hm : IsEven m) (hn : IsEven n) :
  IsEven (m + n) := by
    obtain ⟨k, hm⟩ := hm
    obtain ⟨k, hn⟩ := hn
    -- ^ !click
    --  !fragment
    exists 2*k
    -- ^ !click
    -- !fragment
    rw [hm, hn]
    -- ^ !click
    -- !fragment
    omega
    -- ^ !click
```

:::notes
Click on the theorem name or on `by` to show the unsolved goal.
The goal that remains is `2 * a + 2 * b = 2 * (2 * a)`, which is false unless `a = b`.
:::

# Now Ask the Model for Lean

If the model writes its proof in Lean, then I do not have to trust the model.

:::incremental
1. I state the theorem in Lean.
2. The model writes a proof.
3. Lean checks the proof.
4. If Lean objects, the error message goes back to the model, and it tries again.
:::

:::fragment
The model can be wrong as often as it likes, because a wrong proof never gets through.
:::

# A Question

Suppose I want to prove the sum of the first $`n` odd integers is $`n^2`.
The first step is to translate the question into lean.

# The Object
I start with a function that computes the sum of the first $`n` odd integers.

:::fragment
```lean -stretch -panel
def sumOdd : Nat → Nat
-- !fragment
  | 0 => 0
-- !fragment
  | n + 1 => sumOdd n + (2 * n + 1)
```
:::

# The Statement

The next step is to write a statement about the sum the model can try to verify.

:::fragment
```lean -stretch -panel -keep
theorem sumOdd_eq (n : Nat) : sumOdd n = n^2 := sorry
```
:::

# The Model's First Attempt

```lean +error (name := sumOddAttempt) -keep
theorem sumOdd_eq (n : Nat) : sumOdd n = n ^ 2 := by
-- !fragment
  induction n with
--            ^ !click
-- !fragment
  | zero => rfl
--          ^ !click
-- !fragment
  | succ k ih =>
    simp [sumOdd, 
--        ^ !click
  ih]
-- ^ !click
```

:::fragment
Lean objects: `k ^ 2 + (2 * k + 1) = (k + 1) ^ 2` is still unproved.
:::

:::fragment
I send Lean's message back to the model.
:::

:::notes
This attempt is an illustration that I prepared, and it is not a transcript.
Click on `=>` after `succ k ih` to show Lean's own error message in the panel.
If I want a real exchange, I can run one live in VS Code and keep this slide as the backup.
:::

# The Model Tries Again

The model reads the error and replies:

```lean
theorem sumOdd_eq (n : Nat) :
    sumOdd n = n ^ 2 := by
  induction n with
  | zero => rfl
  | succ k ih =>
    rw [sumOdd, ih]
    grind
--   ^ !click
```

:::fragment
Lean accepts this proof, and I did not have to read it to know that it is correct.
:::

# This Is Already Happening

:::fragment
On November 20, 2026, Levent Alpöge released a proof of the Riemann Hypothesis in the form of 
17 million lines of Lean.
:::

:::fragment
On the following day, the Lean FRO and the Mathlib Initiative certified that the proof is correct.
:::

:::fragment
Nobody can read 17 million lines in a day, but Lean can check them.
:::

:::notes
Press reports say that the proof was written with the assistance of a language model (Claude), 
and that Alpöge has said he does not fully understand parts of it.
I should confirm this from his own note before saying it.
If it is confirmed, it is the strongest example in the talk, 
because the trust comes entirely from Lean.
:::

# Olympiad Problems

:::fragment
In 2024, AlphaProof, which writes its proofs in Lean, and AlphaGeometry 2 together solved four of 
the six problems of the International Mathematical Olympiad, which was the standard of a
silver medal.
:::

:::fragment
In 2025, the teams behind Aristotle and Seed-Prover each reported Lean proofs of five of the 
six problems.
:::

:::notes
The 2024 result is from Google DeepMind, with 28 of 42 points.
The 2025 results are reported by Harmonic and by ByteDance themselves.
ByteDance's official score during the event was 30 points, a silver, 
and the fifth proof came afterwards.
:::

# Mathematicians Use It Too

:::fragment
In 2020, Peter Scholze asked for a machine check of one of his own theorems, 
and it was completed in Lean in 2022.
:::

:::fragment
In 2023, Terence Tao and his collaborators checked their proof of the polynomial Freiman-Ruzsa 
conjecture in Lean in about three weeks.
:::

# The Library

Lean's mathematical library, Mathlib, already contains much of what you will see as an 
undergraduate.

```code lean
Nat.exists_infinite_primes (n : ℕ) :
    ∃ p, n ≤ p ∧ Nat.Prime p

irrational_sqrt_two : Irrational √2

Subgroup.card_subgroup_dvd_card (s : Subgroup α) :
    Nat.card s ∣ Nat.card α
```

:::notes
The three statements are the infinitude of primes, the irrationality of the square root of 2, 
and Lagrange's theorem.
:::

# What Is Left for You

Lean checks that a proof proves the statement.
It cannot check that the statement is the one that you meant.

```lean
theorem no_largest :
    ∀ n : Nat, ∃ m, n < m := by
  intro n
  exists n + 1
  omega

theorem not_a_largest :
    ¬ ∃ m : Nat, ∀ n, n < m := by
  intro ⟨m, h⟩
  have := h m
  omega
```

:::notes
The two statements differ only in the order of the quantifiers.
Lean proves the first and refutes the second.
It has no way to know which one I intended to ask about.
:::

# Reading the Statement Is Your Job

:::fragment
The first ground for certifying the proof of the Riemann Hypothesis was that experts had read the 
formal statement and agreed that it says what it should.
:::

:::fragment
A model can write the proof, and Lean can check the proof, but a person has to decide what is worth 
proving and state it correctly.
:::

:::fragment
To talk math with an LLM, you need to be able to read and write Lean.
:::

# Your Turn

Four stations, four theorems.
Open `live.lean-lang.org`, paste in the exercises, and replace each `sorry` with a proof.

1. An even number times any number is even.
2. The sum of two odd numbers is even.
3. The square of an odd number is odd.
4. Twice the sum $`0 + 1 + \cdots + n` is $`n(n + 1)`.

The tactics from the demo are enough, namely `obtain`, `exists`, `rw`, `omega`, `induction`, and 
`grind`.

:::notes
The exercises are in `Exercises.lean` and the solutions are in `Solutions.lean`.
The file needs to be somewhere the desktops can reach.
Allow ten minutes and walk between the stations.
:::

# Where to Go from Here

* The Natural Number Game runs in a browser at `adam.math.hhu.de`.
* Math 490/587, Programming and Proving in Lean, starts from the beginning and assumes no experience
  with Lean.
* I work on formalizing mathematics in Lean, and I am glad to talk with anyone who wants to try it.

`bfarman@latech.edu`

# Thank You

:::fragment
Questions?
:::
