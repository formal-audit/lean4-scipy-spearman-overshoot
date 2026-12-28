#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
export OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 PYTHONDONTWRITEBYTECODE=1
python3 scripts/check_sync.py
python3 experiments/replay.py | diff -u docs/results/replay.txt -
python3 experiments/test_guard.py
python3 experiments/figure.py | diff -u docs/figures/ranks.svg -
