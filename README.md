# A perfect rank match with a reported p-value of one

A missing observation can change SciPy's two-sided Spearman p-value from 0 to 1 even when all complete pairs have identical ranks. In the masked computation the coefficient exceeds 1 by a single binary64 spacing. Clipping the argument of a square root then sends the test statistic to zero.

[Paper](docs/paper/main.pdf) · [Lean results](docs/results.md) · [Verification](docs/verification.md) · [Prior work](docs/prior-work.md) · [Candidate correction](experiments/guard.py)

```python
import numpy as np
from scipy import stats

x = np.arange(4.)
print(tuple(stats.spearmanr(np.r_[x, np.nan], np.arange(5.), nan_policy="omit")))
# (np.float64(1.0000000000000002), np.float64(1.0))
print(tuple(stats.spearmanr(x, x)))
# (np.float64(1.0), np.float64(0.0))
```

The discrepancy persists with 1,000 complete pairs on SciPy 1.18.1 and NumPy 2.5.5. Reversing the order gives the same two-sided p-value of 1. For either direction, the release gives both one-sided probabilities as 0.5. The direct comparison uses the asymptotic Student transformation. Its endpoint probability of zero is distinct from a finite permutation p-value.

![Sample sizes producing out-of-range estimates, and the effect of clipping](docs/figures/ranks.svg)

## Prior work

[SciPy issue 6061](https://github.com/scipy/scipy/issues/6061) records out-of-range Spearman coefficients in an earlier masked computation. [NumPy’s correlation documentation](https://numpy.org/doc/stable/reference/generated/numpy.corrcoef.html) explains the use of clipping for rounding errors. The [masked path](https://github.com/numpy/numpy/blob/afcbc6d21a88a7b59c5bfe115198e24ed51b3dae/numpy/ma/extras.py#L1722-L1730) divides by a rounded product of standard deviations.

The proof follows a one-step overshoot through the Student transformation on a family of tied ranks. An exact permutation calculation supplies a separate finite-sample comparison.

## An exact family

Suppose one observation is high and the others are tied low. For $n=3\cdot4^j$ complete pairs, the sample variance of their average ranks is $n/4$. The rounded square root, squared and rounded again, gives the predecessor of this variance. On the modeled path this produces the same coefficient $1+2^{-52}$ at every scale.

For a perfect match the exact permutation probability based on absolute correlation is $1/n$. Only the position of the high entry matters. With 768 samples it is $1/768$, while the release reports 1. The [proofs](SpearmanOvershoot/Binary.lean) separate the exponent-independent arithmetic from hardware and array-size constraints. The [replay](docs/results/replay.txt) tests the family through 49,152 observations.

## Correction and scope

Projecting the coefficient to $[-1,1]$ before the transformation preserves in-range values. It restores the endpoint behavior for both signs, with no change to the estimator of the covariance. The [experiment](experiments/guard.py) applies this edit in memory. Small downward rounding errors can still yield nonzero p-values on perfectly ordered samples. Discarding a mask on constant inputs is a separate problem.

## Verify

```sh
lake exe cache get
lake build
lake env lean scripts/Audit.lean
lake env lake comparator --config=Palomar/comparator.json
python3 -m pip install -r experiments/requirements.txt
bash scripts/check.sh
bash docs/paper/build.sh
```

See the [pinned instructions](docs/verification.md), [formal metadata](Palomar/formalization.yaml), [credits](docs/CREDITS.md) and [license](LICENSE).
