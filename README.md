# CGM Functional Reliability

Research question: how many consecutive CGM days reliably estimate a participant's expected 24-hour glucose profile? Primary metric: functional ICC. Phase 0 only; no empirical results.

## Quick start

Use Linux x86-64 (Windows users can use WSL2). Install Pixi, then place the exact uploaded archive at `data/raw/cgmacros(1).zip`. The data are not bundled or downloaded automatically.

```bash
pixi run reproduce
```

At this checkpoint the command targets archive verification and the Phase 0 report only. The complete scientific pipeline will be added sequentially. The Pixi lockfile could not be generated in the authoring environment; first resolve with `pixi lock`, review and commit the resulting lockfile, then validate with `pixi run --locked reproduce`. Dependency availability is not yet verified. Docker intentionally requires a lockfile.

See [reproduction guide](docs/reproducibility.qmd), [workflow](docs/workflow.qmd), [data policy](data/README.md), and [execution record](logs/phase0_validation.md). No simulation or external empirical dataset is permitted. Code license approval is pending.
