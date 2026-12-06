
## Phase 4 refinement validation

- Candidate configurations evaluated: 264
- Python tests passed: 2
- R expectations passed: 41
- Failures, warnings and skips: 0
- Scientific figures: 17
- PNG exports: 17
- PDF exports: 17
- PNG dimensions: 3000 x 1800
- PNG resolution: approximately 300 DPI
- Fitted grid rows: 150912
- Functional coordinate values: 104538

### Selected representations

| Device | Basis | K | Scaled lambda | CV RMSE |
|---|---|---:|---:|---:|
| Libre | Spline | 72 | 0.03 | 22.575452 |
| Libre | Fourier | 61 | 10 | 23.149040 |
| Dexcom | Spline | 60 | 3 | 26.970903 |
| Dexcom | Fourier | 73 | 30 | 27.002456 |

### Scientific limitations

- Libre spline and Dexcom Fourier selected
  the upper basis dimension boundary.
- Smoothing sensitivity must be evaluated
  before final functional ICC conclusions.
- Original 48-dimensional spline settings
  will be retained for sensitivity analysis.
- Biological clock-time preservation remains
  unverified.
- Device-specific glucose range documentation
  remains outstanding.
- Independent raw-to-grid verification
  remains outstanding.
- Publication figure refinements are deferred
  to Phase 10.
- No functional ICC or minimum monitoring
  duration has yet been estimated.

