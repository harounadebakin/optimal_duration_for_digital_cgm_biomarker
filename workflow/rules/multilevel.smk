rule multilevel:
    input: data='results/smoothing', code='R/multilevel.R', runner='workflow/scripts/run_multilevel.R', eda='results/eda'
    output: data=directory('results/multilevel'), figures=directory('results/figures/phase6')
    threads: 64
    shell: 'OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 Rscript --vanilla {input.runner:q} {input.data:q} {output.data:q} {output.figures:q} {threads}'
