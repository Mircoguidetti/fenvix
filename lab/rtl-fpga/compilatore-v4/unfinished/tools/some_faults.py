import sys,collections
sys.path.insert(0,'/home/claude/fenvix/lab/rtl-fpga/compilatore-v4')
import prove as P
P.tempi.libreria();P.veloce.libreria()
w=sys.argv[1:]
ids=[i for i,g in enumerate(P.GUASTI) if any(x in g[0] for x in w)]
tot={}
for _l,(n,c) in P.PR.in_processi(P.guasto_uno,[(i,range(q,q+100)) for i in ids for q in (0,100,200)],4): tot.setdefault(n,collections.Counter()).update(c)
for n,c in sorted(tot.items()): print('preso' if c['presi'] and not c['SFUGGITI al controllo a parte'] else 'SFUGGITO',n,dict(c))
