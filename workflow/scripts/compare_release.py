"""Compare aggregate release tables against observed Phase 10 baseline."""
import csv, math
from pathlib import Path
from itertools import zip_longest
root=Path('validation/baseline'); failures=[]; count=0
for a in sorted(root.rglob('*.csv')):
    b=Path('results')/a.relative_to(root)
    with a.open(newline='') as fa,b.open(newline='') as fb:
        ra,rb=csv.reader(fa),csv.reader(fb)
        if next(ra)!=next(rb): raise SystemExit(f'Header mismatch: {b}')
        for i,(x,y) in enumerate(zip_longest(ra,rb),2):
            if x is None or y is None or len(x)!=len(y): raise SystemExit(f'Shape mismatch: {b}')
            for j,(u,v) in enumerate(zip(x,y),1):
                if u==v: continue
                try: ok=math.isclose(float(u),float(v),rel_tol=1e-5,abs_tol=1e-6)
                except ValueError: ok=False
                if not ok: failures.append((str(b),i,j))
        count+=1
    print('Compared',b)
if count!=8 or failures: raise SystemExit(f'{count} tables; mismatches: {failures[:20]}')
print('PASS: eight aggregate baseline tables')
