import sys,os,collections
sys.path[:0]=[sys.argv[1]]
import check,fuzz
from concurrent.futures import ThreadPoolExecutor
kind,a,b=sys.argv[2],int(sys.argv[3]),int(sys.argv[4]); cnt=collections.Counter()
def one(s):
    k,n,t=fuzz.circuit(s,None if kind=='-' else kind); f=f"{os.environ['W']}/r/{n}.sv"; open(f,'w').write(t)
    c=t.partition("\n")[0][4:].strip() if t.startswith("//C ") else None
    return s,k,*check.apart(60,[f],n,[] if c else None,c)
with ThreadPoolExecutor(4) as p:
    for s,k,oc,t,sec in p.map(one,range(a,b)):
        cnt[oc]+=1
        if oc not in('same','stop','two answers','no reference','partial'): print(s,k,oc,t[:600],sec,flush=True)
print(kind,cnt,flush=True)
