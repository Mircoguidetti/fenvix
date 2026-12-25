import sys; F="/tmp/rev_g14_c/repo/lab/rtl-fpga/traduttore-radice/front"; sys.path.insert(0,F); sys.setrecursionlimit(20000)
import os, re, check
from concurrent.futures import ThreadPoolExecutor
def one(p):
    s=open(p).read(); top=os.path.basename(p)[:-3]
    if not re.search(rf"^module\s+{top}\b",s,re.M): top=re.findall(r"^module\s+(\w+)",s,re.M)[-1]
    o,d,t=check.apart(90,[os.path.abspath(p)],top); return p,o,d,t
with ThreadPoolExecutor(2) as pool:
    for p,o,d,t in pool.map(one,sys.argv[1:]): print(os.path.basename(p),"|",o,"|",t,"|",re.sub(r"\d+ registers.*?moved","",d)[:int(os.environ.get("CUT","600"))],flush=True)
