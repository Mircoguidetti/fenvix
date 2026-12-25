"""run.py [LIMIT] FILE.sv ... : every module marked `//T name` in the file (default: the last one) goes through the judge"""
import sys,re,os
from concurrent.futures import ThreadPoolExecutor
F="/tmp/rev_g12p12_b/repo/lab/rtl-fpga/traduttore-radice/front"; sys.path.insert(0,F); sys.setrecursionlimit(20000)
import check, bench; bench.LARGE_SOURCE=0
a=sys.argv[1:]; lim=100
if a[0].isdigit(): lim=int(a.pop(0))
jobs=[]
for f in a:
    s=open(f).read(); tops=re.findall(r"//T (\w+)",s) or re.findall(r"^\s*module\s+(?:automatic\s+)?(\w+)",s,re.M)[-1:]
    jobs+=[(os.path.abspath(f),t) for t in tops]
def one(j):
    return j,check.apart(lim,[j[0]],j[1],None,None)
with ThreadPoolExecutor(2) as p:
    for j,r in p.map(one,jobs): print(f"{os.path.basename(j[0])}:{j[1]} | {r[0]} | {r[2]}s | {r[1][:420]}",flush=True)
