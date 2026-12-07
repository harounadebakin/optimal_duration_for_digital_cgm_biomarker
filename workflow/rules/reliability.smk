rule reliability:
    input: model='results/multilevel', smooth='results/smoothing', code='R/reliability.R', runner='workflow/scripts/run_reliability.R'
    output: data=directory('results/reliability'), figures=directory('results/figures/phase7')
    shell: 'OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 Rscript --vanilla {input.runner:q} {input.model:q} {input.smooth:q} {output.data:q} {output.figures:q}'
rule phase7_report:
    input: data='results/reliability', figures='results/figures/phase7', report='analysis/07_reliability.qmd'
    output: 'results/reports/phase7.html'
    shell: 'quarto render {input.report:q} --to html && mv analysis/07_reliability.html {output:q}'
