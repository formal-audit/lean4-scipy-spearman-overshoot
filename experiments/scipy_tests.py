"""Run SciPy's installed Spearman tests against either policy."""

from contextlib import nullcontext
import sys
import pytest
from guard import guarded

if __name__ == "__main__":
    args = [
        "-q", "--disable-warnings", "-p", "no:cacheprovider",
        "--pyargs", "scipy.stats.tests.test_stats",
        "scipy.stats.tests.test_mstats_basic",
        "-k", "spearman",
    ]
    with (nullcontext() if sys.argv[1:] == ["release"] else guarded()):
        raise SystemExit(pytest.main(args))
