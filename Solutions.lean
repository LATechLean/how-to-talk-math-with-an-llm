/-! Solutions to `Exercises.lean`. -/

def IsEven (n : Nat) : Prop := ∃ k, n = 2 * k
def IsOdd (n : Nat) : Prop := ∃ k, n = 2 * k + 1

theorem isEven_mul {m : Nat} (n : Nat) (hm : IsEven m) : IsEven (m * n) := by
  obtain ⟨a, ha⟩ := hm
  exists a * n
  rw [ha, Nat.mul_assoc]

theorem isEven_add_of_isOdd {m n : Nat} (hm : IsOdd m) (hn : IsOdd n) :
    IsEven (m + n) := by
  obtain ⟨a, ha⟩ := hm
  obtain ⟨b, hb⟩ := hn
  exists a + b + 1
  omega

theorem isOdd_sq {n : Nat} (hn : IsOdd n) : IsOdd (n ^ 2) := by
  obtain ⟨a, ha⟩ := hn
  exists 2 * a ^ 2 + 2 * a
  rw [ha]
  grind

def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => sumTo n + (n + 1)

theorem two_mul_sumTo (n : Nat) : 2 * sumTo n = n * (n + 1) := by
  induction n with
  | zero => rfl
  | succ k ih =>
    rw [sumTo, Nat.mul_add, ih]
    grind
