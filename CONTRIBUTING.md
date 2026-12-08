# Contributing

Thank you for helping. This is a research project on the functional reliability of continuous glucose monitoring (CGM) profiles, so the contribution process is simple:

1. Open an issue describing the problem or idea before making substantial changes.
2. Fork the repository, create a branch, and run `pixi run --locked test-python` and `pixi run --locked test-r`. Where authorized data access and sufficient computing resources are available, check that `pixi run --locked reproduce` completes successfully.
3. Open a pull request describing your changes, their rationale and validation results. Required checks must pass before merging.

Please keep raw data, participant-level derived data, generated results and bootstrap checkpoints out of Git. The original CGMacros archive is acquired and verified by `workflow/scripts/acquire_data.py`. Follow the data-use requirements in `data/README.md`.

Commit `pixi.toml` and `pixi.lock` together when changing dependencies. Document methodological changes and their rationale in `docs/`, and update the relevant tests and documentation. Do not silently change statistical assumptions, analysis settings or reported results.
