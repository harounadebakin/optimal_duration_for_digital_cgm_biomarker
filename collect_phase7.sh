#!/usr/bin/env bash
set -euo pipefail
cd "${1:?repo}"
rm -f "$HOME/phase7-results.zip"
zip -qr "$HOME/phase7-results.zip" results/reliability results/figures/phase7 results/reports/phase7.html R/reliability.R workflow/scripts/run_reliability.R workflow/rules/reliability.smk tests/testthat/test-reliability.R analysis/07_reliability.qmd
cd "$HOME"; zip -q phase7-results.zip phase7-execution.log
