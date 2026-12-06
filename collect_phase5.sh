#!/usr/bin/env bash
set -euo pipefail
cd "${1:?repository required}"
zipfile="$HOME/phase5-results.zip"; rm -f "$zipfile"
zip -qr "$zipfile" results/eda results/figures/phase5 results/reports/phase5.html R/functional_eda.R workflow/scripts/run_eda.R workflow/rules/eda.smk tests/testthat/test-eda.R analysis/05_functional_eda.qmd Snakefile
(cd "$HOME"; zip -q "$zipfile" phase5-execution.log)
unzip -tq "$zipfile"
