import sys,random,os,collections,re,time,importlib
sys.path.insert(0,'/tmp/rev_g10_a/work')
import mybench,check
from concurrent.futures import ThreadPoolExecutor
gen=importlib.import_module(sys.argv[1]); a,b=int(sys.argv[2]),int(sys.argv[3]); which=sys.argv[4] if len(sys.argv)>4 else 'both'; D=f'/tmp/rev_g10_a/work/fz_{sys.argv[1]}'; os.makedirs(D,exist_ok=True)
mybench.runtime(); t0=time.time(); lim=float(sys.argv[5]) if len(sys.argv)>5 else 105
def one(s):
    if time.time()-t0>lim: return s,None,None
    n=f'c{s}'; f=f'{D}/{n}.sv'; open(f,'w').write(gen.module(n,random.Random(f'{sys.argv[1]}{s}')))
    x=check.apart(100,[f],n) if which in('both','theirs') else None
    if x and x[0]=='different' and mybench.apart(f,n)[0]=='same': x=('XTWO',x[1])
    y=mybench.apart(f,n) if which in('both','mine') and (x is None or x[0] not in('stop','no reference')) else None
    if y and y[0]=='different' and mybench.apart(f,n,opts=mybench.CLIENT+['-O0'])[0]=='same': y=('TWO','')
    if y and y[0]=='different' and mybench.apart(f,n,opts=mybench.CLIENT+['--public-flat-rw','-fno-life-post'])[0]=='same': y=('TWO','')
    if (not x or x[0] in('same','stop','no reference','XTWO')) and (not y or y[0] in('same','stop','no reference','skip','TWO')): os.unlink(f)
    return s,x,y
C=collections.Counter(); R=collections.Counter(); last=a
with ThreadPoolExecutor(int(os.environ.get('J','2'))) as p:
    for s,x,y in p.map(one,range(a,b)):
        if x is None and y is None: continue
        last=s; k=(x and x[0],y and y[0]); C[k]+=1
        if x and x[0] in('stop','no reference'): R[re.sub(r'\d+','#',x[1])[:110]]+=1
        elif y and y[0] in('stop','no reference'): R[re.sub(r'\d+','#',y[1])[:110]]+=1
        if k[0] not in(None,'same','stop','no reference','XTWO') or k[1] not in(None,'same','stop','no reference','skip','TWO'): print(s,x,y,flush=True)
for r,n in R.most_common(14): print('  R',n,r)
print(dict(C),'last',last,f'{time.time()-t0:.0f}s')
