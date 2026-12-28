module

public import SpearmanOvershoot.Defs
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-! A binary attribute with a single high observation. -/

@[expose] public section

namespace SpearmanOvershoot

theorem midrank {n : ℕ} (i j : Fin n) :
    profile i j = (if i = j then (n : ℚ) else 0) - 1 := by
  unfold profile rank2
  by_cases h : i = j
  · have hterm (l : Fin n) :
        (if marked i l < marked i j then (2 : ℚ)
         else if marked i l = marked i j then 1 else 0) =
        2 - (if i = l then 1 else 0) := by
      unfold marked
      rw [ite_eq_left h]
      split <;> norm_num
    simp only [hterm, Finset.sum_sub_distrib]
    simp [h]
    ring
  · have hterm (l : Fin n) :
        (if marked i l < marked i j then (2 : ℚ)
         else if marked i l = marked i j then 1 else 0) =
        1 - (if i = l then 1 else 0) := by
      unfold marked
      rw [ite_eq_right h]
      split <;> norm_num
    simp only [hterm, Finset.sum_sub_distrib]
    simp [h]

theorem centered {n : ℕ} (i : Fin n) : ∑ j, profile i j = 0 := by
  simp [midrank,Finset.sum_sub_distrib]

theorem cross {n : ℕ} (i j : Fin n) :
    dot i j = (if i = j then (n : ℚ)^2 else 0) - n := by
  have split (l : Fin n) :
      profile i l * profile j l =
        (if i = l then (n:ℚ) * profile j l else 0) - profile j l := by
    rw [midrank i l]
    split <;> ring
  unfold dot
  simp only [split, Finset.sum_sub_distrib, centered, sub_zero]
  simp [midrank]
  by_cases h : i = j <;> simp [h,eq_comm]
  ring

theorem variance {n : ℕ} (hn : 2 < n) (i : Fin n) : covariance i i = (n : ℚ)/4 := by
  have h : (2:ℚ) < n := by exact_mod_cast hn
  have hp : (n:ℚ)-1 ≠ 0 := by linarith
  rw [covariance,cross,ite_eq_left rfl]
  field_simp

theorem rho {n : ℕ} (hn : 2 < n) (i j : Fin n) :
    correlation i j = if i = j then 1 else -1 / ((n : ℚ)-1) := by
  have h : (2:ℚ) < n := by exact_mod_cast hn
  have hp : (n:ℚ)-1 ≠ 0 := by linarith
  have hq : (n:ℚ) ≠ 0 := by linarith
  rw [correlation,cross,cross,ite_eq_left rfl,
    show (n:ℚ)^2 - n = n*((n:ℚ)-1) by ring]
  split <;> field_simp
  ring

theorem exact_tail {n : ℕ} (hn : 2 < n) (i : Fin n) :
    mass i 1 = 1 / (n : ℚ) ∧ mass i 0 = 1 := by
  have h : (2:ℚ) < n := by exact_mod_cast hn
  have hq : (n:ℚ) ≠ 0 := by linarith
  have hr : (-1 / ((n:ℚ)-1))^2 < 1 := by
    have hh : 0 < (n:ℚ)-1 := by linarith
    rw [div_pow, div_lt_iff₀ (by positivity : (0:ℚ) < ((n:ℚ)-1)^2)]
    nlinarith
  have keep : (Finset.univ.filter fun j => 1 ≤ correlation i j ^ 2) = {i} := by
    ext j
    rw [Finset.mem_filter,Finset.mem_singleton,rho hn]
    by_cases he : i = j <;> simp [he,hr.not_ge,eq_comm]
  have all : (Finset.univ.filter fun j => 0 ≤ correlation i j ^ 2) = Finset.univ :=
    Finset.filter_true_of_mem (fun _ _ => sq_nonneg _)
  simp [mass,keep,all,hq]

end SpearmanOvershoot
