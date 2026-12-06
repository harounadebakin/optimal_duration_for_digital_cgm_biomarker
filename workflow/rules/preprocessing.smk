rule preprocessing:
    input:
        archive=config['archive'],
        audit='results/phase3_feasibility',
        settings='config/statistical_analysis.yaml',
        code='R/preprocessing.R',
        runner='workflow/scripts/run_preprocessing.R'
    output:
        directory('results/preprocessing')
    shell:
        'Rscript --vanilla {input.runner:q} {input.archive:q} {output:q} {input.audit:q}/daily.csv'

rule phase3_report:
    input:
        data='results/preprocessing',
        report='analysis/03_preprocessing.qmd'
    output:
        'results/reports/phase3.html'
    shell:
        'quarto render {input.report:q} --to html && mv analysis/03_preprocessing.html {output:q}'
