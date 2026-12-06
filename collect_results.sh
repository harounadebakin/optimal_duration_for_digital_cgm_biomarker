#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
out=$(mktemp -d "$HOME/cgm-phase3-review.XXXXXX")
zip -q -r "$out/phase3-results.zip" results/preprocessing results/phase3_feasibility results/reports/phase3.html results/provenance
printf '%s\n' "$out/phase3-results.zip"
