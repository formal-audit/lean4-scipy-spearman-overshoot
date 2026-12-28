module

public import SpearmanOvershoot.Ranks
public import SpearmanOvershoot.Transform
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-! Product rounding, the exact overshoot threshold and a binary64 family. -/

@[expose] public section

namespace SpearmanOvershoot

theorem nearest_error (z d : ℤ) (hd : 0 < d) :
    let q := nearest z d
    2*|z-d*q| ≤ d ∧ (2*|z-d*q| = d → q%2 = 0) := by
  have equal := Int.emod_add_mul_ediv z d
  have hl := Int.emod_nonneg z hd.ne'
  have hu := Int.emod_lt_of_pos z hd
  unfold nearest
  dsimp only
  split
  · rw [abs_of_nonneg (show 0 ≤ z - d*(z/d) by omega)]
    omega
  · rw [mul_add, mul_one, abs_of_nonpos (show z - (d*(z/d)+d) ≤ 0 by omega)]
    omega

/-- The midpoint rule brackets the true root strictly between half-integers. -/
theorem root_cell (z : ℕ) :
    let r := root z
    4*z < (2*r+1)^2 ∧ (r = 0 ∨ (2*(r:ℤ)-1)^2 < 4*z) := by
  have lo := Nat.sqrt_le' z
  have hi : z < (z.sqrt+1)^2 := Nat.sqrt_lt'.mp (Nat.lt_succ_self _)
  unfold root
  dsimp only
  split
  · refine ⟨by assumption, ?_⟩
    by_cases h : z.sqrt = 0
    · exact Or.inl h
    right
    have hi' : (1:ℤ) ≤ z.sqrt := by omega
    have lo' : (z.sqrt:ℤ)^2 ≤ z := by exact_mod_cast lo
    nlinarith
  · refine ⟨by nlinarith, Or.inr ?_⟩
    have lt : (2*z.sqrt+1)^2 < 4*z := by
      have he : (2*z.sqrt+1)^2 = 4*(z.sqrt^2+z.sqrt)+1 := by ring
      omega
    have ht : (2*(z.sqrt:ℤ)+1)^2 < 4*z := by exact_mod_cast lt
    push_cast
    nlinarith

theorem overshoot_iff (v p : ℤ) (hp : 0 < p) (hu : p < 2^53) :
    unit < nearest (v*unit) p ↔ p < v := by
  let q := nearest (v*unit) p
  have h : 2*|v*unit - p*q| ≤ p := (nearest_error _ p hp).1
  have lower := neg_le_abs (v*unit-p*q)
  have upper := le_abs_self (v*unit-p*q)
  change unit < q ↔ _
  constructor
  · intro hq
    have mul := mul_le_mul_of_nonneg_left (show unit+1 ≤ q by omega) hp.le
    rw [mul_add,mul_one] at mul
    unfold unit at *
    omega
  · intro hgt
    by_contra hn
    have mul := mul_le_mul_of_nonneg_left (le_of_not_gt hn) hp.le
    unfold unit at *
    omega

theorem normalization (j : ℕ) {n : ℕ} (hn : n = 3*4^j) (i : Fin n) :
    covariance i i = (mantissa : ℚ)*4^j / 2^53 := by
  have hpos : 0 < (4:ℕ)^j := by positivity
  rw [variance (by omega),hn]
  norm_num [mantissa]
  ring

theorem binary_trace :
    root (mantissa * 2^53) = 7800463371553962 ∧
    product mantissa = (mantissa : ℤ)-1 ∧ ratio mantissa = unit+1 ∧
    nearest (ratio mantissa+unit) 2 = unit := by
  decide +kernel

theorem consequence {n : ℕ} (hn : 2 < n) (i : Fin n) (s : ℚ) (hs : s^2 = 1) :
    let df := (n:ℚ)-2
    let r := s*coefficient mantissa
    evidence df r = 0 ∧ evidence df (project r) = 1 ∧
    mass i (evidence df r) = 1 ∧ mass i (evidence df (project r)) = 1 / (n : ℚ) := by
  have hd : 0 < (n:ℚ) - 2 := sub_pos.mpr (by exact_mod_cast hn)
  have hbig : 1 < (s*coefficient mantissa)^2 := by
    rw [mul_pow, hs, one_mul, coefficient, binary_trace.2.2.1]
    norm_num [unit]
  dsimp only
  rw [outside hd hbig, saturation hd, min_eq_right hbig.le]
  exact ⟨rfl,rfl,(exact_tail hn i).2,(exact_tail hn i).1⟩

end SpearmanOvershoot
