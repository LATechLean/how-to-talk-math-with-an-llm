module

public import VersoSlides
public meta import Slides.Incremental

open VersoSlides

set_option verso.code.warnLineLength 80

#doc (Slides) "How to Talk Math with an LLM" =>

# How to Talk Math with an LLM

Blake Farman

December 16, 2026

{image "latech-logo.png" (width := "380px")}[Louisiana Tech University]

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
* A language model will write a proof of nearly anything that you request.
* The proof will read well whether or not it is correct.
* Checking every line by hand can be difficult.
* So, how can we be confident the response is correct without too much work?
:::

# Proof Assistant/Interactive Theorem Prover

:::incremental
* A program that checks proofs written in a formal language.
* A person states a theorem and writes its proof one step at a time.
* After each step, the proof assistant displays what remains to be proved, and it accepts the
proof only when nothing remains.
:::

:::notes
* The step-by-step exchange is what "interactive" refers to, and the display of what remains is
the main way in which it "assists".
* Most proof assistants can also fill in routine steps with automation.
:::

# Formalization

:::incremental
* The translation of mathematics from ordinary language into the formal language of a proof
assistant.
* One of the first well-known formalizations is the four color theorem, completed in Coq in 2005.
:::

:::fragment
{image "fct.svg" (width := "300px")}[A map of the United States colored with four colors]
:::

:::notes
* The four color theorem states that every map can be colored with at most four colors so that no
two regions sharing a border have the same color.
* Appel and Haken proved it in 1976 with the help of a computer, and many mathematicians were
reluctant to trust a proof that nobody could check by hand.
* Georges Gonthier completed the formalization in the Coq proof assistant in 2005, and
mathematicians have been formalizing proofs for decades.
* The formalization is what settled the matter, which is the same question as 
"Who checks the proof?"
:::
# Lean
An open-source proof assistant built on *dependent type theory*.
:::incremental
* Every object has a *type* that records what kind of thing it is.
* A type may *depend* on an object.
* Statements are types, and a *proof* of a statement is an object of that type.
* To check a proof, Lean checks that the object has the type it claims to have, which is a 
mechanical task.
:::

:::notes
1. E.g. `3 : Nat` or a real-valued function of single real variable is of type `ℝ → ℝ`.
2. ∀ `n : Nat`, there is a type ℝⁿ of vectors of length n (type changes with `n`).
3. Lean was also designed to be a practical, general-purpose programming language, and the tools
for writing proofs in Lean are themselves Lean programs.
4. These slides are themselves a Lean program, so every piece of Lean in them was checked when the
slides were built.
:::

# Mathlib

:::incremental
* A single, unified library of formalized mathematics, built by the Lean community.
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

Mathematicians at companies such as Anthropic and OpenAI are working in this way now.

:::incremental
* They pose a problem to a language model, and the model searches for a proof.
* The model writes the proof in Lean, and Lean checks it.
* The results are new theorems in research mathematics, and many of them have been released this
year.
:::

:::notes
- In August 2026, Levent Alpöge and Ralph Furman of Anthropic posted a result on the zeros of the
Riemann zeta function with the comment "Proof discovered autonomously by Claude (Anthropic);
verified and communicated by the listed authors."
- On October 6, 2026, OpenAI released 748 mathematical manuscripts "produced by an unnamed internal
OpenAI model", and about 42% of the main results come with a formalization in Lean.
- OpenAI's own description warns that "some of the unformalized results could have issues", which
is the point of the talk, since the formalized results are the ones that can be trusted without
reading them.
:::

# The Riemann Hypothesis

:::fragment
On November 20, 2026, Levent Alpöge released a proof of the Riemann Hypothesis, which he found
while working with Claude, in the form of 17 million lines of Lean.
:::

:::fragment
On the following day, the Lean FRO and the Mathlib Initiative certified that both the statement
and the proof are correct.
:::

:::fragment
Nobody can read 17 million lines in a day, but Lean can check them.
:::

:::notes
- FRO stands for Focused Research Organization.
- Alpöge's note says that the method also gives the Generalized Riemann Hypothesis.
- On December 12, 2026, OpenAI released a proof of the Extended Riemann Hypothesis for Dedekind
zeta functions by a different method, with a 145-page account for human readers and a Lean
verification that has been independently confirmed.
- This is the strongest example in the talk, because the trust comes entirely from Lean.
:::

