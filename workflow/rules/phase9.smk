rule phase9_analysis:
    input: smooth='results/smoothing', primary='results/phase8', preprocessing='results/preprocessing', runner='workflow/scripts/run_phase9.R', code='R/phase8.R', optimized='R/optimized_bcd.R', model='R/multilevel.R'
    output: data=directory('results/phase9'), figures=directory('results/figures/phase9')
    threads: 2
    shell: 'CGM_CORES={threads} OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 MKL_NUM_THREADS=1 BLIS_NUM_THREADS=1 Rscript --vanilla {input.runner:q}'
rule phase9_report:
    input: data='results/phase9', figures='results/figures/phase9', report='analysis/09_sensitivity.qmd'
    output: 'results/reports/phase9.html'
    shell: 'quarto render {input.report:q} --to html && mv analysis/09_sensitivity.html {output:q}'
