# Project structure

| Folder / File | What goes in it | Rule |
|---|---|---|
| `data/raw/` | Original CGMacros archive, automatically downloaded by `workflow/scripts/acquire_data.py` | Not committed; original archive must remain unchanged |
| `data/interim/` | Intermediate data, where applicable | Generated, not committed |
| `data/processed/` | Processed data and derived glucose profiles, where applicable | Generated, not committed |
| `data/metadata/` | Dataset integrity checksums | Committed |
| `data/README.md` | Data sources, acquisition instructions and data-use policy | Committed |
| `R/` | Functional data analysis, smoothing, multilevel modelling, reliability estimation and statistical inference functions | Committed |
| `config/` | Workflow settings, statistical analysis configuration and validation schemas | Committed |
| `workflow/rules/` | Modular Snakemake rules | Committed |
| `workflow/scripts/` | Data acquisition, preprocessing, analysis, bootstrapping, visualization and validation scripts | Committed |
| `tests/` | Automated Python and R tests | Committed |
| `validation/` | Numerical validation documentation and comparison procedures | Documentation committed; private reference tables excluded |
| `references/` | Scientific references supporting the analysis | Committed, subject to redistribution rights |
| `results/` | Analytical outputs, reliability estimates, sensitivity analyses, figures, tables and bootstrap checkpoints | Rebuilt by the workflow, not committed |
| `docs/` | Reproducibility instructions and technical documentation | Committed |
| `containers/` | Portable Docker image archives and SHA-256 checksums | Generated, not committed |
| `.github/workflows/` | Continuous integration, source checks and authorized hosted reproduction | Committed |
| `Snakefile` | Main Snakemake computational workflow | Committed |
| `pixi.toml` | Software dependencies, environment configuration and executable tasks | Committed |
| `pixi.lock` | Exact locked software dependencies and builds | Committed |
| `Dockerfile` | Container build instructions using a digest-pinned Pixi base image and locked dependencies | Committed |
| `.dockerignore` | Docker build exclusions for research data and generated outputs | Committed |
| `.gitignore` | Git exclusions for research data, generated outputs, environments and container archives | Committed |
| `README.md` | Project overview, reproduction instructions and repository documentation | Committed |
| `CITATION.cff` | Software citation metadata, author information, ORCID, release version and dataset reference | Committed |
| `LICENSE` | MIT licence governing original software | Committed |
| `CONTRIBUTING.md` | Contribution guidelines | Committed |
| `CODE_OF_CONDUCT.md` | Standards for participation and collaboration | Committed |

Commit source code, configuration, documentation and reproducibility metadata. Keep research data and generated outputs outside the tracked source tree. Rebuild computational outputs using `pixi run --locked reproduce` and generate container archives separately using Docker.

The `data/interim/` and `data/processed/` entries describe protected locations.
