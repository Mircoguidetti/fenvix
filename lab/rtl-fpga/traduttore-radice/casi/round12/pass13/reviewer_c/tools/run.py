import sys; F="/tmp/rev_g13_c/repo/lab/rtl-fpga/traduttore-radice/front"; sys.path.insert(0,F)
import os, re, time, check
from concurrent.futures import ThreadPoolExecutor
def one(p):
    s=open(p).read(); top=re.findall(r"^module\s+(\w+)",s,re.M)[-1]
    o,d,t=check.apart(LIM,[os.path.abspath(p)],top); return p,o,d,t
LIM=int(os.environ.get("LIM","90"))
with ThreadPoolExecutor(2) as pool:
    for p,o,d,t in pool.map(one,sys.argv[1:]): print(os.path.basename(p),"|",o,"|",t,"s |",d[:int(os.environ.get("CUT","700"))],flush=True)
