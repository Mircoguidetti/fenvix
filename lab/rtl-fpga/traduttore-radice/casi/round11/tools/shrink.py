"""shrink.py FILE TOP OUT [OUTCOME]: takes away lines (and items of the concatenations in the last assigns) while the outcome stays the same"""
import sys,os,re,tempfile
from concurrent.futures import ThreadPoolExecutor
sys.path.insert(0,os.environ.get('FRONT','/home/claude/fenvix/lab/rtl-fpga/traduttore-radice/front')); import check
f,top,out=sys.argv[1:4]; want=sys.argv[4] if len(sys.argv)>4 else 'different'; d=tempfile.mkdtemp(); n=[0]
def bad(lines):
    n[0]+=1; p=f'{d}/{n[0]}_{id(lines)}.sv'; open(p,'w').write('\n'.join(lines)+'\n'); o,t,s=check.apart(40,[p],top); os.unlink(p); return o==want
L=open(f).read().rstrip('\n').split('\n'); assert bad(L),'not '+want
def variants(L):
    size=max(len(L)//4,1)
    while size>=1:
        for a in range(0,len(L),size): yield L[:a]+L[a+size:]
        size//=2
    for i,l in enumerate(L):
        for m in re.finditer(r'\{([^{}]*,[^{}]*)\}',l):
            xs=[x.strip() for x in m.group(1).split(',')]
            for k in range(len(xs)): yield L[:i]+[l[:m.start(1)]+', '.join(xs[:k]+xs[k+1:])+l[m.end(1):]]+L[i+1:]
        for m in re.finditer(r'if \([^;]*?\) (?=\w)|always @\([^)]*\) [^;]*;|( or negedge \w+)',l): yield L[:i]+[l[:m.start()]+l[m.end():]]+L[i+1:]
import itertools
with ThreadPoolExecutor(int(os.environ.get("JOBS","4"))) as pool:
    go=True
    while go:
        go=False; it=variants(L)
        while True:
            batch=list(itertools.islice(it,8))
            if not batch: break
            r=list(pool.map(bad,batch)); k=next((k for k,x in enumerate(r) if x),None)
            if k is not None: L=batch[k]; go=True; break
        open(out,'w').write('\n'.join(L)+'\n')
print('\n'.join(L)); print(n[0],'tries')
