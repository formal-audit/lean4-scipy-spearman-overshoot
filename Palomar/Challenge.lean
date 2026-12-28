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

open SpearmanOvershoot
namespace SpearmanOvershootChallenge

theorem midrank {n : ℕ} (i j : Fin n) :
    profile i j = (if i = j then (n : ℚ) else 0) - 1 := by sorry

theorem centered {n : ℕ} (i : Fin n) : ∑ j, profile i j = 0 := by sorry

theorem cross {n : ℕ} (i j : Fin n) :
    dot i j = (if i = j then (n : ℚ)^2 else 0) - n := by sorry

theorem variance {n : ℕ} (hn : 2 < n) (i : Fin n) : covariance i i = (n : ℚ)/4 := by sorry

theorem rho {n : ℕ} (hn : 2 < n) (i j : Fin n) :
    correlation i j = if i = j then 1 else -1 / ((n : ℚ)-1) := by sorry

theorem exact_tail {n : ℕ} (hn : 2 < n) (i : Fin n) :
    mass i 1 = 1 / (n : ℚ) ∧ mass i 0 = 1 := by sorry

theorem bounded {df r : ℚ} (hd : 0 < df) (hr : r^2 ≤ 1) : evidence df r = r^2 := by sorry

theorem outside {df r : ℚ} (hd : 0 < df) (hr : 1 < r^2) : evidence df r = 0 := by sorry

theorem closest (r y : ℚ) (hl : -1 ≤ y) (hu : y ≤ 1) :
    |project r - y| ≤ |r-y| := by sorry

theorem saturation {df : ℚ} (hd : 0 < df) (r : ℚ) :
    evidence df (project r) = min (r^2) 1 := by sorry

theorem nearest_error (z d : ℤ) (hd : 0 < d) :
    let q := nearest z d
    2*|z-d*q| ≤ d ∧ (2*|z-d*q| = d → q%2 = 0) := by sorry

theorem overshoot_iff (v p : ℤ) (hp : 0 < p) (hu : p < 2^53) :
    unit < nearest (v*unit) p ↔ p < v := by sorry

theorem normalization (j : ℕ) {n : ℕ} (hn : n = 3*4^j) (i : Fin n) :
    covariance i i = (mantissa : ℚ)*4^j / 2^53 := by sorry

theorem binary_trace :
    root (mantissa * 2^53) = 7800463371553962 ∧
    product mantissa = (mantissa : ℤ)-1 ∧ ratio mantissa = unit+1 ∧
    nearest (ratio mantissa+unit) 2 = unit := by sorry

theorem consequence {n : ℕ} (hn : 2 < n) (i : Fin n) (s : ℚ) (hs : s^2 = 1) :
    let df := (n:ℚ)-2
    let r := s*coefficient mantissa
    evidence df r = 0 ∧ evidence df (project r) = 1 ∧
    mass i (evidence df r) = 1 ∧ mass i (evidence df (project r)) = 1 / (n : ℚ) := by sorry

end SpearmanOvershootChallenge
