"""Provisional released-time eligibility audit; no smoothing or ICC."""
import argparse,csv,datetime as dt,hashlib,json,math,re,zipfile
from collections import defaultdict
from pathlib import Path
import yaml

def audit(archive, settings, expected):
    with open(archive,'rb') as f:
        assert hashlib.file_digest(f,'sha256').hexdigest()==expected, 'Archive checksum mismatch'
    rows=[]
    with zipfile.ZipFile(archive) as z:
        assert z.testzip() is None
        members=[n for n in z.namelist() if re.fullmatch(r'CGMacros/CGMacros-(\d+)/CGMacros-\1.csv',n)]
        assert len(members)==45 and len(set(members))==45
        for n in sorted(members):
            import io
            days=defaultdict(lambda: defaultdict(list))
            with z.open(n) as f:
                for r in csv.DictReader(io.TextIOWrapper(f,encoding='utf-8-sig')):
                    t=dt.datetime.strptime(r['Timestamp'],'%Y-%m-%d %H:%M:%S')
                    assert t.second==0
                    for device in (settings['primary_device'],settings['secondary_device']):
                        try: v=float(r[device])
                        except ValueError: v=float('nan')
                        days[(device,t.date())][t.hour*60+t.minute].append(v)
            for (device,date), bins in sorted(days.items()):
                conflict=any(len(set(v for v in vs if not math.isnan(v)))>1 for vs in bins.values())
                valid=sorted(k for k,vs in bins.items() if any(math.isfinite(v) and 40<=v<=400 for v in vs))
                grid=set(valid)&set(range(0,1440,settings['grid_minutes']))
                gap=max((b-a for a,b in zip(valid,valid[1:])),default=0)
                reasons=[]
                if conflict: reasons.append('conflict')
                if len(valid)<math.ceil(1440*settings['coverage']): reasons.append('minute_coverage')
                if len(grid)<math.ceil(96*settings['minimum_grid_coverage']): reasons.append('grid_coverage')
                if not {0,1425}<=grid: reasons.append('endpoints')
                if gap>settings['maximum_internal_gap_minutes']: reasons.append('gap')
                rows.append(dict(subject=n.split('/')[1],device=device,date=str(date),valid_minutes=len(valid),valid_grid=len(grid),max_gap=gap,eligible=not reasons,reasons=';'.join(reasons)))
    runs=defaultdict(list)
    for r in rows:
        if r['eligible']: runs[r['device'],r['subject']].append(dt.date.fromisoformat(r['date']))
    longest={}
    for key,dates in runs.items():
        best=cur=0; prev=None
        for d in sorted(dates):
            cur=cur+1 if prev and (d-prev).days==1 else 1;best=max(best,cur);prev=d
        longest[key]=best
    counts={device:{d:sum(k[0]==device and v>=d for k,v in longest.items()) for d in settings['duration_days']} for device in (settings['primary_device'],settings['secondary_device'])}
    supported=[d for d,n in counts[settings['primary_device']].items() if n>=settings['minimum_cohort_size']]
    return rows,dict(status='provisional_released_time_only',eligible_days={device:sum(r['eligible'] and r['device']==device for r in rows) for device in counts},participants_by_duration=counts,maximum_primary_duration=max(supported,default=None))

if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('--archive',required=True);p.add_argument('--out',required=True);a=p.parse_args()
    s=yaml.safe_load(Path('config/statistical_analysis.yaml').read_text());c=yaml.safe_load(Path('config/config.yaml').read_text());rows,summary=audit(a.archive,s,c['sha256']);out=Path(a.out);out.mkdir(parents=True,exist_ok=True)
    with (out/'daily.csv').open('w') as f:
        w=csv.DictWriter(f,fieldnames=list(rows[0]));w.writeheader();w.writerows(rows)
    (out/'summary.json').write_text(json.dumps(summary,indent=2)+'\n');print(json.dumps(summary,indent=2))
