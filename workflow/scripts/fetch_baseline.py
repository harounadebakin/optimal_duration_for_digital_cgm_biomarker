import hashlib, sys, zipfile
from pathlib import Path
p=Path(sys.argv[1]); expected=sys.argv[2].lower()
assert len(expected)==64 and hashlib.sha256(p.read_bytes()).hexdigest()==expected, 'Baseline checksum mismatch'
names={'phase8/inference.csv','phase8/decision.csv','phase8/agreement_summary.csv','phase9/inference.csv','phase9/decisions.csv','phase9/curves.csv','phase9/agreement_summary.csv','phase10/trace_benchmark.csv'}
with zipfile.ZipFile(p) as z:
    assert len(z.namelist())==8 and set(z.namelist())==names and z.testzip() is None
    for n in sorted(names):
        out=Path('validation/baseline')/n; out.parent.mkdir(parents=True,exist_ok=True); out.write_bytes(z.read(n))
