import sys; sys.path.insert(0,'/tmp/p2/compilatore-v4')
import prove as P, test_batches as T, random
for s in range(int(sys.argv[1]),int(sys.argv[2])):
    for X in (1,2,5):
        f,_F,o,kw=P.caso(s)
        for F in (4,7):
            o.exchange=X
            x=T.compiled(f,F,o,dict(kw,divisione=None))
            if isinstance(x,str): continue
            b,fa=x[2]['batches'],x[2]['batches_facts']
            if any(fa['steps'][int(p)]>v for p,v in b['period_per_fpga'].items()): print(s,F,X,fa['steps'],b['period_per_fpga'],b['period'],flush=True)
