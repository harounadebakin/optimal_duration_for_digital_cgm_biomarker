configfile: "config/config.yaml"
from snakemake.utils import validate
validate(config, "config/config.schema.yaml")

rule all:
    input:
        "results/provenance/archive_verification.json",
        "results/reports/phase0.html",
        "results/reports/phase1.html"

include: "workflow/rules/integrity.smk"
include: "workflow/rules/reporting.smk"

include: "workflow/rules/audit.smk"
