# MISURA (script del revisore del giro 5 del piano): lo stesso grafo di misura_limite_rete.py con gli invii a costo
# zero (da chi produce a chi usa resta L). Uso: venv/python analisi/misura_senza_rete.py K
import sys, runpy
sys.argv=['x',sys.argv[1]]
src=open('/home/claude/fenvix/lab/rtl-fpga/fase2/analisi/misura_limite_rete.py').read()
src=src.split("indeg=[0]")[0]
g={}; exec(src,g)
nodi=g['nodi']; L=g['L']
# grafo senza rete: invio costa 0 (src->invio 0, invio->chi L); copia latenza L
def w(z,s,c):
    if z.tipo=='invio': return L
    if s.tipo=='invio': return 0
    return c
indeg=[0]*len(nodi)
for z in nodi:
    for s,c in z.succ: indeg[s.n]+=1
q=[z for z in nodi if indeg[z.n]==0]; best=[0]*len(nodi)
while q:
    z=q.pop()
    for s,c in z.succ:
        best[s.n]=max(best[s.n],best[z.n]+w(z,s,c)); indeg[s.n]-=1
        if indeg[s.n]==0: q.append(s)
lat=lambda z:(0 if z.tipo=='invio' else L)
print('senza rete',max(best[z.n]+lat(z) for z in nodi), 'ops', sum(z.tipo=='op' for z in nodi))
import collections
ends=collections.Counter()
m=max(best[z.n]+lat(z) for z in nodi)
for z in nodi:
    if best[z.n]+lat(z)==m: ends[z.tipo]+=1
print('fine cammino', ends)
# senza scrivi/copia/invio e senza archi LLD/LST (solo op->op con L)
lat2=lambda z:(0 if z.tipo in('invio','copia') else L)
print('con copia lat 0', max(best[z.n]+lat2(z) for z in nodi))
opmax=max(best[z.n]+L for z in nodi if z.tipo=='op'); print('max finendo su op', opmax, opmax/L)
