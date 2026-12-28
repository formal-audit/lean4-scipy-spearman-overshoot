# Proofs and observed results

The [definitions](../SpearmanOvershoot/Defs.lean) separate exact ranks and finite permutation mass from an implementation model of a Student statistic. The [Challenge](../Palomar/Challenge.lean), [Solution](../Palomar/Solution.lean) and [alignment](../Palomar/formalization.yaml) refer to the [paper](paper/main.pdf). The [axiom audit](results/axioms.txt) records kernel dependencies.

| Manuscript | Lean declarations | Content |
| --- | --- | --- |
| Marked ranks | [`midrank`, `centered`, `cross`](../SpearmanOvershoot/Ranks.lean) | Ties receive the average rank. The doubled centered profile has entries −1 and n−1. |
| Marked ranks | [`variance`, `rho`, `exact_tail`](../SpearmanOvershoot/Ranks.lean) | Sample variance, correlations for matching and different high positions, and the absolute permutation tails at zero and one |
| Bounded transform | [`bounded`, `outside`, `closest`, `saturation`](../SpearmanOvershoot/Transform.lean) | Clipping the radicand makes the transformed evidence collapse outside the interval. Projection cannot increase error to any in-range coefficient. |
| Normalization | [`nearest_error`, `overshoot_iff`](../SpearmanOvershoot/Binary.lean) | Nearest-even quotient and sharp overshoot condition on a common integer grid |
| Normalization | [`normalization`, `binary_trace`](../SpearmanOvershoot/Binary.lean) | The variance scales by powers of four. A kernel calculation verifies the square root, product, quotient and endpoint sum. |
| Signed consequence | [`consequence`](../SpearmanOvershoot/Binary.lean) | For either sign the bounded statistic goes from zero to one upon projection. The associated exact permutation masses are 1 and 1/n. |

The auxiliary `root_cell` in [Binary](../SpearmanOvershoot/Binary.lean) brackets the nearest integer square root by strict half-integer inequalities. The Student CDF and its code implementation are outside these proofs. The p-value interpretation combines the algebra with symmetry of the continuous Student law and the observed behavior of `stdtr`.

## Experiments

[Recorded output](results/replay.txt) includes the tie-free control and the family of marked ranks. The first possible positive residual degrees of freedom occur at n=3. For tied ranks such as (0,0,1), this already gives an overshoot. For untied perfectly increasing data the first failure occurs at n=4. At n=5 the masked computation rounds down and the candidate leaves it alone.

| Complete pairs | Sizes with outward rounding | Sizes scanned |
| --- | ---: | ---: |
| 3 through 500 | 115 | 498 |
| 501 through 10,000 | 2,360 | 9,500 |
| 10,001 through 100,000 | 21,618 | 90,000 |

This scan evaluates the binary64 variance, square root, product and quotient for strictly ordered ranks. The [replay](../experiments/replay.py) cross-checks an explicit subset against SciPy. The table weights lengths equally. It estimates no frequency among users or among general rank patterns.

The same script enumerates the marked position for an independent exact probability. For n=768 the absolute permutation mass is 1/768, the original two-sided asymptotic p-value is 1, and the candidate's asymptotic p-value is 0. The discrepancy concerns the latter two outputs under the same Student convention.
