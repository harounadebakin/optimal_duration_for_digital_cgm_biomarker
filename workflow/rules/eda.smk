rule functional_eda:
    input:
        data='results/smoothing', code='R/functional_eda.R', runner='workflow/scripts/run_eda.R'
    output:
        data=directory('results/eda'), figures=directory('results/figures/phase5')
    threads: 4
    shell:
        'OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 Rscript --vanilla {input.runner:q} {input.data:q} {output.data:q} {output.figures:q} {threads}'

rule phase5_report:
    input:
        data='results/eda', figures='results/figures/phase5', report='analysis/05_functional_eda.qmd'
    output: 'results/reports/phase5.html'
    shell:
        'quarto render {input.report:q} --to html && mv analysis/05_functional_eda.html {output:q}'
