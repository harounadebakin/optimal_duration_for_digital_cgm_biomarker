#!/usr/bin/env bash
set -euo pipefail
cd "${1:-$HOME/cgm-project}"
out="$HOME/phase4-refinement-results.zip"
rm -f "$out"
zip -q -r "$out" results/smoothing results/figures/phase4 workflow/scripts/plot_smoothing.R workflow/rules/smoothing.smk results/reports/phase4.html results/provenance/archive_verification.json R/smoothing.R tests/testthat/test-smoothing.R analysis/04_smoothing.qmd
zip -q -j "$out" "$HOME/phase4-refinement.log"
unzip -t "$out"
