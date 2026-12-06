rule multilevel:
    input: data='results/smoothing', code='R/multilevel.R', runner='workflow/scripts/run_multilevel.R', eda='results/eda'
    output: data=directory('results/multilevel'), figures=directory('results/figures/phase6')
    threads: 64
    shell: 'OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 Rscript --vanilla {input.runner:q} {input.data:q} {output.data:q} {output.figures:q} {threads}'
rule phase6_report:
    input: data='results/multilevel', figures='results/figures/phase6', report='analysis/06_multilevel.qmd'
    output: 'results/reports/phase6.html'
    shell: 'quarto render {input.report:q} --to html && mv analysis/06_multilevel.html {output:q}'
