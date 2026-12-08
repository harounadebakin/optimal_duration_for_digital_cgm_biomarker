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
