rule dataset_audit:
    input:
        archive=config['archive'],
        verified='results/provenance/archive_verification.json',
        code='R/data_audit.R',
        runner='workflow/scripts/run_audit.R'
    output:
        directory('results/audit')
    log:
        'logs/execution/dataset_audit.log'
    shell:
        'Rscript --vanilla {input.runner:q} {input.archive:q} {output:q} > {log:q} 2>&1'
