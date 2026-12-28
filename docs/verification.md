# Verification

Use Linux x86-64 with Git, an elan installation, bubblewrap, CPython 3.14 and a TeX distribution providing pdfLaTeX, Latin Modern, amsmath, amsthm, booktabs, microtype and hyperref. Commands run from the repository root.

## Lean and independent kernels

```sh
lake exe cache get
lake build
lake env lean scripts/Audit.lean
lake env lake comparator --config=Palomar/comparator.json
python3 scripts/check_sync.py
```

The [toolchain](../lean-toolchain) and [manifest](../lake-manifest.json) pin the compiler and dependencies. The [audit](../scripts/Audit.lean) imports private declarations as well as public ones. It traverses their transitive axiom dependencies, allowing only `propext`, `Quot.sound` and `Classical.choice`. The [transcript](results/axioms.txt) lists Solution theorems. Only the [Challenge](../Palomar/Challenge.lean) contains deliberate proof placeholders. Comparator checks the [Solution](../Palomar/Solution.lean) against it in Lean and NanoDa. The synchronization script checks definitions, alignment with [metadata](../Palomar/formalization.yaml), result references, module coverage and local links.

## Software and paper

```sh
python3.14 -m venv .lake/replay
. .lake/replay/bin/activate
python -m pip install -r experiments/requirements.txt
bash scripts/check.sh
bash docs/paper/build.sh
```

The [reproduction suite](../scripts/check.sh) checks the pinned experiments and compares generated outputs with their recorded files. The paper build writes `.lake/paper/main.pdf` using the sources under [paper](paper/). Compare its text with the [distributed PDF](paper/main.pdf) using `pdftotext`. TeX versions can affect pagination. The reference runs used CPython 3.14.10, NumPy 2.5.5 and SciPy 1.18.1 on Linux x86-64.

## Mapping the implementation

The release pairing is SciPy `e4e854e` with NumPy `afcbc6d`. The [API contract](https://docs.scipy.org/doc/scipy/reference/generated/scipy.stats.spearmanr.html) includes the range and omission policy.

| Source | Role |
| --- | --- |
| [SciPy dispatch](https://github.com/scipy/scipy/blob/e4e854eaa8f18d807cd3496028e257e36caa93cc/scipy/stats/_stats_py.py#L5424-L5458) and [masked pair selection](https://github.com/scipy/scipy/blob/e4e854eaa8f18d807cd3496028e257e36caa93cc/scipy/stats/_mstats_basic.py#L656-L680) | A NaN selects the masked path. Complete rows are retained separately for each pair. |
| [Ranks](https://github.com/scipy/scipy/blob/e4e854eaa8f18d807cd3496028e257e36caa93cc/scipy/stats/_mstats_basic.py#L284-L302) | Average ranks of tied observations produce the `rank2` formula after doubling. |
| [NumPy centering](https://github.com/numpy/numpy/blob/afcbc6d21a88a7b59c5bfe115198e24ed51b3dae/numpy/ma/extras.py#L1521-L1577) and [sample covariance](https://github.com/numpy/numpy/blob/afcbc6d21a88a7b59c5bfe115198e24ed51b3dae/numpy/ma/extras.py#L1650-L1671) | The finite marked family has exactly represented centered products and a divisor of n−1 in the tested range. |
| [Masked normalization](https://github.com/numpy/numpy/blob/afcbc6d21a88a7b59c5bfe115198e24ed51b3dae/numpy/ma/extras.py#L1722-L1730) and [ordinary comparison](https://github.com/numpy/numpy/blob/afcbc6d21a88a7b59c5bfe115198e24ed51b3dae/numpy/lib/_function_base_impl.py#L3036-L3046) | The masked path computes the product in `product` before division in `ratio`. The ordinary path uses successive divisions and clipping. |
| [Masked Student transform](https://github.com/scipy/scipy/blob/e4e854eaa8f18d807cd3496028e257e36caa93cc/scipy/stats/_mstats_basic.py#L679-L697) and [tails](https://github.com/scipy/scipy/blob/e4e854eaa8f18d807cd3496028e257e36caa93cc/scipy/stats/_mstats_basic.py#L86-L101) | The clipped quotient inside the root gives the model `evidence` after squaring and rescaling. SciPy uses `stdtr` for tail calculations. |

The [comparison dispatch](https://github.com/scipy/scipy/blob/2abb38d46c506749707cc1f00302f8106f9c3eb9/scipy/stats/_stats_py.py#L5398-L5405) and [masked transform](https://github.com/scipy/scipy/blob/2abb38d46c506749707cc1f00302f8106f9c3eb9/scipy/stats/_mstats_basic.py#L660-L692) retain the relevant operations. The comparison is by source. The replay does not require a development checkout.

## Experiments and candidate

The [replay](../experiments/replay.py) checks exact integer rounding with `isqrt`, a rational rank-permutation calculation and independent API calls. It records omission, manual deletion and both one-sided alternatives. The [figure](../experiments/figure.py) uses the tie-free arithmetic trace. Render the checked SVG for the paper with DejaVu Sans and `rsvg-convert -f pdf -o .lake/paper/ranks.pdf docs/figures/ranks.svg`.

The [candidate](../experiments/guard.py) verifies the installed masked module against a SHA-256 digest and inserts `rs = np.clip(rs, -1., 1.)` after normalization and before forming the Student statistic. It replaces and restores the code object inside an isolated process without altering installed files. The extra work and temporary array have constant size per pair. Ranking, sorting and the data-dependent allocations are unchanged. The [regression tests](../experiments/test_guard.py) cover sign, alternative, permutation, matrix inputs, interior values and an unrelated constant-input control. The [installed SciPy tests](results/scipy-tests.txt) can be run separately. Their timings vary.

```sh
python -m pip install pytest==9.2.0 hypothesis==6.177.1
python experiments/scipy_tests.py release
python experiments/scipy_tests.py candidate
```
