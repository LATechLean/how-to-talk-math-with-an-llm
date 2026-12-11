/-!
  Demo for the talk.  Each part is meant to be typed live, one line at a time,
  with the goal display visible on the right.  Nothing here needs Mathlib.
-/

/-! ## Part 1. A proof everyone here has written by hand -/

/-- A natural number is even if it is twice some natural number. -/
def IsEven (n : Nat) : Prop := ∃ k, n = 2 * k

theorem isEven_add {m n : Nat} (hm : IsEven m) (hn : IsEven n) :
    IsEven (m + n) := by
  obtain ⟨a, ha⟩ := hm      -- m = 2 * a
  obtain ⟨b, hb⟩ := hn      -- n = 2 * b
  exists a + b              -- the claim is now m + n = 2 * (a + b)
  rw [ha, hb, Nat.mul_add]

/-! ## Part 2. Lean does not accept a wrong step -/


/-- This incorrect proof reuses the witness `a` for both numbers,
  which is the mistake from the second slide, and Lean reports exactly what
  it cannot prove. -/
theorem isEven_add_wrong {m n : Nat} (hm : IsEven m) (hn : IsEven n) :
    IsEven (m + n) := by
  obtain ⟨a, ha⟩ := hm
  obtain ⟨b, hb⟩ := hn
  exists 2 * a
  rw [ha, hb]

/-! ## Part 3. Induction -/

/-- The sum of the first `n` integers. -/
def sumFirstN : Nat → Nat
  | 0 => 0
  | n + 1 => n + 1 + sumFirstN n

/-- The sum of the first `n` integers is `n(n+1)/2. -/
theorem sumFirstN_eq (n : Nat) : 2*sumFirstN n = n*(n+1) := by
  induction n with
  | zero => rw [sumFirstN, Nat.zero_mul, Nat.mul_zero]
  | succ k ih =>
    have : sumFirstN (k + 1) = (k + 1) + sumFirstN k := by rfl
    rw [sumFirstN, Nat.mul_add, ih]
    grind

/-- The sum of the first `n` odd numbers. -/
def sumOdd : Nat → Nat
  | 0 => 0
  | n + 1 => sumOdd n + (2 * n + 1)

#eval sumOdd 5

/-- The sum of the first `n` odd numbers is `n ^ 2`. -/
theorem sumOdd_eq (n : Nat) : sumOdd n = n ^ 2 := by
  induction n with
  | zero => rfl
  | succ k ih =>
    rw [sumOdd, ih]
    grind
