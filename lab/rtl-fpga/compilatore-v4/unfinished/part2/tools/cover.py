import sys; sys.path.insert(0,'/tmp/p2/compilatore-v4')
import test_batches as T, processi as PR
def f(r):
    out={}
    for s in r:
        c=T.check_one(s); out[s]={k[10:] for k in c if k.startswith('came out')}
        assert not c['SBAGLIATO'],c
    return out
for first in (0,5000):
    d={}
    for _a,x in PR.in_processi(f,[range(i,i+15) for i in range(first,first+120,15)],4): d.update(x)
    need=set(T.kinds()); picked=[]
    while need:
        s=max(sorted(d),key=lambda s:len(d[s]&need)); 
        if not d[s]&need: print('missing',need); break
        picked.append(s); need-=d[s]
    print(first,picked)
