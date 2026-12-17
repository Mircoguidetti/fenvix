"""Spostamento di alberi fra core dopo la divisione (fase 2, voce C; piano in docs/rtl-fpga/fase2/SPOSTA.md §4).

Il calendario di un core è al più veloce quanto il suo minimo di Jackson (teste e code del calendario di oggi). Sul
64 core un core solo tiene un albero di circa 1.000 MUX e decide il VCPL (SPOSTA.md §1). `sposta` taglia il pezzo
connesso più grande dei nodi `op` del core collo in sottoalberi di al più S nodi e manda ognuno nel core più scarico
fra quelli da cui il collo si raggiunge in al più V salti sul toro. Ogni passo è una compilazione vera (`prova`):
si tiene se il VCPL scende, oppure se resta uguale e scende il minimo di Jackson più alto; al primo passo buttato
ci si ferma (SPOSTA.md §4: nelle corse misurate con V > 0 nessun passo è stato tenuto dopo un passo buttato).

Regole: i gruppi di `dividi.Grafo` (istruzione sola, catena di riporto, tutte le istruzioni di una memoria) si
spostano interi; i gruppi con una memoria non si spostano mai (`mem_core` non cambia); un gruppo toccato da due
sottoalberi si muove solo con il primo; il core di arrivo è fra i core già usati dal calendario; la `Divisione` di
partenza non si tocca.

sposta(W, div, prova, S, V, passi, errori) -> (div2, risultato, info)
  prova(div) -> (doc, prog, info) con info['vcpl'] e info['piano'] (il Piano del calendario); solleva un'eccezione
  di `errori` se la divisione non sta (registri, P_MAX, memoria). `risultato` è la prova della divisione tenuta.
"""
import collections
import heapq
import time

import dividi as D

S_SERIE, V_SERIE, PASSI_SERIE = 128, 4, 8     # misurati sul 64 core (SPOSTA.md §3); deciso da Claude, da rivedere
MIN_SOTTOALBERO = 2                            # un nodo solo non si sposta come albero


def jackson(nodi):
    """(minimo per core, core collo, insieme critico del collo).

    Teste: il primo ciclo possibile di ogni nodo rispettando le latenze degli archi (e +1 nello stesso core). Per
    ogni core, la regola di Jackson (si fa per primo, fra i nodi già arrivati, quello con la coda più lunga) dà la
    fine più tarda t + coda; il core con il massimo è il collo. L'insieme critico sono i nodi del tratto di lavoro
    continuo che finisce sul nodo che dà il massimo, con coda almeno uguale alla sua.
    """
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
    if not minimo:                               # nessun nodo nel calendario
        return minimo, None, []
    collo = max(sorted(minimo), key=lambda c: minimo[c])
    sched, j = dettagli[collo]
    qj = sched[j][2]
    k = j
    while k > 0 and sched[k - 1][0] == sched[k][0] - 1:
        k -= 1
    critico = [nodi[n] for (_t, n, q) in sched[k:j + 1] if q >= qj]
    return minimo, collo, critico


