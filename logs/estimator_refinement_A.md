# Estimator refinement — Stage A

Status: Fixed-rho numerical equivalence accepted.

## Computational benchmark

- Benchmark configurations: 24.
- Paired coordinate comparisons: 1,584.
- Individual parameter comparisons: 6,336.
- Original aggregate runtime: 159.147 seconds.
- Optimized aggregate runtime: 2.611 seconds.
- Measured speedup: 60.95x.
- Runtime reduction: 98.36%.
- All benchmark inputs derived from actual CGMacros data.

## Numerical equivalence

Maximum absolute discrepancies:

- Between variance: 2.427684e-05.
- Within variance: 6.915384e-05.
- Mean: 3.982803e-09.
- REML objective: 1.000444e-11.

All comparisons passed the predefined tolerance.

## Regression validation

- 2 Python tests passed.
- 124 R test expectations passed.
- No reported failures, warnings or skips.
- Incremental workflow reproducibility passed.

## Outstanding requirements

- Full shared-rho optimization equivalence.
- Bootstrap multiplicity equivalence.
- Independent estimator validation.
- Covariance model diagnostics.
- Multilevel FPCA benchmark.
- Parallel performance benchmarking.
- Scientific diagnostic figures.
- Bootstrap checkpointing and runtime pilot.

The original production estimator remains unchanged.
No final estimator acceptance is authorized.
