rule verify_archive:
    input:
        archive=config["archive"],
        code="workflow/scripts/verify_archive.py",
        config="config/config.yaml"
    output:
        "results/provenance/archive_verification.json"
    params:
        sha=config["sha256"]
    log:
        "logs/execution/verify_archive.log"
    shell:
        "python {input.code:q} {input.archive:q} {params.sha:q} {output:q} > {log:q} 2>&1"
