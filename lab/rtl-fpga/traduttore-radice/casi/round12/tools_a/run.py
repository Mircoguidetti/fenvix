"""run.py FILE.sv...: every module named t_* of each file as a top (//C top clocks lines), 2 processes"""
import sys,re,os,collections
sys.path.insert(0,'/tmp/rev_g12_a/tools')
import jd
from concurrent.futures import ThreadPoolExecutor
jobs=[]
for f in sys.argv[1:]:
    if f.startswith('-'): continue
    t=open(f).read()
    for m in re.finditer(r'^//C (\S+) (\S+)',t,re.M): jobs.append((f,m.group(1),m.group(2)))
only=[x[1:] for x in sys.argv[1:] if x.startswith('-')]
def one(j):
    f,top,ck=j
    # own file: only the modules needed (whole file is fine)
    return j,jd.apart(100,[f],top,jd.parse_clocks(ck),200)
c=collections.Counter()
with ThreadPoolExecutor(2) as p:
    for j,(k,t) in p.map(one,[j for j in jobs if not only or j[1] in only]):
        c[k]+=1; print(k,j[1],t[:700] if k!='same' else re.sub(r'^mossi','',t)[:260],flush=True)
print(dict(c))
