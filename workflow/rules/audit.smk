rule dataset_audit:
    input:
        archive=config['archive'],
        verified='results/provenance/archive_verification.json',
        code='R/data_audit.R',
        runner='workflow/scripts/run_audit.R'
    output:
        directory('results/audit')
    log:
        'logs/execution/dataset_audit.log'
    shell:
        'Rscript --vanilla {input.runner:q} {input.archive:q} {output:q} > {log:q} 2>&1'

rule phase1_report:
    input:
        audit='results/audit',
        notebook='analysis/01_data_audit.qmd',
        project='_quarto.yml'
    output:
        'results/reports/phase1.html'
    log:
        'logs/execution/phase1_report.log'
    shell:
        'quarto render {input.notebook:q} --to html > {log:q} 2>&1 && mkdir -p results/reports && cp analysis/01_data_audit.html {output:q}'
