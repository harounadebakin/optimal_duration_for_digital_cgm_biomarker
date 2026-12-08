configfile: "config/config.yaml"
from snakemake.utils import validate
validate(config, "config/config.schema.yaml")
import yaml
with open("config/statistical_analysis.yaml") as sap_file:
    sap_settings = yaml.safe_load(sap_file)
validate(sap_settings, "config/statistical_analysis.schema.yaml")

rule all:
    input:
        "results/provenance/archive_verification.json",
        "results/audit",
        "results/phase3_feasibility",
        "results/preprocessing",
        "results/smoothing",
        "results/figures/phase4",
        "results/eda",
        "results/multilevel",
        "results/reliability",
        "results/estimator_refinement/readiness",
        "results/phase8",
        "results/phase9",
        "results/phase10",

include: "workflow/rules/audit.smk"
include: "workflow/rules/eda.smk"
include: "workflow/rules/integrity.smk"
include: "workflow/rules/multilevel.smk"
include: "workflow/rules/phase10.smk"
include: "workflow/rules/phase3_feasibility.smk"
include: "workflow/rules/phase8.smk"
include: "workflow/rules/phase9.smk"
include: "workflow/rules/preprocessing.smk"
include: "workflow/rules/reliability.smk"
include: "workflow/rules/smoothing.smk"
