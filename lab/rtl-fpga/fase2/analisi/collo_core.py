# Voce C: cosa c'è nel core che dà il limite `core` e nel suo insieme critico di Jackson (MISURATO, 17/12). Uso: collo_core.py FILE.fnx F k
import sys, collections, heapq
import os; Q=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[os.path.join(Q,'..',d) for d in ('compilatore','motore','../fase1/fnxir','analisi')]
import calendario, compila_fpga, fnx, limite_calendario as LC
orig = calendario.pianifica
def piano(W, div, L, esporta=None, solo_conto=False):
    P = orig(W, div, L, esporta, solo_conto=solo_conto)
    if solo_conto:                  # conto dei registri del riparto (compilatore/registri.py): niente analisi
        return P
    cam, car, core, quale = LC.limiti(P.nodi, L)
    nodi=[z for z in P.nodi if z.core==quale]
    tipi=collections.Counter(z.tipo for z in nodi)
    nomi=collections.Counter(W.istr[z.k]['nome'] for z in nodi if z.tipo=='op')
    mem=collections.Counter(W.istr[z.k].get('mem') for z in nodi if z.tipo=='op' and 'mem' in W.istr[z.k])
    # Jackson critical block
    testa=[0]*len(P.nodi); manca=[z.pred for z in P.nodi]; pr=[z for z in P.nodi if z.pred==0]
    while pr:
        z=pr.pop()
        for s,c in z.succ:
            testa[s.n]=max(testa[s.n],testa[z.n]+c,testa[z.n]+1 if s.core==z.core else 0); manca[s.n]-=1
            if manca[s.n]==0: pr.append(s)
    v=sorted((testa[z.n],z.prio,z.n) for z in nodi); h=[];i=0;t=0;best=(0,None);sched=[]
    while i<len(v) or h:
        if not h and v[i][0]>t: t=v[i][0]
        while i<len(v) and v[i][0]<=t: heapq.heappush(h,(-v[i][1],v[i][2])); i+=1
        q,n=heapq.heappop(h); sched.append((t,n,-q)); 
        if t-q>best[0]: best=(t-q,len(sched)-1)
        t+=1
    j=best[1]; qj=sched[j][2]; k=j
    while k>0 and sched[k-1][0]==sched[k][0]-1: k-=1
    crit=[P.nodi[n] for (tt,n,q) in sched[k:j+1] if q>=qj]
    print('VCPL',P.vcpl,'limiti',cam,car,core,'core',quale,'nodi',len(nodi),dict(tipi))
    print('  istruzioni',nomi.most_common(8),'memorie',[(W.memorie[m]['nome'] if 'nome' in W.memorie[m] else m,c) for m,c in mem.most_common(3)])
    print('  insieme critico',len(crit),'tipi',collections.Counter(z.tipo for z in crit),'nomi',collections.Counter(W.istr[z.k]['nome'] for z in crit if z.tipo=='op').most_common(6), 'blocco da',sched[k][0],'a',sched[j][0])
    return P
calendario.pianifica=piano
import compila; compila.pianifica=piano
f=fnx.leggi_testo(open(sys.argv[1]).read()); F=int(sys.argv[2]); k=int(sys.argv[3])
compila_fpga.compila_fpga(f,F,k=k, sposta=False)
