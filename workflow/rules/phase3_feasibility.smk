rule phase3_feasibility:
    input:
        archive=config['archive'],
        verified='results/provenance/archive_verification.json',
        settings='config/statistical_analysis.yaml',
        code='workflow/scripts/phase3_feasibility.py'
    output:
        directory('results/phase3_feasibility')
    shell:
        'python {input.code:q} --archive {input.archive:q} --out {output:q}'
