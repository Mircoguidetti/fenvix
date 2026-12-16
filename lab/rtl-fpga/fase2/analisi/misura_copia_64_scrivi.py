"""Misura per il piano T7 (forma compatta di X2, scritta dal revisore della plan-eng-review giro 2): ipergrafo sul FNX dopo X1
scritto in un file (pickle) per KaHyPar. python3 di sistema (numpy); poi misura_copia_64_dividi.py nel venv.
Uso: python3 misura_copia_64_scrivi.py FILE.fnx USCITA.pkl"""
import sys, collections, time, resource, pickle
import numpy as np
import os; QUI=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,QUI); sys.path.insert(0,os.path.join(QUI,'..','..','fase1','fnxir'))
import fnx
from anticipa_prototipo import anticipa
t=time.time()
f0=fnx.leggi_testo(open(sys.argv[1]).read()); n0=len(f0.nodi); f=anticipa(f0)[0]; del f0
ops=f.nodi; idx={x:j for j,x in enumerate(ops)}; N=len(ops); W=f.larghezze
ingressi={i for i,_n,_w in f.ingressi}
def cono(rad):
    vis=set(); mem=set(); letti=set(); st=list(rad)
    while st:
        x=st.pop()
        if x in vis: continue
        if x not in ops: letti.add(x); continue
        vis.add(x); o=ops[x]
        if o[0]=='memr': mem.add(o[2][0]); st.append(o[2][1]); continue
        st.extend(o[2])
    return vis, mem, letti
pozzi=[]
for i,d in f.regs.items(): pozzi.append(('r',i,[d['next']]))
for mi,d in f.mems.items(): pozzi.append(('m',mi,[x for s in d['scritture'] for x in s]))
for n,i in f.uscite: pozzi.append(('o',n,[i]))
padre=list(range(len(pozzi)))
def tr(a):
    while padre[a]!=a: padre[a]=padre[padre[a]]; a=padre[a]
    return a
vm={p[1]:v for v,p in enumerate(pozzi) if p[0]=='m'}
for v,p in enumerate(pozzi):
    for mm in cono(p[2])[1]: padre[tr(v)]=tr(vm[mm])
gr=collections.defaultdict(list)
for v in range(len(pozzi)): gr[tr(v)].append(v)
gruppi=[vs for _r,vs in sorted(gr.items())]
def cono_v(vs):
    u=set(); l=set(); pr=set()
    for v in vs:
        c,_m,le=cono(pozzi[v][2]); u|=c; l|=le
        if pozzi[v][0]=='r': pr.add(pozzi[v][1])
    return u,l-pr,pr
h1=np.zeros(N,dtype=np.uint64); h2=np.zeros(N,dtype=np.uint64); cnt=np.zeros(N,dtype=np.int32)
rng=np.random.default_rng(1)
k1s=rng.integers(1,2**62,size=len(gruppi),dtype=np.uint64); k2s=rng.integers(1,2**62,size=len(gruppi),dtype=np.uint64)
prod={}; lettori=collections.defaultdict(list)
for vid,vs in enumerate(gruppi):
    u,l,pr=cono_v(vs)
    a=np.fromiter((idx[x] for x in u),dtype=np.int64,count=len(u))
    h1[a]+=k1s[vid]; h2[a]^=k2s[vid]; cnt[a]+=1
    for x in pr: prod[x]=vid
    for x in l:
        if x not in ingressi: lettori[x].append(vid)
print('passo 1', round(time.time()-t), 's', flush=True)
m=np.nonzero(cnt>1)[0]
chiavi=np.stack([h1[m],h2[m],cnt[m].astype(np.uint64)],axis=1)
uniq,first,inv,mult=np.unique(chiavi,axis=0,return_index=True,return_inverse=True,return_counts=True)
gid=np.full(N,-1,dtype=np.int64); gid[m]=inv.ravel()
rep=np.zeros(N,dtype=bool); rep[m[first]]=True
pins=[[] for _ in range(len(uniq))]
peso=np.zeros(len(gruppi)); soli=np.zeros(len(gruppi),dtype=np.int64)
inv_cnt=np.where(cnt>0,1.0/np.maximum(cnt,1),0.0)
for vid,vs in enumerate(gruppi):
    u,_l,_p=cono_v(vs)
    a=np.fromiter((idx[x] for x in u),dtype=np.int64,count=len(u))
    peso[vid]=inv_cnt[a].sum(); soli[vid]=int((cnt[a]==1).sum())
    for j in a[rep[a]]: pins[gid[j]].append(vid)
print('passo 2', round(time.time()-t), 's', flush=True)
scambi=[]
for x,vs in lettori.items():
    s=sorted(set(vs)|{prod[x]})
    if len(s)>1: scambi.append((s,-(-W[x]//16), prod[x]))
pickle.dump({'n0':n0,'N':N,'peso':[max(1,round(p)) for p in peso],'soli':soli.tolist(),'reti_a':[(p,int(c)) for p,c in zip(pins,mult)],'scambi':scambi},open(sys.argv[2],'wb'))
print(f'vertici {len(gruppi)}, iperarchi a {len(pins)}, iperarchi b {len(scambi)}, tempo {time.time()-t:.0f}s, picco MB {resource.getrusage(resource.RUSAGE_SELF).ru_maxrss//1024}')
