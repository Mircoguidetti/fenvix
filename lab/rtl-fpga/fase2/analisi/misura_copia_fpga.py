"""Misura per il piano T7 (FRA-FPGA.md): divisione fra F FPGA con copia (X2) sul FNX-IR DOPO le letture anticipate
(X1, `anticipa_prototipo.py`, cono A* condiviso fra le letture). Pozzi uniti alla memoria quando il loro cono legge
la memoria; iperarchi = operazioni in più coni e valori scambiati (alfa per parola). Scritto dal revisore della
plan-eng-review (giro 1) e tenuto come programma della misura; modo 'x0' = senza X1 (X2 senza X1: chi legge una memoria sta con la memoria; NON è il primo prototipo, che trattava la lettura come gratis).
Uso: venv/python misura_copia_fpga.py FILE.fnx F [alfa] [x1|x0]"""
import sys, collections, time
import os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); sys.path.insert(0,'/home/claude/fenvix/lab/rtl-fpga/fase1/fnxir')
import fnx, kahypar
from anticipa_prototipo import anticipa
f0 = fnx.leggi_testo(open(sys.argv[1]).read()); F=int(sys.argv[2]); alfa=float(sys.argv[3]) if len(sys.argv)>3 else 1
modo = sys.argv[4] if len(sys.argv)>4 else 'x1'
f = anticipa(f0)[0] if modo=='x1' else f0
ops=f.nodi; regs=f.regs; W=f.larghezze
def cono(rad):
    vis=set(); letti=set(); mem=set(); st=list(rad)
    while st:
        x=st.pop()
        if x in vis: continue
        if x not in ops: letti.add(x); continue
        vis.add(x)
        if ops[x][0]=='memr': mem.add(ops[x][2][0]); st.append(ops[x][2][1]); continue
        st.extend(ops[x][2])
    return vis, letti, mem
pozzi=[]
for i,d in regs.items():
    c,l,m=cono([d['next']]); pozzi.append([('r',i),c,l,{i},m])
for mi,d in f.mems.items():
    c,l,m=cono([x for s in d['scritture'] for x in s]); pozzi.append([('m',mi),c,l,set(),m|{mi}])
for n,i in f.uscite:
    c,l,m=cono([i]); pozzi.append([('o',n),c,l,set(),m])
# unione: pozzi con letture di M nel cono stanno con M (union-find sulle memorie)
padre=list(range(len(pozzi)))
def tr(a):
    while padre[a]!=a: padre[a]=padre[padre[a]]; a=padre[a]
    return a
vm={p[0][1]:v for v,p in enumerate(pozzi) if p[0][0]=='m'}
for v,p in enumerate(pozzi):
    for m in p[4]: padre[tr(v)]=tr(vm[m])
gr=collections.defaultdict(list)
for v in range(len(pozzi)): gr[tr(v)].append(v)
V=[]
for r,vs in sorted(gr.items()):
    c=set().union(*[pozzi[v][1] for v in vs]); l=set().union(*[pozzi[v][2] for v in vs]); pr=set().union(*[pozzi[v][3] for v in vs])
    V.append((c,l-pr,pr))
cnt=collections.Counter()
for c,_l,_p in V: cnt.update(c)
pesi=[max(1,round(sum(1/cnt[x] for x in c))) for c,_l,_p in V]
prod={}
for v,(c,l,p) in enumerate(V):
    for x in p: prod[x]=v
chi=collections.defaultdict(set)
for v,(c,l,p) in enumerate(V):
    for x in c: chi[x].add(v)
reti=collections.Counter()
for x,s in chi.items():
    if len(s)>1: reti[tuple(sorted(s))]+=1
ingressi={i for i,_n,_w in f.ingressi}
lett=collections.defaultdict(set)
for v,(c,l,p) in enumerate(V):
    for x in l:
        if x in ingressi: continue
        lett[x].add(v); lett[x].add(prod[x])
for x,s in lett.items():
    if len(s)>1: reti[tuple(sorted(s))]+=alfa*(-(-W[x]//16))
liste=sorted(reti.items())
ind=[0]; arc=[]
for pin,_w in liste: arc+=list(pin); ind.append(len(arc))
t=time.time()
h=kahypar.Hypergraph(len(V),len(liste),ind,arc,F,[max(1,round(w)) for _p,w in liste],pesi)
c=kahypar.Context(); c.loadINIconfiguration('/home/claude/strumenti/dl/km1_kKaHyPar_sea20.ini'); c.setK(F); c.setEpsilon(0.03); c.setSeed(1); c.suppressOutput(True)
kahypar.partition(h,c)
b=[h.blockID(v) for v in range(len(V))]
per=[set() for _ in range(F)]
for v,(cc,_l,_p) in enumerate(V): per[b[v]]|=cc
tot=sum(len(s) for s in per)
scambio=collections.Counter()
for x,s in lett.items():
    o=b[prod[x]]
    for g in {b[v] for v in s}-{o}: scambio[(o,g)]+=-(-W[x]//16)
n0=len(f0.nodi)
print(f'{modo} F={F} alfa={alfa}: ops originali {n0}, dopo X1 {len(ops)}, vertici {len(V)} (piu grande {max(len(c) for c,_l,_p in V)} ops), copie {tot-len(ops)} ({100*(tot-len(ops))/len(ops):.1f}% delle ops dopo X1), totale nelle FPGA {tot} = {tot/n0:.3f} x originale, per FPGA max {max(len(s) for s in per)} (ideale {n0/F:.0f} sull originale), parole scambiate {sum(scambio.values())}, kahypar {time.time()-t:.1f}s')