# What Is the Riemann Hypothesis?

```css
.reveal ul.rh-text { font-size: 0.7em; }
.reveal ul.rh-text li { margin-bottom: 0.6em; }
```

::::hstack
:::class "rh-text"
* For $`s > 1`, the zeta function is $`\zeta(s) = \sum_{n=1}^{\infty} \frac{1}{n^s}`,
so that $`\zeta(2) = \frac{\pi^2}{6}`.
* Euler showed that $`\zeta(s) = \prod_{p} \left(1 - p^{-s}\right)^{-1}`, which is a product
over the primes.
* Riemann extended $`\zeta` to complex numbers $`s` and asked where it is equal to zero.
* The Riemann Hypothesis states that, apart from the zeros at the negative even integers, every
zero of $`\zeta` has real part $`\frac{1}{2}`.
:::

:::attr (style := "flex: 0 0 auto; margin: 0 0 0 1em")
{image "zeta.svg" (height := "500px")}[The first six zeros of the zeta function on the line with real part one half]
:::
::::

:::notes
- The zeros matter because they control the error in the estimate for the number of primes up to a
given size, and the error is as small as possible exactly when the hypothesis is true.
- The picture shows the six zeros of smallest height, the first of which is at about 14.13.
- It was already known that the other zeros lie in the strip, and the hypothesis is that they all
lie on its centre line.
:::

# The Zeta Function on the Line

Along the line with real part $`\frac{1}{2}`, the size of $`\zeta` falls to zero at certain
heights, and these are the zeros.

{image "zeta-line.svg" (width := "1100px")}[The size of the zeta function along the line with real part one half, touching zero at six heights below 40]

:::notes
- The curve is $`|\zeta(\frac{1}{2} + it)|` for $`t` from 0 to 40.
- The six points where it touches zero are the six zeros in the previous picture.
- The hypothesis is that this line is the only place in the strip where $`\zeta` is zero.
:::

# Progress on the Riemann Hypothesis over Time
{image "rh.svg" (width := "1100px")}[The proportion of zeros proven to lie on the critical line, from 1859 to 2026]

# Correct Is Not the Same as Understood

:::incremental
* Alpöge writes that he is presenting the argument "before having mastered a massive neighbourhood
around its mathematics."
* Andrew Sutherland, who checked the proof independently, said that "there is much work to be done
to understand the mathematical details of the proof."
* As of December 2026, an account of the proof that a person can read has not been published.
:::

:::notes
- The title answers the earlier slide "Confident Is Not the Same as Correct".
- Lean settles whether the proof is correct, and it does not tell anyone why the theorem is true.
:::

# What Is Left for Us

People did three things in this story that the model and Lean did not do for them.

:::incremental
1. A person chose the problem and the direction. Alpöge had prepared for this problem since his
student days, and he writes "I guided us to the right situation."
2. People decided what the statement should say. The first ground for the certification is that
the statement "has been carefully vetted by experts in Lean and number theory."
3. People still have to understand it. Alpöge writes "I intend to do my best to understand and
impart understanding of this argument."
:::

:::notes
- Sutherland also said "to me this is a human triumph, and a day for celebration."
- Within five days, Luke Sernau and colleagues at Anthropic had released a version of the proof in
about 76,000 lines.
:::

# A Truly Marvelous Proof

```lean -panel -stretch
def FermatsLastTheorem : Prop :=
  ∀ a b c n : Nat, 0 < a → 0 < b → 0 < c → 2 < n → a ^ n + b ^ n ≠ c ^ n

-- Cuius rei demonstrationem mirabilem sane detexi.
-- Hanc marginis exiguitas non caperet.
axiom margin : FermatsLastTheorem

theorem fermat : FermatsLastTheorem := margin
```

:::fragment
Lean accepts this, because an axiom is a statement that Lean is told to assume without proof.
:::

:::fragment
However, Lean will report it when asked, and `#print axioms fermat` answers that the theorem
depends on the axiom `margin`.
:::

