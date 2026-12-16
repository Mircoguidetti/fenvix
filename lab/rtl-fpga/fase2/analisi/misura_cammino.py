# MISURA: composizione del cammino critico dell'FNX-W e lunghezza delle catene di MUX. Uso: venv/python analisi/misura_cammino.py file.fnx
import sys,os,collections
Q='/home/claude/fenvix/lab/rtl-fpga/fase2/compilatore'; sys.path[:0]=[Q,Q+'/../../fase1/fnxir']
import fnx,legalizza
from legalizza import CAMPI_REG
W=legalizza.legalizza(fnx.leggi_testo(open(sys.argv[1]).read())); I=W.istr
prod={d['rd']:k for k,d in enumerate(I) if d['rd'] is not None}
prof={};da={}
for k,d in enumerate(I):
    if d['nome']=='SET': continue
    best=0;b=None
    for c in CAMPI_REG:
        if c in d and d[c] in prod and prod[d[c]] in prof and prof[prod[d[c]]]>best: best=prof[prod[d[c]]];b=prod[d[c]]
    prof[k]=best+1;da[k]=b
k=max(prof,key=prof.get);path=[]
while k is not None: path.append(I[k]['nome']);k=da[k]
print(len(path),collections.Counter(path).most_common())
# how many nodes within depth tolerance
usi=collections.Counter()
for d in I:
    for c in CAMPI_REG:
        if c in d: usi[d[c]]+=1
k=max(prof,key=prof.get); seq=[]
while k is not None: seq.append(k); k=da[k]
seq=seq[::-1]
lati=collections.Counter(); usi1=0; cprof=[]
for i in range(1,len(seq)):
    d=I[seq[i]]
    if d['nome']!='MUX': continue
    prev=I[seq[i-1]]['rd']
    lato=[c for c in ('a','b','c') if d[c]==prev]
    lati[tuple(lato)]+=1; usi1+= usi[prev]==1
    cprof.append(prof.get(prod.get(d['c']),0))
print('lato della catena',lati.most_common(), 'usati una volta',usi1)
print('profondità dei c: max',max(cprof),'mediana',sorted(cprof)[len(cprof)//2])
# lunghezza delle catene MUX in tutto il programma
cat={}
for k,d in enumerate(I):
    if d['nome']=='MUX':
        p=[cat.get(prod.get(d[c]),0) for c in ('a','b') if d[c] in prod and I[prod[d[c]]]['nome']=='MUX']
        cat[k]=1+max(p,default=0)
print('catene MUX: più lunghe',sorted(cat.values())[-10:], 'MUX totali',len(cat), 'con catena >= 32:',sum(1 for v in cat.values() if v>=32))
i0=[seq[i] for i in range(len(seq)) if I[seq[i]]['nome']=='MUX'][0]
print('origine',W.origine[I[i0]['rd']] if hasattr(W,'origine') else None)
