# Reproduction

Linux x86-64 with Pixi. Obtain authorized access to the exact original archive and place it at `data/raw/cgmacros(1).zip`. SHA-256: `9279358e4084a56a27ccb2ab75e9dc3e46033ca381300fc51d2c9f0db3d2a30a`. Do not substitute a different archive.

```sh
pixi install --locked
pixi run --locked dry-run
pixi run --locked test-python
CGM_CORES=2 OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 MKL_NUM_THREADS=1 BLIS_NUM_THREADS=1 TZ=Asia/Dubai pixi run --locked snakemake --cores 2 --rerun-incomplete
pixi run --locked reproduce
pixi run --locked test
pixi run --locked python workflow/scripts/validate_closure.py
pixi run --locked python workflow/scripts/compare_release.py
```

The last command requires the eight authorized private reference tables under `validation/baseline/`. The workflow generates 6,000 production bootstrap replicates and computational figures. Private Quarto reports are not targets. Allow several hours. Source checks run without the archive; full hosted reproduction is opt-in and restricted to a private repository pending authorization. Set `CGM_REPRODUCE=true` only after approval, and set Actions secrets `CGM_ARCHIVE_URL`, `CGM_BASELINE_URL`, `CGM_BASELINE_SHA256` for authorized HTTPS downloads. No dataset or output artifacts are uploaded. Six-hour timeout is unverified. Once the repository becomes public the full hosted job is disabled by design; authorized local reproduction remains possible. A public hosted workflow requires a separate authorization and security review. No clean reproduction success is claimed yet.
