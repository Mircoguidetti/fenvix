"""Misura per il piano T7: divide con KaHyPar l'ipergrafo scritto da misura_copia_64_scrivi.py (venv).
Uso: venv/python misura_copia_64_dividi.py FILE.pkl F [alfa]"""
import sys, pickle, collections, time, kahypar
d=pickle.load(open(sys.argv[1],'rb')); F=int(sys.argv[2]); alfa=float(sys.argv[3]) if len(sys.argv)>3 else 1
reti=collections.Counter()
for p,c in d['reti_a']: reti[tuple(p)]+=c
for s,w,_p in d['scambi']: reti[tuple(s)]+=alfa*w
liste=sorted(reti.items()); ind=[0]; arc=[]
for pin,_w in liste: arc+=list(pin); ind.append(len(arc))
nv=len(d['peso']); t=time.time()
h=kahypar.Hypergraph(nv,len(liste),ind,arc,F,[max(1,round(w)) for _p,w in liste],d['peso'])
c=kahypar.Context(); c.loadINIconfiguration('/home/claude/strumenti/dl/km1_kKaHyPar_sea20.ini'); c.setK(F); c.setEpsilon(0.03); c.setSeed(1); c.suppressOutput(True)
kahypar.partition(h,c); b=[h.blockID(v) for v in range(nv)]; tk=time.time()-t
carico=[0]*F
for v in range(nv): carico[b[v]]+=d['soli'][v]
for p,c in d['reti_a']:
    for g in {b[v] for v in p}: carico[g]+=c
tot=sum(carico); sc=collections.Counter()
for s,w,pr in d['scambi']:
    for g in {b[v] for v in s}-{b[pr]}: sc[(b[pr],g)]+=w
print(f"F={F} alfa={alfa}: ops originali {d['n0']}, dopo X1 {d['N']}, totale nelle FPGA {tot} = {tot/d['n0']:.3f} x originale, per FPGA max {max(carico)} min {min(carico)} (ideale {d['n0']/F:.0f}), parole scambiate {sum(sc.values())}, coppia max {max(sc.values()) if sc else 0}, kahypar {tk:.0f}s")
