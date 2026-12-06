#!/usr/bin/env bash
set -euo pipefail
cd "${1:-$HOME/cgm-project}"
zip -q -r "$HOME/phase4-results.zip" results/smoothing results/reports/phase4.html results/provenance/archive_verification.json
zip -q -j "$HOME/phase4-results.zip" "$HOME/phase4-execution.log"
unzip -t "$HOME/phase4-results.zip"
