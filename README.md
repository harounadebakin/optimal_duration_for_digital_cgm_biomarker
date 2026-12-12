[![DOI](https://sandbox.zenodo.org/badge/github/1477411527.svg)](https://handle.test.datacite.org/10.5072/zenodo.656761)

# CGM functional reliability

This study utilizes functional data analysis to investigate continuous glucose monitoring (CGM) profiles
from the CGMacros dataset. 

Question: How many consecutive days of CGM are needed to obtain a reliable estimate of a participant's glucose profile?


The methodology of the study ensures robustness to the device, functional representation and statistical
model used. The analysis uses R (`fda` and `refund`), functional smoothing, multilevel
functional modelling and the functional intraclass correlation coefficient
(fICC). Reliability is evaluated over one to nine consecutive eligible days,
with uncertainty quantified using participant-level bootstrap resampling.
The analysis concerns released-time glucose profiles rather than confirmed
biological clock-time profiles or clinical monitoring recommendations.

Author: Damilare H Adebakin (Mohamed Bin Zayed University of Artificial Intelligence).

## Publication

None yet. The associated manuscript is in preparation. The dataset is described
in Das et al. (2025), *Scientific Data* 12:1557,
<https://doi.org/10.1038/s41597-025-05851-7>.

## Reproduce the results

Both methods require authorized access to the exact CGMacros archive described
below and an internet connection for initial downloads. No separate R or Python
installation is needed.

### Platform compatibility

| Operating system | Reproduction method |
|---|---|
| Linux (x86-64) | Pixi or Docker |
| Windows (x86-64) | Pixi via Ubuntu/WSL2 or Docker Desktop |
| macOS (Intel and Apple Silicon) | Docker Desktop |

**Why Docker on macOS?** The locked Pixi environment targets `linux-64`.
Native Apple Silicon (`osx-arm64`) dependency resolution failed because
`r-refund` requires `r-rlrsim` (RLRsim), for which no compatible candidate
was found in the configured Conda channels under R 4.5.

### Option 1: Pixi (Linux and Windows WSL2)

Install [Pixi](https://pixi.prefix.dev/latest/) (version 0.84.2 was used
for the container build). From the cloned repository root, run:

```bash
pixi run --locked reproduce
```

### Option 2: Docker Desktop (macOS and Windows; Docker also works on Linux)

Install and start [Docker Desktop](https://www.docker.com/products/docker-desktop/)
(or Docker Engine on Linux). From the cloned repository root, in a Bash or
Zsh terminal, run:

```bash
mkdir -p data/raw results && docker run --rm --platform linux/amd64 \
    --mount "type=bind,source=$PWD/data/raw,target=/project/data/raw" \
    --mount "type=bind,source=$PWD/results,target=/project/results" \
    ghcr.io/harounadebakin/cgm-functional-reliability:1.0.1
```

On Windows, use a WSL2 terminal with Docker integration enabled.
The `--platform linux/amd64` flag selects the original Linux architecture,
using emulation on Apple Silicon. The registry command requires access to
version 1.0.1; if unavailable, build or load the image locally as described below.

### What the reproduction command does

Both methods use the software versions in `pixi.lock`, automatically acquire
and verify the original CGMacros archive if missing, and execute the Snakemake
workflow. A valid existing archive is reused; invalid or corrupted archives
are rejected before scientific computation begins. The workflow regenerates
analysis outputs and figures in `results/`, including 2,000 primary and 4,000
sensitivity bootstrap replicates.

**Validation status:** Local scientific validation and Docker smoke testing
have been completed. Independent clean-environment reproduction and macOS
container execution remain to be validated.

### Other workflow commands

Other entry points: `pixi run --locked verify` (archive integrity),
`pixi run --locked dry-run` (workflow planning), `pixi run --locked test`
(automated tests), `pixi run --locked lint` (workflow linting),
`pixi run --locked dag` (dependency graph), and `pixi task list` (all tasks).
See [docs/reproducibility.md](docs/reproducibility.md) for the complete
reproduction and numerical validation procedure.

### Build or load the Docker image locally

A Linux AMD64 container image can be built from the root-level `Dockerfile`:

```bash
docker build --platform linux/amd64 -f Dockerfile \
    -t cgm-functional-reliability:1.0.1 .
```

Version 1.0.0 was built successfully using Pixi 0.84.2 and published to
GitHub Container Registry. Version 1.0.1 adds automated data acquisition.
An offline image archive, when supplied, can be loaded without reinstalling
dependencies:

```bash
docker load -i cgm-functional-reliability_1.0.1.tar.gz
```

After building or loading the image, run:

```bash
mkdir -p data/raw results && docker run --rm --platform linux/amd64 \
    --mount "type=bind,source=$PWD/data/raw,target=/project/data/raw" \
    --mount "type=bind,source=$PWD/results,target=/project/results" \
    cgm-functional-reliability:1.0.1
```

The image's default entrypoint runs the reproduction workflow. The dataset
is not bundled in the image; authorized data are acquired automatically or
reused from the mounted raw-data directory.

## Hardware

Local scientific development and validation were performed on Windows using
Ubuntu through WSL2, with approximately 4 GB of allocated RAM and 12 logical
CPU cores. The Linux AMD64 Docker image was successfully built on 2026-12-08;
Docker reported 3.34 GB disk usage and 867 MB content size for the image.
The exact raw archive is 47,966,662 bytes (approximately 48 MB).

## Outputs

| Path | Content |
|------|---------|
| `results/provenance/archive_verification.json` | Raw archive integrity verification |
| `results/audit/` | Dataset audit and quality checks |
| `results/phase3_feasibility/` | Preprocessing feasibility assessment |
| `results/preprocessing/` | Eligible daily glucose profiles and preprocessing outputs |
| `results/smoothing/` | Functional representations and smoothing diagnostics |
| `results/figures/phase4/` | Functional smoothing figures |
| `results/eda/` | Functional exploratory data analysis |
| `results/multilevel/` | Multilevel functional modelling outputs |
| `results/reliability/` | Functional reliability estimates across monitoring durations |
| `results/estimator_refinement/readiness/` | Estimator readiness and supporting diagnostics |
| `results/phase8/` | Primary bootstrap inference and agreement analysis |
| `results/phase9/` | Robustness and sensitivity analyses |
| `results/phase10/` | Final computational summaries, validation and figures |
| `results/phase8_checkpoints/` | 2,000 primary bootstrap checkpoints |
| `results/phase9_focused_checkpoints/` | 4,000 sensitivity bootstrap checkpoints |

Local validation passed 161 R test expectations and two Python tests, and
all eight aggregate reference tables matched in the local numerical
comparison. The reference tables are maintained privately pending release
authorization; see [validation/README.md](validation/README.md).

## Data

CGMacros: a scientific dataset for personalized nutrition and diet monitoring,
PhysioNet, version 1.0.0, <https://doi.org/10.13026/3z8q-x658>.

The sole empirical input to this analysis is the supplied archive
`cgmacros(1).zip`. Do not substitute a different archive
without separately validating its provenance and compatibility.

Expected SHA-256:

```text
9279358e4084a56a27ccb2ab75e9dc3e46033ca381300fc51d2c9f0db3d2a30a
```

The exact research archive is available through
[Google Drive](https://drive.google.com/file/d/1NlBCxULJwwOeYYUlS4Rfc-8DehlLkoCM/view?usp=sharing),
subject to applicable data-access and licensing terms.

The acquisition task automatically downloads the archive to
`data/raw/cgmacros(1).zip` and verifies its original SHA-256
checksum. The Google Drive archive has been verified to match
the original research archive byte-for-byte.

Data acquisition can also be executed independently:

```bash
pixi run --locked acquire-data
```

An alternative authorized gdown-compatible URL can be supplied using
the `CGM_ARCHIVE_URL` environment variable. Any alternative
archive must pass the same integrity checks. The data policy and checksum are documented in `data/README.md`
and `data/metadata/checksums.sha256`. Raw data and participant-level derived
data are not distributed with the current source tree. Dataset access and
redistribution are subject to the applicable data-use terms.

## License

The original software and analysis code in this repository are licensed under the [MIT License](LICENSE).

The CGMacros dataset distributed through PhysioNet is licensed separately under the [Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International License (CC BY-NC-SA 4.0)](https://creativecommons.org/licenses/by-nc-sa/4.0/).

Original dataset: https://doi.org/10.13026/3z8q-x658

Associated publication: https://doi.org/10.1038/s41597-025-05851-7

## Repository contents

| Path | Content |
|------|---------|
| `R/` | Statistical and functional data analysis code |
| `config/` | Workflow configuration and statistical analysis settings |
| `data/` | Data policy and archive checksum metadata |
| `docs/` | Reproduction instructions |
| `references/` | Scientific references |
| `tests/` | Python and R automated tests |
| `validation/` | Numerical validation documentation |
| `workflow/rules/` | Snakemake workflow rules |
| `workflow/scripts/` | Analysis and validation scripts |
| `.github/workflows/` | Continuous integration and authorized hosted reproduction |
| `Snakefile` | Main computational workflow |
| `pixi.toml`, `pixi.lock` | Software requirements and locked dependency environment |
| `Dockerfile` | Container build instructions |

See [docs/reproducibility.md](docs/reproducibility.md) for execution details.

## Cite

See [CITATION.cff](CITATION.cff) (GitHub: "Cite this repository"). The associated
publication citation will be added when available.

## Contact

Questions and problems: open an issue on GitHub. Contributions: see
[CONTRIBUTING.md](CONTRIBUTING.md). Please ensure to follow the code of conduct: see
[CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md).
