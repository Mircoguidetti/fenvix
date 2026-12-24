import sys,os,collections,random,tempfile
sys.path[:0]=[os.environ['F']]
import check,fuzz,bench
kind,a,b=sys.argv[1],int(sys.argv[2]),int(sys.argv[3])
from concurrent.futures import ThreadPoolExecutor
log=os.environ['W']+'/hid.log'
o=bench.Reference.__init__
def init(self,folder,net,fnx,clocks,cache):
    o(self,folder,net,fnx,clocks,cache)
    if self.hidden: open(log,'a').write(f"{net.tree.root.get('resolvedTopModuleName')} {[net.names[v] for v in net.latches]} missing {self.missing}\n")
bench.Reference.__init__=init
cnt=collections.Counter()
def one(s):
    k,n,t=fuzz.circuit(s,None if kind=='-' else kind); f=f"{os.environ['W']}/r/{n}.sv"; open(f,'w').write(t)
    c=t.partition("\n")[0][4:].strip() if t.startswith("//C ") else None
    return s,*check.apart(60,[f],n,[] if c else None,c)
with ThreadPoolExecutor(4) as p:
    for s,oc,t,sec in p.map(one,range(a,b)):
        cnt[oc]+=1
        if oc not in('same','stop','two answers','no reference'): print(s,oc,t[:500],sec,flush=True)
print(kind,cnt)
