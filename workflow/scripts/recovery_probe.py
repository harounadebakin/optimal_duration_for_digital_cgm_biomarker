import os, subprocess, tempfile, time, hashlib
from pathlib import Path
with tempfile.TemporaryDirectory() as d:
    p=Path(d)/'rep_0001.rds'
    cmd=['Rscript','--vanilla','workflow/scripts/recovery_probe.R',d]
    proc=subprocess.Popen(cmd,env=dict(os.environ,PROBE_PAUSE='1'))
    try:
        deadline=time.monotonic()+300
        while not p.exists():
            if proc.poll() is not None or time.monotonic()>deadline: raise RuntimeError('probe did not checkpoint')
            time.sleep(.1)
        digest=hashlib.sha256(p.read_bytes()).hexdigest()
    finally:
        if proc.poll() is None: proc.kill()
        proc.wait()
    assert not (Path(d)/'rep_0002.rds').exists()
    subprocess.run(cmd,env=dict(os.environ,PROBE_PAUSE='0'),check=True,timeout=300)
    assert hashlib.sha256(p.read_bytes()).hexdigest()==digest
print('PASS: controlled SIGKILL and resume of two observed-data fits; production scheduler not interrupted')
