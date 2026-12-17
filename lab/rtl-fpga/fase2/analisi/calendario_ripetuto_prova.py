# T6 voce C, prototipo di analisi (MISURATO, non nel compilatore): catena critica del calendario realizzato; ai nodi
# della catena che hanno aspettato si aggiunge un peso (i cicli persi), la priorità si ricalcola come cammino più lungo
# con i pesi, si ripete GIRI volte e si tiene il migliore. Uso: calendario_ripetuto_prova.py FILE.fnx F,k [GIRI]
import sys, collections, time
sys.path[:0]=['/home/claude/fenvix/lab/rtl-fpga/fase2/compilatore','/home/claude/fenvix/lab/rtl-fpga/fase2/motore','/home/claude/fenvix/lab/rtl-fpga/fase1/fnxir']
import calendario as C, compila_fpga as CF, fnx
GIRI=int(sys.argv[3]) if len(sys.argv)>3 else 8
orig_cal, orig_pri = C._calendario, C._priorita
STAMPA=[]
def catena_critica(nodi):
    # più semplice di analisi/attese.py (nodo finale per t, primo nodo non contato): è un prototipo, e i numeri di
    # risultati/attese.txt sono misurati con questa versione
    pred = collections.defaultdict(list)
    for z in nodi:
        for s, c in z.succ: pred[s.n].append((z, c))
    z = max(nodi, key=lambda z: z.t); out=[]
    while True:
        ps = pred.get(z.n)
        if not ps: break
        pr = lambda p, c: max(p.t + c, p.t + 1 if p.core == z.core else p.t)
        p, c = max(ps, key=lambda pc: pr(*pc))
        out.append((z, z.t - pr(p, c)))
        z = p
    return out
def topologico_inverso(nodi):
    pred, ordine = [z.pred for z in nodi], []
    pronti = [z for z in nodi if z.pred == 0]
    while pronti:
        z = pronti.pop(); ordine.append(z)
        for s, _c in z.succ:
            pred[s.n] -= 1
            if pred[s.n] == 0: pronti.append(s)
    return ordine[::-1]
def cal(P, NX, NY, L):
    t0=time.time()
    orig_cal(P, NX, NY, L)
    best = P.vcpl; bt = [z.t for z in P.nodi]; v0=best
    peso = collections.Counter()
    ordine = None
    for g in range(GIRI):
        for z, persi in catena_critica(P.nodi):
            if persi > 0: peso[z.n] += persi
        def pri(nodi, L):
            nonlocal ordine
            if ordine is None:
                orig_pri(nodi, L)
                ordine = topologico_inverso(nodi)
            for z in ordine:
                proprio = (L + z.h + 1 if z.tipo in ('invio','copia') else L) + peso[z.n]
                z.prio = max([proprio] + [c + s.prio for s, c in z.succ])
        C._priorita = pri
        try: orig_cal(P, NX, NY, L)
        finally: C._priorita = orig_pri
        if P.vcpl < best: best, bt = P.vcpl, [z.t for z in P.nodi]
    for z, t in zip(P.nodi, bt): z.t = t
    P.vcpl = best
    STAMPA.append((v0, best, round(time.time()-t0,1)))
C._calendario = cal
f = fnx.leggi_testo(open(sys.argv[1]).read())
F, k = (int(x) for x in sys.argv[2].split(','))
t=time.time(); d,p,info = CF.compila_fpga(f, F, k=k)
print('VCPL', info['vcpl'], 'prima/dopo/secondi per calendario', STAMPA, round(time.time()-t), 's')
