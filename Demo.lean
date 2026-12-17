/-!
  Demo for the talk. You can paste this into https://live.lean-lang.org to step through the code
  from the talk. The infoview panel on the right-hand side displays the context, and changes as
  you move your cursor through the code.
-/

/-! ## Part 1. The proof from the first slide -/

/-- A natural number is even if it is twice some natural number. -/
def IsEven (n : Nat) : Prop := ∃ k, n = 2 * k

theorem isEven_add {m n : Nat} (hm : IsEven m) (hn : IsEven n) :
    IsEven (m + n) := by
  obtain ⟨k₁, hm⟩ := hm
  obtain ⟨k₂, hn⟩ := hn
  exists k₁ + k₂
  rw [hm, hn, Nat.mul_add]

/-! ## Part 2. Lean does not accept a wrong step -/

/-- This is the mistake from the second slide, in which the same witness is used for both numbers.
  Lean reports that `omega` cannot prove the goal that remains, which is false unless the two
  witnesses are equal. -/
theorem isEven_add_wrong {m n : Nat} (hm : IsEven m) (hn : IsEven n) :
    IsEven (m + n) := by
  obtain ⟨k, hm⟩ := hm
  obtain ⟨k, hn⟩ := hn
  exists 2 * k
  rw [hm, hn]
  omega -- Error!

/-! ## Part 3. A truly marvelous proof -/

def FermatsLastTheorem : Prop :=
  ∀ a b c n : Nat, 0 < a → 0 < b → 0 < c → 2 < n → a ^ n + b ^ n ≠ c ^ n

-- Cuius rei demonstrationem mirabilem sane detexi.
-- Hanc marginis exiguitas non caperet.
axiom margin : FermatsLastTheorem

theorem fermat : FermatsLastTheorem := margin

-- Lean accepts `fermat`, and this command shows that the proof depends on the axiom `margin`.
#print axioms fermat

/-! ## Part 4. Is this the theorem I asked for? -/

/-- Define the sum of the natural numbers `1, 1/2, ..., 1/n` recursively. For example, the first
four values in the recursion are
`harmonic 0 = 0`
`harmonic 1 = harmonic 0 + 1/1 = 0 + 1 = 1`
`harmonic 2 = harmonic 1 + 1/2 = 1 + 1/2`
`harmonic 3 = harmonic 2 + 1/3 = 1 + 1/2 + 1/3`
 -/
def harmonic : Nat → Nat
  | 0 => 0
  | n + 1 => harmonic n + 1 / (n + 1)

/-- The value of `harmonic n` is bounded above by `1`. That is to say, `1 + 1/2 + 1/3 + ... ≤ 1`. -/
theorem harmonic_le_one (n : Nat) : harmonic n ≤ 1 := by
  induction n with
  | zero => decide
  | succ k ih =>
    cases k with
    | zero => decide
    | succ j => rw [harmonic, Nat.div_eq_of_lt (by omega)]; exact ih

/- The proof of `harmonic_le_one` is correct. What happened? We can get a sense of the problem by
evaluating the first 6 values of `harmonic`. -/
#eval (List.range 6).map harmonic

/- It would appear that `harmonic n = 1` whenever `n ≥ 1`. What went wrong? The issue is that we
chose the wrong *type* for the output of `harmonic`. To better understand this, we need to dig into
how division is represented in Lean.

Division is a binary operation; that is to say, for a type `α`, it is an `α`-valued function of
two `α`-typed variables: `α × α → α`. For natural numbers, division is a function `ℕ × ℕ → ℕ`
defined by the mapping `(m,n) ↦ m/n`. Mathematically, we know this doesn't work because, for
example, `(1,2) ↦ 1/2 ∉ ℕ`. Lean "fixes" this problem simply by defining the result to be the floor.
-/

#eval 1/2 -- .5 rounds down to 0.
#eval 6/5 -- 1.2 rounds down to 1.

/- It's now clear that the function `harmonic n` only has two values:
`harmonic 0 = 0`
`harmonic 1 = 0 + 1 = 1`
`harmonic 2 = 1 + 1/2 = 1 + 0 = 1`
⋮
`harmonic n = harmonic (n-1) + 1/n = 1 + 0 = 1`
So the statement we encoded is *not* the one we intended to prove!
Instead, we should have defined the output type for `harmonic` to be a rational number.
 -/

 def harmonic' : Nat → Rat
 | 0 => 0
 | n+1 => harmonic' n + 1 / (n+1)

 #eval IO.println ((List.range 6).map harmonic')
