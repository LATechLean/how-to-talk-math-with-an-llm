/-!
  Exercises.  Paste this file into https://live.lean-lang.org and replace each
  `sorry` with a proof.  The tactics from the demo are enough:
  `obtain`, `exists`, `rw`, `omega`, `induction`, and `grind`.
-/

def IsEven (n : Nat) : Prop := ∃ k, n = 2 * k
def IsOdd (n : Nat) : Prop := ∃ k, n = 2 * k + 1

/-- Station 1.  An even number times any number is even. -/
theorem isEven_mul {m : Nat} (n : Nat) (hm : IsEven m) : IsEven (m * n) := by
  sorry

/-- Station 2.  The sum of two odd numbers is even. -/
theorem isEven_add_of_isOdd {m n : Nat} (hm : IsOdd m) (hn : IsOdd n) :
    IsEven (m + n) := by
  sorry

/-- Station 3.  The square of an odd number is odd. -/
theorem isOdd_sq {n : Nat} (hn : IsOdd n) : IsOdd (n ^ 2) := by
  sorry

/-- The sum `0 + 1 + ... + n`. -/
def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => sumTo n + (n + 1)

/-- Station 4.  Twice the sum `0 + 1 + ... + n` is `n * (n + 1)`. -/
theorem two_mul_sumTo (n : Nat) : 2 * sumTo n = n * (n + 1) := by
  sorry
