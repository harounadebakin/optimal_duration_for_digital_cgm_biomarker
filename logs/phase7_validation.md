# Phase 7 validation

Status: Provisional analytical implementation accepted.

## Verified deliverables

- 72 global functional ICC estimates.
- 6,912 pointwise functional ICC estimates.
- 36 empirical window summary records.
- 32 reliability threshold records.
- 12 PNG and 12 PDF scientific figures.
- PNG dimensions: 3000 x 1800 at 300 DPI.
- 12 distinct embedded PNG images in the HTML report.
- 124 R test expectations passed.
- Zero failures, warnings or skips in final R test run.
- Results archive integrity passed.
- Incremental workflow reproducibility passed.

## Independent numerical verification

Maximum absolute discrepancies:

- Temporal variance factor: 5.00e-16.
- Global functional ICC: 5.55e-16.
- Pointwise functional ICC: 1.33e-15.

## Preliminary scientific findings

AR(1) level functional ICC first reaches 0.90:

- Libre: 7 days.
- Dexcom: 8 days.

Independence model threshold crossings:

- Libre: 6 days.
- Dexcom: 7 days.

Nine-day AR(1) shape functional ICC:

- Libre: 0.74673.
- Dexcom: 0.76037.

These are provisional point estimates, not definitive
minimum monitoring durations.

## Outstanding requirements

- Independent REML estimator validation.
- Cross-coordinate covariance diagnostics.
- Temporal covariance model adequacy.
- Computational optimization before bootstrap.
- Independent empirical window reconstruction.
- Biological clock-time provenance.
- Simultaneous bootstrap confidence bounds.
- Final scientific acceptance.

## Interpretation safeguards

The descriptive window variance ratio is not latent ICC.
It can approach one mechanically as window counts decrease.

Disjoint-window RMSE compares the first two designated
nonoverlapping windows per eligible participant.

No definitive monitoring-duration claim is authorized.
