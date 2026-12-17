"""Voce C, prototipo P1 (SPOSTA.md §3): calendario "avanti e indietro" su una FPGA salvata da `salva_fpga.py`.

Varianti, tutte sul grafo vero di `calendario.pianifica` (stessa divisione, stessi nodi):
- oggi: il calendario di `calendario._calendario` (priorità = coda `prio`);
- (a) controllo: collegamenti della rete ignorati (`_percorso` vuoto; gli arrivi restano: un arrivo per core di
  arrivo per ciclo, e il ritardo L + salti + 1 degli invii resta); non è un calendario valido, misura solo quanto pesa
  la contesa sui collegamenti (SPOSTA.md §3 diceva "collegamenti e arrivi": gli arrivi non sono tolti);
- (b) avanti e indietro: un calendario all'indietro sul grafo rovesciato (un nodo per ciclo per core, almeno un ciclo
  su ogni arco: max(contributo, 1), testa di ogni nodo = la sua durata; fra i nodi pronti di un core prima quello con
  il tempo più tardo nell'ultimo calendario in avanti, a parità il numero più basso) dà a ogni nodo b = distanza
  minima dalla fine tenendo conto dei core occupati dopo di lui; il calendario in avanti vero (con la rete) usa b
  come priorità. Si ripete GIRI volte e si tiene il VCPL migliore.
- (c) il calendario ripetuto di `calendario_ripetuto_prova.py` (pesi sulle attese della catena critica; le sue
  due funzioni sono copiate qui perché quel file lavora già quando lo si importa).
Per (b) e (c) ogni calendario passa anche dal controllo vero dei registri (`_registri`, al più 2.048 per core): un
giro che lo supera non conta. Stampa il VCPL di ogni variante e i secondi. Uso: avanti_indietro_prova.py FPGA.pkl [GIRI]
"""
import collections
import heapq
import os
import pickle
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(QUI, '..', 'compilatore'), os.path.join(QUI, '..', 'motore'),
                os.path.join(QUI, '..', '..', 'fase1', 'fnxir')]
import calendario as C  # noqa: E402

ORIG_CAL, ORIG_PRI, ORIG_PERC, ORIG_REG = C._calendario, C._priorita, C._percorso, C._registri


def durata(z, L):
    return L + z.h + 1 if z.tipo in ('invio', 'copia') else L


def indietro(nodi, L):
    """b[n] del calendario all'indietro (vedi sopra); usa z.t dell'ultimo calendario in avanti."""
    manca = [len(z.succ) for z in nodi]
    pred = [[] for _ in nodi]
    for z in nodi:
        for s, c in z.succ:
            pred[s.n].append((z, max(c, 1)))
    pronto = [durata(z, L) for z in nodi]
    attesa = [(pronto[z.n], -z.t, z.n) for z in nodi if manca[z.n] == 0]
    heapq.heapify(attesa)
    libero = collections.defaultdict(list)
    b = [None] * len(nodi)
    fatti, t = 0, 0
    while fatti < len(nodi):
        while attesa and attesa[0][0] <= t:
            _r, q, n = heapq.heappop(attesa)
            heapq.heappush(libero[nodi[n].core], (q, n))
        for c in list(libero):
            h = libero[c]
            _q, n = heapq.heappop(h)
            if not h:
                del libero[c]
            b[n] = t
            fatti += 1
            for a, cc in pred[n]:
                pronto[a.n] = max(pronto[a.n], t + cc)
                manca[a.n] -= 1
                if manca[a.n] == 0:
                    heapq.heappush(attesa, (max(pronto[a.n], t + 1), -a.t, a.n))
        if libero:
            t += 1
        elif attesa:
            t = max(t + 1, attesa[0][0])
    return b


def catena_critica(nodi):
    # la stessa di calendario_ripetuto_prova.py (che non si può importare: lavora quando lo si importa)
    pred = collections.defaultdict(list)
    for z in nodi:
        for s, c in z.succ:
            pred[s.n].append((z, c))
    z = max(nodi, key=lambda z: z.t)
    out = []
    while True:
        ps = pred.get(z.n)
        if not ps:
            break

        def pr(p, c):
            return max(p.t + c, p.t + 1 if p.core == z.core else p.t)
        p, c = max(ps, key=lambda pc: pr(*pc))
        out.append((z, z.t - pr(p, c)))
        z = p
    return out


