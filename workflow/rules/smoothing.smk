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

rule phase4_report:
    input:
        data='results/smoothing',
        report='analysis/04_smoothing.qmd',
        figures='results/figures/phase4'
    output:
        'results/reports/phase4.html'
    shell:
        'quarto render {input.report:q} --to html && mv analysis/04_smoothing.html {output:q}'
