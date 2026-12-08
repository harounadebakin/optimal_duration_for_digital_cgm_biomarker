# Numerical validation

Eight aggregate reference CSVs are maintained privately in `baseline/` until authorized for release. The comparison script requires all eight and checks headers, row order and values (relative tolerance 1e-5, absolute tolerance 1e-6). The separate closure validator checks internal numerical consistency. A missing baseline is not a successful comparison.
