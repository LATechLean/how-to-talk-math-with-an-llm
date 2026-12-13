module

public import VersoSlides
public meta import Slides.Incremental

open VersoSlides

set_option verso.code.warnLineLength 80

#doc (Slides) "How to Talk Math with an LLM" =>

# How to Talk Math with an LLM

Blake Farman

Louisiana Tech University

December 16, 2026

:::notes
Start with the next slide quickly.
The title is explained by the end of the talk, not at the beginning.
:::

# Is This Proof Correct?

*Claim.* The sum of two even numbers is even.

:::fragment 
*Proof.* Let $`m` and $`n` be even numbers.
:::
:::fragment
Then $`m = 2k` and $`n = 2k` for some integer $`k`.
:::
:::fragment
Therefore $`m + n = 2k + 2k = 2(2k)`, which is twice an integer, and so $`m + n` is even.
:::

:::fragment
The proof uses the same $`k` for both numbers, so it only shows that $`m + m` is even.
:::

:::notes
*State:* this is a proof given by an LLM.
*Pause:* after therefore and give the room time to think before revealing the last line.
:::

# Confident Is Not the Same as Correct

:::incremental
* A language model will write a proof of nearly anything that you ask for.
* The proof will read well whether or not it is correct.
* Checking every line by hand can be difficult.
* So, how can we be confident the response is correct without too much work?
:::

# Proof Assistants

:::incremental
* A *proof assistant* (or *interactive theorem prover*) is a system in which a person writes
definitions, statements, and proofs in a formal language, and a program checks mechanically that
each proof establishes its statement.
* The "assistant" part refers to the help it gives while the proof is being written, such as
displaying the current goal and filling in routine steps with automation, as opposed to an
automated prover that searches for the whole proof by itself.
:::

# Formalization

:::incremental
* The process of writing definitions, theorems, and proofs using a proof assistant is
called *formalization*.
* Mathematicians have been formalizing proofs for decades, and one of the first well-known
formalizations is that of the four color theorem, which Georges Gonthier completed in the Coq 
proof assistant in 2005.
:::

:::fragment
{image "fct.svg" (width := "300px")}[A map of the United States colored with four colors]
:::

:::notes
* The four color theorem states that every map can be colored with at most four colors so that no
two regions sharing a border have the same color.
* Appel and Haken proved it in 1976 with the help of a computer, and many mathematicians were
reluctant to trust a proof that nobody could check by hand.
* The formalization is what settled the matter, which is the same question as 
"Who checks the proof?"
:::
# Lean

:::incremental
* Lean is a proof assistant that was also designed to be a practical, general-purpose programming
language, and the tools for writing proofs in Lean are themselves Lean programs.
* It is open source and is developed principally by Leonardo de Moura, who released the first
version in 2013.
* These slides are themselves a Lean program, and as a result every piece of Lean in them was
checked when the slides were built.
:::

:::notes
The part of Lean that has to be trusted is a small kernel, and every proof must pass through it,
whether a person or a language model wrote the proof.
:::

# Mathlib

:::incremental
* Mathlib is Lean's mathematical library, which is a community effort to build a single, unified
library of formalized mathematics.
* As of this writing, it contains about 143,000 definitions and 299,000 theorems, written by more
than 770 contributors, and this includes much of what you will see as an undergraduate.
:::

:::fragment
```code lean
Nat.exists_infinite_primes (n : ℕ) : ∃ p, n ≤ p ∧ Nat.Prime p

irrational_sqrt_two : Irrational √2

Subgroup.card_subgroup_dvd_card (s : Subgroup α) : Nat.card s ∣ Nat.card α
```
:::

:::notes
The counts are from mathlib.org at the time of writing.
The three statements are the infinitude of primes, the irrationality of the square root of 2,
and Lagrange's theorem.
A proof in Lean may cite anything in Mathlib, in the same way that a proof on paper cites a textbook.
:::

