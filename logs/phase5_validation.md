
# Phase 5 functional EDA validation

## Computational results

- R expectations passed: 83
- Failures, warnings and skips: 0
- Scientific figures: 10
- PNG exports: 10
- PDF exports: 10
- Figure dimensions: 3000 x 1800
- PNG resolution: approximately 300 DPI
- Scientific figure review completed

## Analytical results

- Libre participants: 42
- Libre daily functions: 408
- Dexcom participants: 42
- Dexcom daily functions: 378
- Matched participants: 41
- Matched participant-days: 369
- Matched functional grid rows: 35424

## Integrated descriptive variance

| Device | Representation | Between means | Within |
|---|---|---:|---:|
| Libre | Level | 1164.781452 | 638.194226 |
| Libre | Shape | 247.158721 | 556.023473 |
| Dexcom | Level | 1102.523896 | 692.896030 |
| Dexcom | Shape | 265.797005 | 596.171741 |

## Additional findings

- Matched Libre minus Dexcom mean difference:
  approximately -30.8508 mg/dL.
- All 96 pointwise mean device differences
  are negative.
- Centered residual cross-products are negative
  at all investigated calendar-day lags.
- All eight exported covariance matrices
  are symmetric.
- Exported eigenvalue sums agree with
  integrated variance summaries.

## Scientific limitations

- Participant mean covariance is not latent
  between-participant covariance.
- Centered residual cross-products are not
  unbiased latent autocovariance estimates.
- The cause of systematic device differences
  remains unverified.
- Biological clock-time preservation remains
  unverified.
- Device-specific glucose range documentation
  remains outstanding.
- Independent raw-to-grid verification
  remains outstanding.
- Full independent reconstruction of Phase 5
  outputs from Phase 4 inputs remains pending.
- Smoothing sensitivity is deferred to Phase 9.
- Publication figure refinements are deferred
  to Phase 10.
- No functional ICC or minimum monitoring
  duration has been estimated.

