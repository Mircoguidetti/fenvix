import sys,os,random,re,collections,time
sys.path.insert(0,'/tmp/rev_g10_a/work')
import mybench,public
from concurrent.futures import ThreadPoolExecutor
rows=[l.rstrip('\n').split('\t') for l in open('/tmp/rev_g10_a/repo/lab/rtl-fpga/traduttore-radice/raccolte/esiti/prova-piccola-oggi.tsv') if l.strip() and l[0]!='#']
random.Random(int(sys.argv[1])).shuffle(rows); a,b=int(sys.argv[2]),int(sys.argv[3]); mybench.runtime(); t0=time.time()
def one(r):
    f='/tmp/racc/'+r[0]
    if time.time()-t0>100: return r,None
    if not os.path.exists(f): return r,('missing','')
    if public.SYSTEM.search(open(f,'rb').read()): return r,('skipped','')
    x=mybench.apart(f,r[1],ticks=150)
    if x[0]=='different' and mybench.apart(f,r[1],ticks=150,opts=mybench.CLIENT+['-O0'])[0]=='same': x=('TWO',x[1])
    return r,x
C=collections.Counter()
with ThreadPoolExecutor(2) as p:
    for r,x in p.map(one,rows[a:b]):
        if x is None: continue
        C[x[0]]+=1
        if x[0] not in('same','stop','no reference','skipped','missing'): print(r[0],r[1],x[0],x[1][:200],flush=True)
print(dict(C))
