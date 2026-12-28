"""Regression tests for omitted pairs and signed Student endpoint behavior."""

import unittest

import numpy as np
from scipy import stats

from guard import guarded
from replay import omit, sample


class TestProjection(unittest.TestCase):
    def test_minimal_positive_df(self):
        for n, tied in [(3, True), (4, False), (768, True), (1000, False)]:
            x = sample(n, tied)
            for sign in [1, -1]:
                baseline = omit(x, sign)
                self.assertEqual(baseline.statistic, np.nextafter(float(sign), sign*float("inf")))
                self.assertEqual(baseline.pvalue, 1)
                self.assertEqual(omit(x, sign, "greater").pvalue, .5)
                self.assertEqual(omit(x, sign, "less").pvalue, .5)
                with guarded():
                    self.assertEqual(omit(x, sign), (sign, 0.))
                    self.assertEqual(omit(x, sign, "greater").pvalue, float(sign < 0))
                    self.assertEqual(omit(x, sign, "less").pvalue, float(sign > 0))
                self.assertEqual(omit(x, sign), baseline)

    def test_permutation_and_mask_location(self):
        for seed in range(10):
            rng = np.random.default_rng(seed)
            x = rng.permutation(1000).astype(float)
            p = rng.integers(len(x)+1)
            a = np.insert(x, p, np.nan)
            b = np.insert(x, p, -99.)
            self.assertEqual(stats.spearmanr(a, b, nan_policy="omit").pvalue, 1.)
            with guarded():
                self.assertEqual(stats.spearmanr(a, b, nan_policy="omit"), (1., 0.))

    def test_matrix(self):
        x = sample(1000)
        data = np.column_stack([x, -x, x])
        data = np.vstack((data, [[np.nan]*3]))
        with guarded():
            result = stats.spearmanr(data, nan_policy="omit")
            np.testing.assert_array_equal(result.statistic, np.outer([1,-1,1], [1,-1,1]))
            np.testing.assert_array_equal(result.pvalue, np.zeros((3,3)))

    def test_in_range(self):
        rng = np.random.default_rng(331)
        for n in [5, 25, 1000]:
            x = sample(n)
            y = rng.permutation(n)
            baseline = stats.mstats.spearmanr(x, y)
            with guarded():
                self.assertEqual(baseline, stats.mstats.spearmanr(x, y))
        x = sample(5)
        baseline = omit(x)
        self.assertLess(baseline.statistic, 1.)
        self.assertGreater(baseline.pvalue, 0.)
        with guarded():
            self.assertEqual(baseline, omit(x))

    def test_separate_constant_case(self):
        x = [1., 1., 1., np.nan]
        y = [1., 2., 3., 4.]
        baseline = stats.spearmanr(x, y, nan_policy="omit")
        self.assertEqual(baseline, (0., 1.))
        with guarded():
            self.assertEqual(stats.spearmanr(x, y, nan_policy="omit"), baseline)


if __name__ == "__main__":
    unittest.main()
