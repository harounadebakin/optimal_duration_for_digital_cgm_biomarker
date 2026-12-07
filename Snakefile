configfile: "config/config.yaml"
from snakemake.utils import validate
validate(config, "config/config.schema.yaml")
import yaml
with open("config/statistical_analysis.yaml") as sap_file:
    sap_settings = yaml.safe_load(sap_file)
validate(sap_settings, "config/statistical_analysis.schema.yaml")

rule all:
    input:
        "results/reports/phase10.html",
        "results/reports/phase9.html",
        "results/reports/phase8.html",
        "results/provenance/archive_verification.json",
        "results/reports/phase0.html",
        "results/reports/phase1.html",
        "results/reports/phase2.html",
        "results/phase3_feasibility",
        "results/reports/phase3.html",
        "results/reports/phase4.html",
        "results/reports/phase5.html",
        "results/reports/phase6.html",
        "results/reports/phase7.html"

include: "workflow/rules/integrity.smk"
include: "workflow/rules/reporting.smk"

include: "workflow/rules/audit.smk"
include: "workflow/rules/statistical_analysis_plan.smk"
include: "workflow/rules/phase3_feasibility.smk"

include: "workflow/rules/preprocessing.smk"

include: "workflow/rules/smoothing.smk"

include: "workflow/rules/eda.smk"

include: "workflow/rules/multilevel.smk"

include: "workflow/rules/reliability.smk"

include: "workflow/rules/phase8.smk"

include: "workflow/rules/phase9.smk"

include: "workflow/rules/phase10.smk"
