"""Voce C, prototipo P2 (SPOSTA.md §3): spostare istruzioni fra core su una FPGA salvata da `salva_fpga.py`.

A ogni passo: teste e code del calendario di oggi, minimo di Jackson per ogni core (come `limite_calendario.py`), il
core con il minimo più alto (collo) e il suo insieme critico (i nodi del tratto di lavoro continuo che finisce sul
nodo che dà il massimo, con coda almeno uguale alla sua). Dai nodi `op` dell'insieme critico, i più urgenti prima
(coda più lunga, poi numero più basso), si prendono fino a B gruppi di `dividi.Grafo` senza memoria (istruzione sola o
catena di riporto, sempre interi) e ognuno va nel core, fra quelli dei suoi produttori e lettori nel grafo del
calendario (diversi dal collo: i core dei produttori, anche lontani attraverso gli invii, e dei lettori nello stesso
core; un lettore lontano non c'è perché il suo arco parte dal nodo `invio`, che sta nel core del produttore), con il minimo di Jackson più basso (a parità il numero più basso). Si rifà il
calendario vero (`calendario.pianifica`, con rete e registri) e si tiene il passo se il VCPL scende, oppure se resta
uguale e il minimo di Jackson più alto scende; altrimenti si butta e B si dimezza (con B = 1 buttato, il gruppo si
segna e non si riprova). Ci si ferma dopo N passi o quando non ci sono più candidati.
Differenza dal piano (SPOSTA.md §3 diceva un gruppo alla volta): B gruppi alla volta che si dimezzano quando il passo
è buttato, perché un gruppo solo su un core da circa 1.000 nodi cambia il VCPL di pochi cicli e un passo costa circa
5 s sul 64 core.

Modo `alberi` (dopo la prima prova, MISURATO: sul 64 core il core collo della FPGA 3 ha 1.023 MUX legati in un
solo albero, e spostarne pochi alla volta peggiora): nel core collo si prende il pezzo connesso più grande dei nodi
`op` (archi fra nodi dello stesso core), lo si taglia in sottoalberi (un nodo con un solo lettore nel pezzo è figlio di
quel lettore; si taglia dal basso ogni sottoalbero di al più S nodi il cui padre ne ha più di S) e ogni sottoalbero
va, fra i core che gli mandano valori da fuori, in quello con il punteggio più basso: minimo di Jackson del core +
nodi già mandati lì nello stesso passo − valori che il sottoalbero riceve da lui (gli invii che spariscono); a parità
il numero più basso (con V = 0). Una versione precedente, non più nel programma, sceglieva solo "il core che manda
più valori": tutto finiva nel core 15 e il VCPL peggiorava (numeri non salvati). I sottoalberi di un nodo solo non si spostano; i gruppi interi delle sue istruzioni si spostano insieme. Si tiene il passo con la stessa regola di sopra;
se è buttato, S si dimezza (fino a S_MIN = 8); se è tenuto, S torna al valore iniziale.

Variante `alberi S V` (V > 0): il core di arrivo è, fra i core da cui il collo si raggiunge in al più V salti (il toro va in un verso solo),
quello con minimo di Jackson + istruzioni già mandate lì più basso, senza guardare chi manda i valori (se nessun core
è a V salti, il sottoalbero resta dov'è). Un gruppo (per esempio una catena di riporto) toccato da due sottoalberi
si muove solo con il primo: il secondo sottoalbero resta dov'è.

Uso: [SPOSTA_SALVA=uscita.pkl] sposta_prova.py FPGA.pkl [N] [B] [alberi S [V]]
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
import dividi  # noqa: E402


def jackson(nodi):
    """(minimo per core, core collo, insieme critico del collo)."""
    testa = [0] * len(nodi)
    manca = [z.pred for z in nodi]
    pronti = [z for z in nodi if z.pred == 0]
    while pronti:
        z = pronti.pop()
        for s, c in z.succ:
            testa[s.n] = max(testa[s.n], testa[z.n] + c, testa[z.n] + 1 if s.core == z.core else 0)
            manca[s.n] -= 1
            if manca[s.n] == 0:
                pronti.append(s)
    per_core = collections.defaultdict(list)
    for z in nodi:
        per_core[z.core].append((testa[z.n], -z.prio, z.n))
    minimo, dettagli = {}, {}
    for c, v in per_core.items():
        v.sort()
        h, i, t, fine, arg, sched = [], 0, 0, -1, None, []
        while i < len(v) or h:
            if not h and v[i][0] > t:
                t = v[i][0]
            while i < len(v) and v[i][0] <= t:
                heapq.heappush(h, (v[i][1], v[i][2]))
                i += 1
            mq, n = heapq.heappop(h)
            sched.append((t, n, -mq))
            if t - mq > fine:
                fine, arg = t - mq, len(sched) - 1
            t += 1
        minimo[c] = fine
        dettagli[c] = (sched, arg)
    collo = max(sorted(minimo), key=lambda c: minimo[c])
    sched, j = dettagli[collo]
    qj = sched[j][2]
    k = j
    while k > 0 and sched[k - 1][0] == sched[k][0] - 1:
        k -= 1
    critico = [nodi[n] for (_t, n, q) in sched[k:j + 1] if q >= qj]
    return minimo, collo, critico


VICINI_TORO = 0
MIN_SOTTOALBERO, S_MIN = 2, 8                       # un nodo solo non si sposta come albero; S non scende sotto 8
NXY = (1, 1)


def taglia(P, core, collo, minimo, g, con_mem, S):
    """(nuova mappa dei core, sottoalberi spostati) per il modo `alberi`."""
    nodi = P.nodi
    dentro = {z.n for z in nodi if z.core == collo and z.tipo == 'op'}
    par = {n: n for n in dentro}

    def f(x):
        while par[x] != x:
            par[x] = par[par[x]]
            x = par[x]
        return x
    lettori = collections.defaultdict(list)
    for z in nodi:
        for s, _c in z.succ:
            if z.n in dentro and s.n in dentro:
                par[f(z.n)] = f(s.n)
                lettori[z.n].append(s.n)
    if not dentro:
        return core, []
    pezzi = collections.Counter(f(n) for n in dentro)
    radice, _quanti = max(sorted(pezzi.items()), key=lambda rq: rq[1])
    pezzo = sorted(n for n in dentro if f(n) == radice)
    padre = {n: lettori[n][0] for n in pezzo if len(set(lettori[n])) == 1}
    figli = collections.defaultdict(list)
    for n, p in padre.items():
        figli[p].append(n)
    ordine = sorted(pezzo)                          # figli prima dei padri: i nodi `op` sono in ordine topologico
    taglia_ = {}
    for n in ordine:
        taglia_[n] = 1 + sum(taglia_[c] for c in figli[n])
    tagli = [n for n in ordine if taglia_[n] <= S and (n not in padre or taglia_[padre[n]] > S) and taglia_[n] >= MIN_SOTTOALBERO]
    da_fuori = collections.defaultdict(collections.Counter)
    for z in nodi:
        for s, _c in z.succ:
            if s.n in dentro and z.n not in dentro and z.core != collo:
                da_fuori[s.n][z.core] += 1
    nuovo = dict(core)
    scelti = []
    aggiunti = collections.Counter()               # istruzioni già mandate a ogni core in questo passo
    gia = set()                                     # gruppi già mossi in questo passo
    for r in tagli:
        membri, pila = [], [r]
        while pila:
            x = pila.pop()
            membri.append(x)
            pila.extend(figli[x])
        conta = collections.Counter()
        for x in membri:
            conta.update(da_fuori[x])
        if not conta and not VICINI_TORO:
            continue
        vs = {g.vertice[nodi[x].k] for x in membri}
        if vs & con_mem or vs & gia:                # memoria mai; un gruppo già mosso in questo passo non si riscrive
            continue
        if VICINI_TORO:                             # variante: i core a al più VICINI_TORO salti verso il collo, i più scarichi
            cand = [c for c in sorted(minimo) if c != collo and dividi.salti(c, collo, NXY[0], NXY[1]) <= VICINI_TORO]
            if not cand:
                continue
            arrivo = min(cand, key=lambda c: (minimo[c] + aggiunti[c], c))
        else:
            arrivo = min(sorted(conta), key=lambda c: (minimo.get(c, 0) + aggiunti[c] - conta[c], c))
        gia |= vs
        aggiunti[arrivo] += sum(len(g.gruppi[v]) for v in vs)
        for v in sorted(vs):
            for k in g.gruppi[v]:
                nuovo[k] = arrivo
        scelti.append(r)
    return nuovo, scelti


def main():
    d = pickle.load(open(sys.argv[1], 'rb'))
    N = int(sys.argv[2]) if len(sys.argv) > 2 else 60
    B = int(sys.argv[3]) if len(sys.argv) > 3 else 16
    W, div, L, esporta = d['W'], d['div'], d['L'], d['esporta']
    g = dividi.Grafo(W)
    con_mem = set(g.memoria_di.values())

    def calendario_vero(core):
        div.core = core
        return C.pianifica(W, div, L, esporta)     # con rete e registri (ErroreCalendario se oltre 2.048)
    t0 = time.time()
    core = dict(div.core)
    P = calendario_vero(core)
    vcpl0 = vcpl = P.vcpl
    minimo, collo, critico = jackson(P.nodi)
    print(f'FPGA {d["fpga"]}: VCPL {vcpl} (salvato {d["vcpl"]}), minimo di Jackson più alto {minimo[collo]} nel core '
          f'{collo}, insieme critico {len(critico)} ({time.time() - t0:.0f} s)', flush=True)
    assert vcpl == d['vcpl']
    usati = sorted(set(core.values()))
    provati = set()
    spostati = 0
    alberi = len(sys.argv) > 4 and sys.argv[4] == 'alberi'
    S = S0 = int(sys.argv[5]) if len(sys.argv) > 5 else 128
    global VICINI_TORO, NXY
    VICINI_TORO = int(sys.argv[6]) if len(sys.argv) > 6 else 0
    NXY = (div.NX, div.NY)
    for passo in range(N):
        t0 = time.time()
        if alberi:
            nuovo, scelti = taglia(P, core, collo, minimo, g, con_mem, S)
            if not scelti:
                print('nessun sottoalbero: fine')
                break
            try:
                P2 = calendario_vero(nuovo)
                m2, c2, cr2 = jackson(P2.nodi)
                tieni = P2.vcpl < vcpl or (P2.vcpl == vcpl and m2[c2] < minimo[collo])
                motivo = f'VCPL {P2.vcpl}, minimo più alto {m2[c2]} (core {c2})'
            except C.ErroreCalendario as e:
                tieni, motivo = False, str(e)
            if tieni:
                core, P, vcpl, minimo, collo, critico = nuovo, P2, P2.vcpl, m2, c2, cr2
                spostati += len(scelti)
                S = S0                                  # passo tenuto: si riparte dalla S iniziale
            elif S > S_MIN:
                S //= 2
            else:
                print(f'passo {passo + 1}: {len(scelti)} sottoalberi, buttato: {motivo}; S al minimo: fine')
                break
            print(f'passo {passo + 1}: {len(scelti)} sottoalberi, {"tenuto" if tieni else "buttato"}: {motivo}; '
                  f'VCPL {vcpl}, S {S} ({time.time() - t0:.0f} s)', flush=True)
            continue
        vicini_di = collections.defaultdict(set)
        for z in P.nodi:
            for s, _c in z.succ:
                vicini_di[z.n].add(s.core)
                vicini_di[s.n].add(z.core)
        scelti, nuovo = [], dict(core)
        visti = set()
        for z in sorted((z for z in critico if z.tipo == 'op'), key=lambda z: (-z.prio, z.n)):
            v = g.vertice[z.k]
            if v in con_mem or v in provati or v in visti:
                continue
            dove = sorted(c for c in vicini_di[z.n] if c != collo and c in minimo)
            if not dove:
                continue
            arrivo = min(dove, key=lambda c: (minimo[c], c))
            visti.add(v)
            for k in g.gruppi[v]:
                nuovo[k] = arrivo
            scelti.append(v)
            if len(scelti) >= B:
                break
        if not scelti:
            print('nessun candidato: fine')
            break
        try:
            P2 = calendario_vero(nuovo)
            ok = True
        except C.ErroreCalendario as e:
            ok, motivo = False, str(e)
        if ok:
            m2, c2, cr2 = jackson(P2.nodi)
            tieni = P2.vcpl < vcpl or (P2.vcpl == vcpl and m2[c2] < minimo[collo])
            motivo = f'VCPL {P2.vcpl}, minimo più alto {m2[c2]} (core {c2})'
        else:
            tieni = False
        if tieni:
            core, P, vcpl, minimo, collo, critico = nuovo, P2, P2.vcpl, m2, c2, cr2
            spostati += len(scelti)
        else:
            if B == 1:
                provati.update(scelti)
            B = max(1, B // 2)
        print(f'passo {passo + 1}: {len(scelti)} gruppi, {"tenuto" if tieni else "buttato"}: {motivo}; VCPL {vcpl}, '
              f'B {B} ({time.time() - t0:.0f} s)', flush=True)
    div.core = core
    assert set(core.values()) <= set(usati)
    if os.environ.get('SPOSTA_SALVA'):          # la FPGA con la divisione nuova, per avanti_indietro_prova.py
        d2 = dict(d, vcpl=vcpl)
        d2['div'].core = core
        with open(os.environ['SPOSTA_SALVA'], 'wb') as fh:
            pickle.dump(d2, fh, protocol=pickle.HIGHEST_PROTOCOL)
    print(f'RISULTATO: VCPL {vcpl0} -> {vcpl} ({100 * (vcpl - vcpl0) / vcpl0:+.1f}%), {'sottoalberi' if alberi else 'gruppi'} spostati {spostati}')


if __name__ == '__main__':
    main()
