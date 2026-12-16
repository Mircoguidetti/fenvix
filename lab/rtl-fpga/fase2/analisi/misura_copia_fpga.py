"""Analisi per il piano T7 (FRA-FPGA.md): divisione fra F FPGA con copia della logica, come RepCut (prototipo).
Vertici = pozzi (registri, memorie con le scritture e gli indirizzi delle letture, uscite), peso = somma di 1/(coni che
contengono l'operazione); iperarchi = operazioni in più coni (peso 1, ripetizioni sommate) e valori scambiati (registri e
dati letti in anticipo, peso alfa per parola di 16 bit). Il dato letto è trattato come anticipato (registro D).
Uso: venv/python misura_copia_fpga.py FILE.fnx F [alfa]"""
import sys, collections, time
sys.path.insert(0,'/home/claude/fenvix/lab/rtl-fpga/fase1/fnxir')
import fnx, kahypar
f = fnx.leggi_testo(open(sys.argv[1]).read()); F=int(sys.argv[2]); alfa=float(sys.argv[3]) if len(sys.argv)>3 else 1
ops=f.nodi; regs=f.regs; W=f.larghezze
def cono(rad):
    vis=set(); letti=set(); st=list(rad)
    while st:
        x=st.pop()
        if x in vis: continue
        if x not in ops: letti.add(x); continue
        vis.add(x)
        if ops[x][0]=='memr': letti.add(('d',x)); continue   # dato letto: valore anticipato (registro D)
        st.extend(ops[x][2])
    return vis, letti
pozzi=[]   # (nome, cono, letti, produce)
for i,d in regs.items():
    c,l=cono([d['next']]); pozzi.append((('r',i),c,l,{i}))
lett=collections.defaultdict(list)
for i,n in ops.items():
    if n[0]=='memr': lett[n[2][0]].append(i)
for m,d in f.mems.items():
    rad=[x for s in d['scritture'] for x in s]+[ops[l][2][1] for l in lett[m]]
    c,l=cono(rad); c|=set(lett[m]); pozzi.append((('m',m),c,l,{('d',x) for x in lett[m]}))
for n,i in f.uscite:
    c,l=cono([i]); pozzi.append((('o',n),c,l,set()))
cnt=collections.Counter()
for p in pozzi: cnt.update(p[1])
pesi=[max(1,round(sum(1/cnt[x] for x in p[1]))) for p in pozzi]
prod={}
for v,p in enumerate(pozzi):
    for x in p[3]: prod[x]=v
reti=collections.Counter()
chi=collections.defaultdict(set)
for v,p in enumerate(pozzi):
    for x in p[1]: chi[x].add(v)
for x,s in chi.items():
    if len(s)>1: reti[tuple(sorted(s))]+=1
ingressi={i for i,_n,_w in f.ingressi}
for v,p in enumerate(pozzi):
    for x in p[2]:
        if x in ingressi: continue
        k=x if isinstance(x,tuple) else x
        w=W[x[1]] if isinstance(x,tuple) else W[x]
        if k in prod and prod[k]!=v:
            reti[('R',k)]=0
for v,p in enumerate(pozzi):
    for x in p[2]:
        if x in prod and prod[x]!=v: chi[('R',x)].add(v); chi[('R',x)].add(prod[x])
for x,s in list(chi.items()):
    if isinstance(x,tuple) and x[0]=='R' and len(s)>1:
        y=x[1]; w=W[y[1]] if isinstance(y,tuple) else W[y]
        reti[tuple(sorted(s))]+=alfa*(-(-w//16))
reti={k:v for k,v in reti.items() if not (isinstance(k[0],str)) and v>0}
liste=list(reti.items())
ind=[0]; arc=[]
for pin,_w in liste: arc+=list(pin); ind.append(len(arc))
t=time.time()
h=kahypar.Hypergraph(len(pozzi),len(liste),ind,arc,F,[max(1,round(w)) for _p,w in liste],pesi)
c=kahypar.Context(); c.loadINIconfiguration('/home/claude/strumenti/dl/km1_kKaHyPar_sea20.ini'); c.setK(F); c.setEpsilon(0.03); c.setSeed(1); c.suppressOutput(True)
kahypar.partition(h,c)
b=[h.blockID(v) for v in range(len(pozzi))]
per=[set() for _ in range(F)]
for v,p in enumerate(pozzi): per[b[v]]|=p[1]
tot=sum(len(s) for s in per)
parole=0
for v,p in enumerate(pozzi):
    pass
scambio=collections.Counter()
for x,s in chi.items():
    if isinstance(x,tuple) and x[0]=='R':
        y=x[1]; w=W[y[1]] if isinstance(y,tuple) else W[y]; o=b[prod[y]]
        for g in {b[v] for v in s}-{o}: scambio[(o,g)]+=-(-w//16)
print(f'F={F} alfa={alfa}: ops {len(ops)}, copie {tot-len(ops)} ({100*(tot-len(ops))/len(ops):.1f}%), per FPGA max {max(len(s) for s in per)} min {min(len(s) for s in per)} (ideale {len(ops)/F:.0f}), parole scambiate {sum(scambio.values())}, coppia max {max(scambio.values(),default=0)}, kahypar {time.time()-t:.1f}s')
