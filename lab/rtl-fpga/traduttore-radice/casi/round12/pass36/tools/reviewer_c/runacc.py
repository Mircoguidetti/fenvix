"""runacc.py FIRST LAST JOBS LOG [icarus]"""
import sys,os,collections,time
sys.path.insert(0,os.environ["FR"]); sys.path.insert(0,"/tmp/rev_g36_c/tools"); sys.setrecursionlimit(20000)
import check,gen_acc
from concurrent.futures import ThreadPoolExecutor
check.WITHOUT=True
a,b,j=map(int,sys.argv[1:4]); D="/tmp/rev_g36_c/c/acc"; os.makedirs(D,exist_ok=True); n=collections.Counter(); log=open(sys.argv[4],"a")
def one(s):
    f=f"{D}/{s}.sv"; open(f,"w").write(gen_acc.gen(s)); return s,check.apart(60,[f],"t")
with ThreadPoolExecutor(j) as p:
    for s,(o,d,t) in p.map(one,range(a,b)):
        n[o]+=1; print(s,o,t,d[:900],file=log,flush=True)
print(dict(n))
