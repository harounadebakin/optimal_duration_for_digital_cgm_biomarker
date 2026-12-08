rule phase10_readiness:
    input: smooth='results/smoothing', code='workflow/scripts/regenerate_mfpca.R'
    output: directory('results/estimator_refinement/readiness')
    shell: 'OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 Rscript --vanilla {input.code:q}'
rule phase10_analysis:
    input: p8='results/phase8', p9='results/phase9', smooth='results/smoothing', code='workflow/scripts/phase10.R', checks='workflow/scripts/validate_inference.py', recovery='workflow/scripts/recovery_probe.py', probe='workflow/scripts/recovery_probe.R'
    output: directory('results/phase10')
    shell: 'OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 Rscript --vanilla {input.code:q} && python {input.checks:q} >> results/phase10/validation.txt && OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 python {input.recovery:q} >> results/phase10/validation.txt'