# A First Formalization
Let's start by formalizing the statement that opened this talk: the sum of two even integers is even.
:::fragment
```lean -stretch -panel -keep
def IsEven (n : Nat) : Prop := ∃ k, n = 2 * k
-- !fragment
set_option linter.unusedVariables false
theorem isEven_add {m n : Nat} (hm : IsEven m) (hn : IsEven n) :
    IsEven (m + n) :=
  sorry
```
:::

:::notes
*First:* We need to formalize what it means to be an even number.
*Second:* We need to formalize the statement
The `sorry` is a promise to supply the proof, and the live demo keeps that promise.
:::

# Writing The Proof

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
set_option linter.unusedVariables false
theorem isEven_add_wrong {m n : Nat} (hm : IsEven m) (hn : IsEven n) :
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
```
:::fragment
Lean objects, because the goal that remains is false unless the two witnesses are equal.
:::

:::notes
Click on the theorem name or on `by` to show the unsolved goal.
The goal that remains is `2 * a + 2 * b = 2 * (2 * a)`, which is false unless `a = b`.
:::

# Now Ask the Model for Lean

If the model writes its proof in Lean, then we do not have to trust the model.

:::incremental
1. State the question in Lean.
2. Ask the LLM to write a proof.
3. Use Lean to check the proof.
4. If Lean objects, the error message goes back to the LLM, and it tries again.
:::

:::fragment
The model can be wrong as often as it likes, because a wrong proof never gets through.
:::

# A Toy Example

Suppose I want help from an LLM to prove the statement $$`s(n) := ∑_{i=0}^{n-1} (2i + 1) = n^2.`
The first step is to translate the question into lean.

# The Object
:::fragment
In Lean, we must distinguish *data* from *proof*.
:::

:::fragment
As a result, before we can state that the sum of the first $`n` odd integers is $`n^2`, 
we must define the data the statement references first.
:::

:::fragment
```lean -stretch -panel
def sumOdd : Nat → Nat
-- !fragment
  | 0 => 0
-- !fragment
  | n + 1 => sumOdd n + (2 * n + 1)
```
:::

:::notes
- For mathematicians, data typically means definition.
- Strictly speaking, a theorem is a statement about data together with a proof that the statement
 is true.
- The notation `sumOdd : Nat → Nat` tells us that `sumOdd` is a natural-number-valued function of a 
natural number (in Lean: 0, 1, 2, 3, ...).
- The sum is computed recursively, which is to say if we know the value, `s(n)`, then 
`s(n+1) = s(n) + (2n+1)`.
- Note `sumOdd 0` is the empty sum, which we have defined to be `0`.
:::

# The Statement

Once we have the data, we can write a statement about it.

:::fragment
```lean -stretch -panel -keep
theorem sumOdd_eq (n : Nat) : sumOdd n = n^2 := sorry
```
:::

:::notes
- The particular statement we want is that the sum of the first `n` odd integers is `n^2`.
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
  | succ k ih => simp [sumOdd, ih]
--                               ^ !click
```

:::fragment
Lean objects because the goal $`k ^ 2 + (2 * k + 1) = (k + 1) ^ 2` is still unproved.
:::

:::notes
- The model recognizes that `sumOdd` is defined recursively, so it utilizes a proof by induction.
- The base case is trivially true because we defined `sumOdd 0` to be `0` and `0^2 = 0`.
The tactic `rfl` (reflexivity) provides the proofs of `0^2 = 0` and `0 = 0`.
- The hard part is the induction step: if `sumOdd n = n^2`, then `sumodd (n+1) = (n+1)^2`.
- This is where an LLM typically stumbles. It believes the simplifier, `simp`, can clean up the 
goal as long as it has the definition of `sumOdd` and the induction hypothesis, `ih`.
- Unfortunately, the simplifier can only do so much here, and leaves a goal.
:::

# The Model's Second Attempt

The model reads the error and replies:

```lean
theorem sumOdd_eq (n : Nat) :
    sumOdd n = n ^ 2 := by
  induction n with
  | zero => rfl
  | succ k ih =>
    simp [sumOdd, ih]
    grind
--   ^ !click
```

:::fragment
Lean accepts this proof, so we know the statement is true.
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
