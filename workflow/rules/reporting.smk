rule phase0_report:
    input:
        verification="results/provenance/archive_verification.json",
        notebook="analysis/00_infrastructure.qmd",
        project="_quarto.yml"
    output:
        "results/reports/phase0.html"
    log:
        "logs/execution/phase0_report.log"
    shell:
        "quarto render {input.notebook:q} --to html > {log:q} 2>&1 && mkdir -p results/reports && cp analysis/00_infrastructure.html {output:q}"
