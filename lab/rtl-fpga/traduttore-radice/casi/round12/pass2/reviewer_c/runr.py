import sys,os,collections
sys.path[:0]=[os.environ['F'],os.environ['W']]
import check,rng
from concurrent.futures import ThreadPoolExecutor
a,b=int(sys.argv[1]),int(sys.argv[2]); cnt=collections.Counter()
def one(s):
    n=f"r{s}"; f=f"{os.environ['W']}/r/{n}.sv"; open(f,'w').write(rng.gen(n,s)); return s,*check.apart(60,[f],n,[ 'rst','rst_n'],'clk=2')
with ThreadPoolExecutor(4) as p:
    for s,o,t,sec in p.map(one,range(a,b)):
        cnt[o]+=1
        if o not in('same','stop'): print(s,o,t[:400],sec,flush=True)
        elif o=='stop' : cnt[t[:60].split(': ')[-1]]+=1
print(cnt)
