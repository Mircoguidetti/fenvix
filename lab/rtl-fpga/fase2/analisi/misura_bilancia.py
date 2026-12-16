# MISURA: cammino critico se ogni albero di AND/OR/XOR uguali (figli usati una volta) si rifà per tempo di arrivo.
# misura: cammino critico se gli alberi di AND/OR/XOR uguali (figli usati una volta) si rifanno per tempo d'arrivo
import sys,os,collections,heapq
Q='/home/claude/fenvix/lab/rtl-fpga/fase2/compilatore'; sys.path[:0]=[Q,Q+'/../../fase1/fnxir']
import fnx,legalizza
from legalizza import CAMPI_REG
W=legalizza.legalizza(fnx.leggi_testo(open(sys.argv[1]).read())); I=W.istr
prod={d['rd']:k for k,d in enumerate(I) if d['rd'] is not None}
usi=collections.Counter()
for d in I:
    for c in CAMPI_REG:
        if c in d: usi[d[c]]+=1
for _n,_w,xs in W.uscite: usi.update(xs)
for s in W.stato.values(): usi.update(s['next'])
ASS={'AND','OR','XOR'}
def interno(x,nome):
    j=prod.get(x); return j is not None and I[j]['nome']==nome and I[j]['a']!=I[j]['b'] and usi[x]==1
radice=set()
for k,d in enumerate(I):
    if d['nome'] in ASS and d['a']!=d['b']:
        radice.add(k)
for k,d in enumerate(I):
    if d['nome'] in ASS:
        for c in ('a','b'):
            if interno(d[c],d['nome']): radice.discard(prod[d[c]])
prof={}; bil=0
for k,d in enumerate(I):
    if d['nome']=='SET': continue
    if k in radice:
        foglie=[]; st=[d['a'],d['b']]
        while st:
            x=st.pop()
            if interno(x,d['nome']): j=prod[x]; st+= [I[j]['a'],I[j]['b']]
            else: foglie.append(x)
        t=[prof.get(prod.get(x),0) for x in foglie]; heapq.heapify(t)
        while len(t)>1: a=heapq.heappop(t); b=heapq.heappop(t); heapq.heappush(t,max(a,b)+1)
        prof[k]=t[0]; bil+= len(foglie)>2
    else:
        prof[k]=1+max([prof.get(prod.get(d[c]),0) for c in CAMPI_REG if c in d],default=0)
print(sys.argv[1],'cammino critico con alberi bilanciati',max(prof.values()),'alberi con più di 2 foglie',bil)
