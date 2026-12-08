rule smoothing:
    input:
        data='results/preprocessing',
        code='R/smoothing.R',
        runner='workflow/scripts/run_smoothing.R'
    output:
        directory('results/smoothing')
    shell:
        'Rscript --vanilla {input.runner:q} {input.data:q} {output:q}'

rule phase4_figures:
    input:
        data='results/smoothing',
        code='R/smoothing.R',
        runner='workflow/scripts/plot_smoothing.R'
    output:
        directory('results/figures/phase4')
    shell:
        'Rscript --vanilla {input.runner:q} {input.data:q} {output:q}'
