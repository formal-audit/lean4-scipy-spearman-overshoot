"""Spearman omission, exact rank counting and a binary64 normalization oracle."""

from contextlib import nullcontext
from fractions import Fraction
from math import isqrt, ldexp, sqrt

import numpy as np
import scipy
from scipy import stats

from guard import guarded


def nearest(z, d):
    q, r = divmod(z, d)
    return q + int(2*r > d or (2*r == d and q % 2 != 0))


def trace():
    v = 3*2**51
    q = isqrt(v*2**53)
    s = q + (4*v*2**53 > (2*q+1)**2)
    p = nearest(s*s, 2**53)
    r = nearest(v*2**52, p)
    assert s**2 <= v*2**53 < (s+1)**2
    assert (2*s-1)**2 < 4*v*2**53 < (2*s+1)**2
    assert p == v-1 and r == 2**52+1
    print("V, S, P, R", v, s, p, r)
    print("positive outer endpoint", ldexp(r, -52).hex())
    return v, s, p, r


def sample(n, binary=False):
    x = np.arange(n, dtype=float)
    if binary:
        x[:-1] = 0.
        x[-1] = 1.
    return x


def omit(x, sign=1, alternative="two-sided"):
    return stats.spearmanr(np.r_[x, np.nan], np.r_[sign*x, 0.],
                           nan_policy="omit", alternative=alternative)


def permutation(n):
    """Enumerate the high entry's position using exact scaled midranks."""
    r = [n-1]+[-1]*(n-1)
    energy = sum(x*x for x in r)
    assert not sum(r) and energy == n*(n-1)
    exact = []
    for j in range(n):
        v = [-1]*n
        v[j] = n-1
        exact.append(Fraction(sum(x*y for x, y in zip(r, v)), energy))
    p = Fraction(sum(abs(x) >= 1 for x in exact), n)
    assert set(exact) == {Fraction(1), Fraction(-1, n-1)}
    assert p == Fraction(1, n)
    return p


def normalization(n):
    """Tie-free sample variance, then rounded sqrt, product and division."""
    variance = float(Fraction(n*(n+1), 12))
    root = sqrt(variance)
    return variance / (root*root)


def sweep():
    for lo, hi in [(3, 500), (501, 10000), (10001, 100000)]:
        hits = sum(normalization(n) > 1 for n in range(lo, hi+1))
        print("tie-free arithmetic", lo, hi, hits, "of", hi-lo+1)
    sizes = sorted(set(range(3, 257)) | set(range(500, 10001, 211)) | {1000, 100000})
    hits = 0
    for n in sizes:
        result = omit(sample(n))
        assert result.statistic == normalization(n)
        assert (result.pvalue == 1) == (result.statistic > 1)
        hits += result.pvalue == 1
    print("installed routine agrees on selected sizes", len(sizes), "overshoots", hits)


def family():
    v, s, p, r = trace()
    for j in range(8):
        n = 3*4**j
        x = sample(n, binary=True)
        ranks = stats.mstats.rankdata(x)
        np.testing.assert_array_equal(ranks, np.r_[np.full(n-1, n/2), n])
        variance = float(np.ma.cov(ranks))
        root = sqrt(variance)
        assert variance == ldexp(v, 2*j-53)
        assert root == ldexp(s, j-53)
        assert root*root == ldexp(p, 2*j-53)
        result = omit(x)
        assert result.statistic == ldexp(r, -52)
        assert result.pvalue == 1
        assert stats.mstats.spearmanr(x, x) == result
        with guarded():
            fixed = omit(x)
        assert fixed == (1., 0.)
        print("single high", n, "p release/candidate", result.pvalue, fixed.pvalue)
    for n in (3, 12, 48, 192, 768):
        print("absolute permutation mass", n, permutation(n))


def main():
    print("SciPy", scipy.__version__, "NumPy", np.__version__)
    assert (scipy.__version__, np.__version__) == ("1.18.1", "2.5.5")
    for active, label in [(False, "release"), (True, "candidate")]:
        with (guarded() if active else nullcontext()):
            for n in (3, 4, 5, 1000):
                x = sample(n)
                a, b = omit(x), stats.spearmanr(x, x, nan_policy="omit")
                print(label, "tie-free", n, "omit", a.statistic, a.pvalue,
                      "manual", b.statistic, b.pvalue)
            for sign in (1, -1):
                x = sample(1000)
                tests = [omit(x, sign, alternative) for alternative in
                         ["two-sided", "greater", "less"]]
                print(label, "signed", tests[0].statistic,
                      "p two-sided/greater/less", *[r.pvalue for r in tests])
    family()
    sweep()


if __name__ == "__main__":
    main()