def topologico_inverso(nodi):
    pred, ordine = [z.pred for z in nodi], []
    pronti = [z for z in nodi if z.pred == 0]
    while pronti:
        z = pronti.pop()
        ordine.append(z)
        for s, _c in z.succ:
            pred[s.n] -= 1
            if pred[s.n] == 0:
                pronti.append(s)
    return ordine[::-1]


def con_priorita(P, NX, NY, L, valori, W=None):
    """calendario vero con le priorità date; con W controlla anche i registri (`_registri` vero): VCPL o None se
    un core supera 2.048 registri."""
    def pri(nodi, L_):
        for z in nodi:
            z.prio = valori[z.n]
    C._priorita = pri
    try:
        ORIG_CAL(P, NX, NY, L)
    finally:
        C._priorita = ORIG_PRI
    if W is not None:
        P.reg, P.registri_usati = {}, {}
        try:
            ORIG_REG(P, W)
        except C.ErroreCalendario:
            return None
    return P.vcpl


def main():
    d = pickle.load(open(sys.argv[1], 'rb'))
    giri = int(sys.argv[2]) if len(sys.argv) > 2 else 4
    W, div, L, esporta = d['W'], d['div'], d['L'], d['esporta']
    preso = {}

    def cal(P, NX, NY, L_):
        preso['P'] = (P, NX, NY)
        ORIG_CAL(P, NX, NY, L_)
    C._calendario = cal
    C._registri = lambda P, W_: None
    t0 = time.time()
    try:
        C.pianifica(W, div, L, esporta)
    finally:
        C._calendario, C._registri = ORIG_CAL, ORIG_REG
    P, NX, NY = preso['P']
    nodi = P.nodi
    oggi = P.vcpl
    print(f'FPGA {d["fpga"]}: nodi {len(nodi)}; VCPL salvato {d["vcpl"]}, oggi rifatto {oggi} ({time.time() - t0:.0f} s)',
          flush=True)
    assert oggi == d['vcpl']
    tempi_oggi = [z.t for z in nodi]
    prio_oggi = [z.prio for z in nodi]
    # (a) collegamenti ignorati
    t0 = time.time()
    C._percorso = lambda a, b_, NX_, NY_: []
    try:
        ORIG_CAL(P, NX, NY, L)
    finally:
        C._percorso = ORIG_PERC
    print(f'(a) collegamenti ignorati (non valido): VCPL {P.vcpl} ({time.time() - t0:.0f} s)', flush=True)
    # (b) avanti e indietro
    for z, t in zip(nodi, tempi_oggi):
        z.t = t
    migliore = oggi
    for g in range(giri):
        t0 = time.time()
        b = indietro(nodi, L)
        v = con_priorita(P, NX, NY, L, b, W)
        migliore = min(migliore, v if v is not None else migliore)
        reg = max(P.registri_usati.values()) if v is not None else 'oltre 2.048'
        print(f'(b) giro {g + 1}: indietro {max(b) + 0} cicli, avanti VCPL {v}, registri al più {reg}, migliore {migliore} '
              f'({time.time() - t0:.0f} s)', flush=True)
    print(f'RISULTATO (b): oggi {oggi} -> {migliore} ({100 * (migliore - oggi) / oggi:+.1f}%)')
    # (c) calendario ripetuto: pesi sulle attese della catena critica, come calendario_ripetuto_prova.py
    for z, t, p in zip(nodi, tempi_oggi, prio_oggi):
        z.t, z.prio = t, p
    ordine = topologico_inverso(nodi)
    peso = collections.Counter()
    migliore_c = oggi
    for g in range(giri):
        for z, persi in catena_critica(nodi):
            if persi > 0:
                peso[z.n] += persi
        val = [0] * len(nodi)
        for z in ordine:
            val[z.n] = max([durata(z, L) + peso[z.n]] + [c + val[s.n] for s, c in z.succ])
        v = con_priorita(P, NX, NY, L, val, W)
        migliore_c = min(migliore_c, v if v is not None else migliore_c)
        print(f'(c) giro {g + 1}: VCPL {v}, migliore {migliore_c}', flush=True)
    print(f'RISULTATO (c): oggi {oggi} -> {migliore_c} ({100 * (migliore_c - oggi) / oggi:+.1f}%)')


if __name__ == '__main__':
    main()
