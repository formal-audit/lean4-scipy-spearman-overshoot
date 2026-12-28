module

public import SpearmanOvershoot

@[expose] public section

open SpearmanOvershoot
namespace SpearmanOvershootChallenge

theorem midrank {n : ℕ} (i j : Fin n) :
    profile i j = (if i = j then (n : ℚ) else 0) - 1 :=
  @SpearmanOvershoot.midrank n i j

theorem centered {n : ℕ} (i : Fin n) : ∑ j, profile i j = 0 :=
  @SpearmanOvershoot.centered n i

theorem cross {n : ℕ} (i j : Fin n) :
    dot i j = (if i = j then (n : ℚ)^2 else 0) - n :=
  @SpearmanOvershoot.cross n i j

theorem variance {n : ℕ} (hn : 2 < n) (i : Fin n) : covariance i i = (n : ℚ)/4 :=
  @SpearmanOvershoot.variance n hn i

theorem rho {n : ℕ} (hn : 2 < n) (i j : Fin n) :
    correlation i j = if i = j then 1 else -1 / ((n : ℚ)-1) :=
  @SpearmanOvershoot.rho n hn i j

theorem exact_tail {n : ℕ} (hn : 2 < n) (i : Fin n) :
    mass i 1 = 1 / (n : ℚ) ∧ mass i 0 = 1 :=
  @SpearmanOvershoot.exact_tail n hn i

theorem bounded {df r : ℚ} (hd : 0 < df) (hr : r^2 ≤ 1) : evidence df r = r^2 :=
  @SpearmanOvershoot.bounded df r hd hr

theorem outside {df r : ℚ} (hd : 0 < df) (hr : 1 < r^2) : evidence df r = 0 :=
  @SpearmanOvershoot.outside df r hd hr

theorem closest (r y : ℚ) (hl : -1 ≤ y) (hu : y ≤ 1) :
    |project r - y| ≤ |r-y| :=
  @SpearmanOvershoot.closest r y hl hu

theorem saturation {df : ℚ} (hd : 0 < df) (r : ℚ) :
    evidence df (project r) = min (r^2) 1 :=
  @SpearmanOvershoot.saturation df hd r

theorem nearest_error (z d : ℤ) (hd : 0 < d) :
    let q := nearest z d
    2*|z-d*q| ≤ d ∧ (2*|z-d*q| = d → q%2 = 0) :=
  @SpearmanOvershoot.nearest_error z d hd

theorem overshoot_iff (v p : ℤ) (hp : 0 < p) (hu : p < 2^53) :
    unit < nearest (v*unit) p ↔ p < v :=
  @SpearmanOvershoot.overshoot_iff v p hp hu

theorem normalization (j : ℕ) {n : ℕ} (hn : n = 3*4^j) (i : Fin n) :
    covariance i i = (mantissa : ℚ)*4^j / 2^53 :=
  @SpearmanOvershoot.normalization j n hn i

theorem binary_trace :
    root (mantissa * 2^53) = 7800463371553962 ∧
    product mantissa = (mantissa : ℤ)-1 ∧ ratio mantissa = unit+1 ∧
    nearest (ratio mantissa+unit) 2 = unit :=
  @SpearmanOvershoot.binary_trace

theorem consequence {n : ℕ} (hn : 2 < n) (i : Fin n) (s : ℚ) (hs : s^2 = 1) :
    let df := (n:ℚ)-2
    let r := s*coefficient mantissa
    evidence df r = 0 ∧ evidence df (project r) = 1 ∧
    mass i (evidence df r) = 1 ∧ mass i (evidence df (project r)) = 1 / (n : ℚ) :=
  @SpearmanOvershoot.consequence n hn i s hs

end SpearmanOvershootChallenge
