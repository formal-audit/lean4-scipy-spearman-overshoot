"""Clip the masked Spearman coefficient before the Student transformation."""

from contextlib import contextmanager
from hashlib import sha256
from inspect import getsource

from scipy.stats import _mstats_basic


DIGEST = "d60db37f8d927227d131df4b9e50d401a0dac2a56157cccda16d777a63a043df"


@contextmanager
def guarded():
    """Apply a source edit in an isolated process sharing the function object."""
    if sha256(getsource(_mstats_basic).encode()).hexdigest() != DIGEST:
        raise RuntimeError("Expected SciPy 1.18.1 _mstats_basic.py")
    function = _mstats_basic.spearmanr
    source = getsource(function)
    key = "        rs = ma.corrcoef(x_ranked, rowvar=False).data\n"
    if source.count(key) != 1:
        raise RuntimeError("Unexpected masked Spearman implementation")
    candidate = source.replace(key, key+"        rs = np.clip(rs, -1., 1.)\n")
    names = {}
    exec(compile(candidate, "<Spearman projection>", "exec"), names)
    original = function.__code__
    try:
        function.__code__ = names["spearmanr"].__code__
        yield
    finally:
        function.__code__ = original
