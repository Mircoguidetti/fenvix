# MISURA (script del revisore del giro 4 del piano): cammino più lungo del grafo del calendario con i pesi veri
# (latenza e rete), contro il VCPL del calendario a lista. Uso: venv/python analisi/misura_limite_rete.py K
import sys, collections
sys.path.insert(0,'/home/claude/fenvix/lab/rtl-fpga/fase2/analisi')
Q='/home/claude/fenvix/lab/rtl-fpga/fase2/compilatore'; sys.path[:0]=[Q,Q+'/../motore',Q+'/../../fase1/fnxir']
import fnx, legalizza
import misura_bilancia_k as MB
import compila as C
from calendario import pianifica
W=MB.bilancia(legalizza.legalizza(fnx.leggi_testo(open('/tmp/albero/rocket.fnx').read())))
L=14; k=int(sys.argv[1])
div=C.dividi(W,k,C.parole_per_core(W),disposizione='migliore')
P=pianifica(W,div,L); nodi=P.nodi
indeg=[0]*len(nodi)
for z in nodi:
    for s,c in z.succ: indeg[s.n]+=1
q=[z for z in nodi if indeg[z.n]==0]; best=[0]*len(nodi); seen=0
while q:
    z=q.pop(); seen+=1
    for s,c in z.succ:
        best[s.n]=max(best[s.n],best[z.n]+c); indeg[s.n]-=1
        if indeg[s.n]==0: q.append(s)
lat=lambda z:(L+z.h+1 if z.tipo in('invio','copia') else L)
print('topo ok',seen==len(nodi),'violazioni t<best',sum(1 for z in nodi if z.t<best[z.n]),'violazioni archi',sum(1 for z in nodi for s,c in z.succ if s.t<z.t+c))
print('k',k,'VCPL',P.vcpl,'limite dipendenze+rete',max(best[z.n]+lat(z) for z in nodi),'senza rete (88*L)',88*L)
per=collections.Counter(z.core for z in nodi); print('nodi max per core',max(per.values()))
