#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
out=../../.lake/paper
mkdir -p "$out"
export SOURCE_DATE_EPOCH=1787270400
export FORCE_SOURCE_DATE=1
for pass in 1 2 3; do
    pdflatex -halt-on-error -interaction=nonstopmode -output-directory="$out" main.tex > "$out/pass-$pass.txt" ||
        { tail -40 "$out/pass-$pass.txt"; exit 1; }
done
if grep -E 'Overfull|undefined references|undefined citations|LaTeX Warning|Rerun to' "$out/main.log"; then
    exit 1
fi
printf '%s\n' "Manuscript in .lake/paper/main.pdf"
