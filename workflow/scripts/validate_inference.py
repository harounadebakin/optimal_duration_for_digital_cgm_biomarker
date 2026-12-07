import csv, math
from pathlib import Path
from statistics import quantiles

def read(p):
    with open(p) as f:return list(csv.DictReader(f))
def check(b,t,lower):
    t=sorted(t,key=lambda r:int(r['D'])); assert len(t)==9 and len(b)==2000
    assert sorted(int(float(r['replicate'])) for r in b)==list(range(1,2001))
    est=[float(r['estimate']) for r in t]; H=[]
    for row in b:
        rho,B,W=map(float,(row['rho'],row['VB'],row['VW'])); assert B>=0 and W>=0 and abs(rho)<1
        h=[float(row[f'D{d}']) for d in range(1,10)]; H.append(h)
        for d,v in enumerate(h,1):
            a=sum(rho**abs(i-j) for i in range(d) for j in range(d))/d**2
            assert 0<=v<=1 and abs(v-B/(B+a*W))<1e-10
    q=max(0,sorted(max(v-e for v,e in zip(h,est)) for h in H)[math.ceil(.95*len(H))-1])
    for j,r in enumerate(t):
        assert abs(float(r[lower])-max(0,est[j]-q))<1e-10
        lo,hi=quantiles([h[j] for h in H],n=40,method='inclusive')[0::38]
        assert abs(lo-float(r.get('lo',r.get('lower_pointwise'))))<1e-10
        assert abs(hi-float(r.get('hi',r.get('upper_pointwise'))))<1e-10
    return [d for d in range(1,10) if all(float(r[lower])>=.9 for r in t[d-1:])]
p=Path('results'); b=read(p/'phase8/bootstrap.csv'); t=read(p/'phase8/inference.csv'); check(b,t,'lower_simultaneous')
b=read(p/'phase9/bootstrap.csv'); t=read(p/'phase9/inference.csv')
for tag in sorted({r['tag'] for r in b}):check([r for r in b if r['tag']==tag],[r for r in t if r['tag']==tag],'lower')
a=read(p/'phase8/agreement.csv'); dif=read(p/'phase8/agreement_pointwise.csv'); groups={}
for r in dif:groups.setdefault((r['subject'],r['D']),[]).append(float(r['difference']))
for r in a:
    e=groups[r['subject'],r['D']]; assert len(e)==96
    for k,v in [('rmse',math.sqrt(sum(x*x for x in e)/96)),('mae',sum(map(abs,e))/96),('maxdev',max(map(abs,e)))]:assert abs(float(r[k])-v)<1e-9
print('PASS: 6000 bootstrap curves, three bands and percentile intervals, Phase 8 agreement reconstruction')
