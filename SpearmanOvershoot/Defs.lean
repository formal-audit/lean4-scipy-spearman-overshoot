module

public import Mathlib.Data.Rat.Cast.Order
public import Mathlib.Data.Nat.Sqrt
public import Mathlib.Algebra.BigOperators.Ring.Finset
public import Mathlib.Data.Fintype.Card

/-! Midranks, permutation mass, the Student transformation and binary64 normalization. -/

@[expose] public section

namespace SpearmanOvershoot

def marked {n : ℕ} (i j : Fin n) : ℕ := if i = j then 1 else 0

/-- Twice the average rank counting strict predecessors and the tie block. -/
def rank2 {n : ℕ} (x : Fin n → ℕ) (j : Fin n) : ℚ :=
  1 + ∑ l, if x l < x j then 2 else if x l = x j then 1 else 0

def profile {n : ℕ} (i j : Fin n) : ℚ := rank2 (marked i) j - (n+1 : ℚ)

def dot {n : ℕ} (i j : Fin n) : ℚ := ∑ l, profile i l * profile j l

def covariance {n : ℕ} (i j : Fin n) : ℚ := dot i j / (4*((n:ℚ)-1))

/-- This family has equal sums of squares for both marginal rank vectors. -/
def correlation {n : ℕ} (i j : Fin n) := dot i j / dot i i

/-- The high entry of the permuted vector is uniform over positions. -/
def mass {n : ℕ} (i : Fin n) (threshold : ℚ) : ℚ :=
  ((Finset.univ.filter fun j => threshold ≤ correlation i j ^ 2).card : ℚ) / n

/-- Bounded form of the squared Student statistic, t² / (df+t²).
The pole at either endpoint maps to one. -/
def evidence (df r : ℚ) :=
  if r^2 = 1 then 1 else
    let t2 := r^2 * max (df / ((r+1)*(1-r))) 0
    t2 / (df+t2)

def project (r : ℚ) := max (-1) (min 1 r)

def nearest (z d : ℤ) :=
  let q := z / d
  if 2*(z % d) < d ∨ (2*(z % d) = d ∧ q % 2 = 0) then q else q+1

/-- Nearest square root of a nonnegative integer. No half-integer root is possible. -/
def root (z : ℕ) :=
  let q := z.sqrt
  if 4*z < (2*q+1)^2 then q else q+1

def unit : ℤ := 2^52

def mantissa : ℕ := 3*2^51

def product (v : ℕ) : ℤ :=
  let s := root (v*2^53)
  nearest ((s : ℤ)^2) (2^53)

def ratio (v : ℕ) : ℤ := nearest (v*unit) (product v)

def coefficient (v : ℕ) : ℚ := (ratio v : ℚ) / unit

end SpearmanOvershoot