def taglia(nodi, core, collo, minimo, g, con_mem, S, V, NX, NY):
    """(nuova mappa istruzione -> core, radici dei sottoalberi spostati, istruzioni spostate)."""
    dentro = {z.n for z in nodi if z.core == collo and z.tipo == 'op'}
    if not dentro:
        return core, [], 0
    par = {n: n for n in dentro}

    def radice_di(x):
        while par[x] != x:
            par[x] = par[par[x]]
            x = par[x]
        return x
    lettori = collections.defaultdict(list)
    for z in nodi:
        if z.n in dentro:
            for s, _c in z.succ:
                if s.n in dentro:
                    par[radice_di(z.n)] = radice_di(s.n)
                    lettori[z.n].append(s.n)
    pezzi = collections.Counter(radice_di(n) for n in dentro)
    radice, _quanti = max(sorted(pezzi.items()), key=lambda rq: rq[1])
    pezzo = sorted(n for n in dentro if radice_di(n) == radice)
    padre = {n: lettori[n][0] for n in pezzo if len(set(lettori[n])) == 1}   # un solo lettore nel pezzo: figlio suo
    figli = collections.defaultdict(list)
    for n, p in padre.items():
        figli[p].append(n)
    misura = {}
    for n in pezzo:                              # figli prima dei padri: i nodi `op` sono in ordine topologico
        misura[n] = 1 + sum(misura[c] for c in figli[n])
    tagli = [n for n in pezzo if MIN_SOTTOALBERO <= misura[n] <= S and (n not in padre or misura[padre[n]] > S)]
    cand = [c for c in sorted(minimo) if c != collo and D.salti(c, collo, NX, NY) <= V]
    nuovo = dict(core)
    scelti, aggiunti, gia, istruzioni = [], collections.Counter(), set(), 0
    if not cand:
        return nuovo, scelti, 0
    for r in tagli:
        membri, pila = [], [r]
        while pila:
            x = pila.pop()
            membri.append(x)
            pila.extend(figli[x])
        vs = {g.vertice[nodi[x].k] for x in membri}
        if vs & con_mem or vs & gia:             # memoria mai; un gruppo già mosso in questo passo non si riscrive
            continue
        arrivo = min(cand, key=lambda c: (minimo[c] + aggiunti[c], c))
        gia |= vs
        quante = sum(len(g.gruppi[v]) for v in vs)
        aggiunti[arrivo] += quante
        istruzioni += quante
        for v in sorted(vs):
            for k in g.gruppi[v]:
                nuovo[k] = arrivo
        scelti.append(r)
    return nuovo, scelti, istruzioni


def sposta(W, div, prova, S=S_SERIE, V=V_SERIE, passi=PASSI_SERIE, errori=(Exception,)):
    if V < 1:
        raise ValueError('V deve essere almeno 1 (la regola di fermata è misurata solo con V > 0)')
    t0 = time.time()
    g = D.Grafo(W)
    con_mem = set(g.memoria_di.values())
    risultato = prova(div)
    vcpl0 = vcpl = risultato[2]['vcpl']
    core = div.core
    minimo, collo, _critico = jackson(risultato[2]['piano'].nodi)
    info = {'vcpl_prima': vcpl0, 'passi_tenuti': 0, 'passi_buttati': 0, 'sottoalberi': 0, 'istruzioni': 0,
            'fine': f'dopo {passi} passi', 'S': S, 'V': V, 'core_dividi': dict(div.core), 'km1_kahypar': True}
    for _passo in range(passi):
        nuovo, scelti, quante = taglia(risultato[2]['piano'].nodi, core, collo, minimo, g, con_mem, S, V,
                                       div.NX, div.NY)
        if not scelti:
            info['fine'] = 'nessun sottoalbero'
            break
        div2 = D.Divisione(nuovo, dict(div.mem_core), div.NX, div.NY, div.k, div.km1, div.secondi)
        try:
            r2 = prova(div2)
            m2, c2, _cr2 = jackson(r2[2]['piano'].nodi)
            tieni = r2[2]['vcpl'] < vcpl or (r2[2]['vcpl'] == vcpl and m2[c2] < minimo[collo])
        except errori as e:
            tieni, info['errore'] = False, str(e)[:200]
        if not tieni:
            info['passi_buttati'] += 1
            info['fine'] = 'primo passo buttato'
            break
        core, risultato, vcpl, minimo, collo = nuovo, r2, r2[2]['vcpl'], m2, c2
        info['passi_tenuti'] += 1
        info['sottoalberi'] += len(scelti)
        info['istruzioni'] += quante
    info['vcpl_dopo'] = vcpl
    info['secondi'] = time.time() - t0
    div_fine = div if core is div.core else D.Divisione(core, dict(div.mem_core), div.NX, div.NY, div.k, div.km1,
                                                         div.secondi)
    return div_fine, risultato, info
