#!/usr/bin/env bash
set -euo pipefail
cd "${1:?repo}"
rm -f "$HOME/phase6-results.zip"
zip -qr "$HOME/phase6-results.zip" results/multilevel results/figures/phase6 results/reports/phase6.html R/multilevel.R workflow/scripts/run_multilevel.R workflow/rules/multilevel.smk tests/testthat/test-multilevel.R analysis/06_multilevel.qmd
cd "$HOME"
zip -q phase6-results.zip phase6-execution.log
