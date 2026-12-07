import csv, math, subprocess, sys
from pathlib import Path
from collections import defaultdict
from statistics import mean

def read(path):
    with open(path, newline='') as f: return list(csv.DictReader(f))

subprocess.run([sys.executable,'workflow/scripts/validate_inference.py'],check=True)
p=Path('results')
primary=read(p/'phase8/inference.csv')
assert [int(r['D']) for r in primary]==list(range(1,10))
assert not any(all(float(r['lower_simultaneous'])>=.9 for r in primary[d:]) for d in range(9))
assert read(p/'phase8/decision.csv')[0]['minimum']=='NA'
for r in read(p/'phase9/decisions.csv'):
    assert r['minimum']=='NA'
    assert float(r['lower9'])<.9
for stage in ('phase8','phase9'):
    rows=read(p/stage/'agreement_summary.csv')
    source=read(p/stage/('agreement.csv' if stage=='phase8' else 'agreement_participant.csv'))
    groups=defaultdict(list)
    for r in source: groups[(r.get('device',''),r['D'])].append(r)
    for r in rows:
        a=groups[(r.get('device',''),r['D'])]
        assert len(a)==int(r['n'])
        assert len({x['subject'] for x in a})==len(a)
        for k in ('rmse','mae'):
            assert math.isclose(mean(float(x[k]) for x in a),float(r[k]),abs_tol=1e-9)
        assert float(r['rmse'])>=float(r['mae'])>=0
trace=read(p/'phase10/trace_benchmark.csv')
assert len(trace)==36
for r in trace:
    b=max(0,float(r['VB']));w=float(r['VW']);d=int(r['D'])
    assert w>=0 and 1<=d<=9
    assert math.isclose(float(r['ficc']),b/(b+w/d),abs_tol=1e-12)
print('PASS: duration decisions, participant-balanced agreement summaries, trace ratios')
