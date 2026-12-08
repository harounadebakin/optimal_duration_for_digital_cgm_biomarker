rule reliability:
    input: model='results/multilevel', smooth='results/smoothing', code='R/reliability.R', runner='workflow/scripts/run_reliability.R'
    output: data=directory('results/reliability'), figures=directory('results/figures/phase7')
    shell: 'OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 Rscript --vanilla {input.runner:q} {input.model:q} {input.smooth:q} {output.data:q} {output.figures:q}'