:::notes
- The comment is what Fermat wrote in the margin of his copy of Diophantus, which translates as
"I have discovered a truly marvelous proof of this, which this margin is too narrow to contain."
- The theorem was proved by Andrew Wiles in 1994.
- The statement here is correct, and the failure is in the proof, which assumes what it claims.
- The same check was made on the proof of the Riemann Hypothesis, and Michael Rubinstein reports
that its theorems "depend only on Lean's three standard axioms."
:::

# Is This the Theorem I Asked For?

A model returns the following about the harmonic series.

```lean -panel
def harmonic : Nat → Nat
  | 0 => 0
  | n + 1 => harmonic n + 1 / (n + 1)

theorem harmonic_le_one (n : Nat) : harmonic n ≤ 1 := by
  induction n with
  | zero => decide
  | succ k ih =>
    cases k with
    | zero => decide
    | succ j => rw [harmonic, Nat.div_eq_of_lt (by omega)]; exact ih
```

:::fragment
Lean accepts the proof, and yet the harmonic series diverges.
:::

:::notes
- Give the room time to object before the next slide.
- The definition says that $`H_{n+1} = H_n + \frac{1}{n+1}`, in the same pattern as `sumOdd`.
- The proof is a correct induction, and nothing in it is a trick.
:::

# The Statement Was the Problem

:::incremental
* The function `harmonic` has type `Nat → Nat`, and so `/` is division of natural numbers, which
rounds down.
* As a result, $`1/1 = 1` and $`1/k = 0` for every $`k \ge 2`, and `harmonic n` is never more
than 1.
* Lean checked the proof, and only a person can check that the statement is the one that was wanted.
:::

:::fragment
To talk math with an LLM, you need to be able to read and write Lean.
:::

:::notes
- The values of `harmonic` are 0, 1, 1, 1, and so on.
- Choosing the wrong type of number is one of the most common ways that a formal statement fails to
say what its author meant.
- The last line is the title of the talk.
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

# References

```css
.reveal ol.refs { font-size: 0.42em; line-height: 1.35; }
```

:::class "refs"
1. B. Riemann, _Ueber die Anzahl der Primzahlen unter einer gegebenen Grösse_, Monatsberichte der Berliner Akademie, 1859.
2. G. H. Hardy, _Sur les zéros de la fonction ζ(s) de Riemann_, C. R. Acad. Sci. Paris 158 (1914), 1012–1014.
3. A. Selberg, _Contributions to the theory of the Riemann zeta-function_, Skr. Norske Vid. Akad. Oslo I (1942), no. 10, 1–59.
4. N. Levinson, _More than one third of the zeros of Riemann's zeta-function are on σ = 1/2_, Advances in Math. 13 (1974), 383–436.
5. J. B. Conrey, _More than two fifths of the zeros of the Riemann zeta function are on the critical line_, J. Reine Angew. Math. 399 (1989), 1–26.
6. H. M. Bui, J. B. Conrey, and M. P. Young, _More than 41% of the zeros of the zeta function are on the critical line_, Acta Arith. 150 (2011), no. 1, 35–64.
7. K. Pratt, N. Robles, A. Zaharescu, and D. Zeindler, _More than five-twelfths of the zeros of ζ are on the critical line_, Res. Math. Sci. 7 (2020), article 2.
8. L. Alpöge and R. Furman, _More than two thirds of the zeta zeros are simple and on the critical line_, arXiv:2608.13637, August 13, 2026.
9. L. Alpöge, untitled remark, alpo.ge/remark.pdf, November 20, 2026.
10. Lean FRO and Mathlib Initiative, _Lean verification of the Riemann Hypothesis_, Lean community blog, November 21, 2026.
11. A. Connes, _The Riemann Hypothesis: Past, Present and a Letter Through Time_, arXiv:2602.04022, February 3, 2026.
12. Z. M. T. M. Anindya, _A historical introduction to the Riemann Hypothesis_, Parabola 61 (2025), no. 3, article 5.
13. J. Howlett, Scientific American, November 20, 2026.
14. OpenAI, mathematical manuscripts and proof artifacts, github.com/openai/math, 2026.
:::

:::notes
The numbers 1 to 10 match the bracketed numbers on the graphic.
The values on the graphic through 2020 and its two timelines follow references 11 and 12.
Reference 13 is the source of the quotations from Andrew Sutherland.
Reference 14 is the source of the quotations about OpenAI's manuscripts.
:::
