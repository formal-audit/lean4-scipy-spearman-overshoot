module

public import SpearmanOvershoot.Defs
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-! The effect of clipping the radicand instead of the coefficient. -/

@[expose] public section

namespace SpearmanOvershoot

theorem bounded {df r : ℚ} (hd : 0 < df) (hr : r^2 ≤ 1) : evidence df r = r^2 := by
  rcases hr.eq_or_lt with h|h
  · simp [evidence,h]
  have hpos : 0 < (r+1)*(1-r) := by nlinarith
  have hq := div_pos hd hpos
  have hsum := add_pos_of_pos_of_nonneg hd (mul_nonneg (sq_nonneg r) hq.le)
  simp only [evidence,ite_eq_right h.ne,max_eq_left hq.le]
  rw [div_eq_iff hsum.ne']
  generalize hdv : (r+1)*(1-r) = d at *
  field_simp
  rw [← hdv]
  ring

theorem outside {df r : ℚ} (hd : 0 < df) (hr : 1 < r^2) : evidence df r = 0 := by
  have hneg : (r+1)*(1-r) < 0 := by nlinarith
  have hq : df / ((r+1)*(1-r)) < 0 := neg_pos.mp (by
    rw [← div_neg]
    exact div_pos hd (neg_pos.mpr hneg))
  simp [evidence,hr.ne',max_eq_right hq.le]

theorem closest (r y : ℚ) (hl : -1 ≤ y) (hu : y ≤ 1) :
    |project r - y| ≤ |r-y| := by
  unfold project
  by_cases a : r ≤ -1
  · rw [min_eq_right (by linarith : r ≤ 1), max_eq_left a, abs_of_nonpos (by linarith),
      abs_of_nonpos (by linarith)]
    linarith
  by_cases b : 1 ≤ r
  · rw [min_eq_left b, max_eq_right (by norm_num : (-1:ℚ) ≤ 1),
      abs_of_nonneg (by linarith), abs_of_nonneg (by linarith)]
    linarith
  rw [min_eq_right (by linarith : r ≤ 1), max_eq_right (by linarith : -1 ≤ r)]

theorem saturation {df : ℚ} (hd : 0 < df) (r : ℚ) :
    evidence df (project r) = min (r^2) 1 := by
  unfold project
  by_cases a : r ≤ -1
  · have h : 1 ≤ r^2 := by nlinarith
    rw [min_eq_right (by linarith : r ≤ 1), max_eq_left a,min_eq_right h]
    norm_num [evidence]
  by_cases b : 1 ≤ r
  · have h : 1 ≤ r^2 := by nlinarith
    rw [min_eq_left b, max_eq_right (by norm_num : (-1:ℚ) ≤ 1),min_eq_right h]
    norm_num [evidence]
  have h : r^2 ≤ 1 := by nlinarith
  rw [min_eq_right (by linarith : r ≤ 1), max_eq_right (by linarith : -1 ≤ r),
      bounded hd h,min_eq_left h]

end SpearmanOvershoot
