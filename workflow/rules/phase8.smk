rule phase8_analysis:
    input: smooth='results/smoothing', reliability='results/reliability', code='R/phase8.R', optimized='R/optimized_bcd.R', model='R/multilevel.R', runner='workflow/scripts/run_phase8.R', readiness='results/estimator_refinement/readiness'
    output: data=directory('results/phase8'), figures=directory('results/figures/phase8')
    threads: 2
    shell: 'CGM_CORES={threads} OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 MKL_NUM_THREADS=1 BLIS_NUM_THREADS=1 Rscript --vanilla {input.runner:q}'
rule phase8_report:
    input: data='results/phase8', figures='results/figures/phase8', report='analysis/08_inference.qmd'
    output: 'results/reports/phase8.html'
    shell: 'quarto render {input.report:q} --to html && mv analysis/08_inference.html {output:q}'
