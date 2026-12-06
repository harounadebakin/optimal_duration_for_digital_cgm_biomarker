rule phase2_report:
    input:
        sap="analysis/02_statistical_analysis_plan.qmd",
        settings="config/statistical_analysis.yaml",
        schema="config/statistical_analysis.schema.yaml",
        bibliography="references/references.bib",
        audit="results/audit"
    output:
        "results/reports/phase2.html"
    shell:
        """
        mkdir -p results/reports
        quarto render {input.sap:q} --to html
        mv analysis/02_statistical_analysis_plan.html {output:q}
        """
