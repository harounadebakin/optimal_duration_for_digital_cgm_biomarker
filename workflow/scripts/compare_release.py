"""Compare participant CSV bytes without extracting or using reference data analytically."""
import hashlib, re, sys, zipfile
from pathlib import PurePosixPath

def hashes(path):
    out={}
    with zipfile.ZipFile(path) as z:
        for n in z.namelist():
            name=PurePosixPath(n).name
            if re.fullmatch(r'CGMacros-\d+\.csv',name):
                if name in out: raise ValueError('Duplicate participant filename: '+name)
                with z.open(n) as f: out[name]=hashlib.file_digest(f,'sha256').hexdigest()
    return out
if __name__=='__main__':
    a,b=map(hashes,sys.argv[1:]); mismatch=sorted(k for k in a.keys()|b.keys() if a.get(k)!=b.get(k));print('Local:',len(a),'Reference:',len(b),'Mismatches:',mismatch);sys.exit(0 if len(a)==len(b)==45 and not mismatch else 1)
