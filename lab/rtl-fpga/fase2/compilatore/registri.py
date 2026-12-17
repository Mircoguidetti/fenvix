"""Riparto dei registri (fase 2, T3 passo 5; piano in docs/rtl-fpga/fase2/REGISTRI.md §2).

Al carico di lr10 un core può superare i 2.048 registri perché legge troppi valori fissi (ingressi, valori dello
scambio fra FPGA, costanti, copie di parole di stato), che l'host scrive nei registri prima del ciclo 0 e che quindi
sono vivi tutti insieme (REGISTRI.md §1). `ripara` sposta i lettori di quei valori in core vicini, prima dello
spostamento di alberi (voce C), e restituisce una divisione nuova in cui nessun core supera 2.048 registri.

Ogni giro: calendario vero senza tetto (`pianifica(..., solo_conto=True)`); per ogni core sopra 2.048 − M, candidati
= sottoalberi di al più S nodi `op` presi da tutti i pezzi connessi del core, nodi singoli compresi (gruppi di
`dividi.Grafo` interi, gruppi con una memoria mai); guadagno stimato = somma, sui valori fissi letti dal candidato,
di (nodi del candidato che lo leggono) / (nodi del core che lo leggono), più 1 per ogni parola di stato di cui il
candidato scrive il `next` se nessun altro nodo del core la legge (il padrone segue chi scrive il `next`), più 1 per
ogni uscita del chip o valore `next` scritto dal candidato e letto da nessun altro nodo del core (vivono fino alla fine
del Vcycle, come un valore fisso: l'uscita per sempre, il `next` fino alla sua `scrivi`; il `next` aggiunto dopo la
misura sul caso `scrive_stato`, dove il core d'arrivo stimato a 1.984 ne aveva 2.718; cambio rispetto al piano, che non contava i temporanei, dopo la misura sul caso (c) di
`test_registri.py`: 2.200 uscite vive fino alla fine; gli altri temporanei restano fuori dalla stima: contarli tutti
faceva rimbalzare gli spostamenti fra due core, misurato sul caso (d)); si sposta
un candidato alla volta (il guadagno più alto, ricalcolato dopo ogni spostamento) nel core entro V salti, anche
vuoto, con il conto stimato più basso che resta al più 2.048 − M con quello che riceve, finché il conto stimato del
core scende sotto 2.048 − M. Il giro dopo ricalcola sul calendario vero.
Ci si ferma quando nessun core supera 2.048; `ErroreRegistri` se un giro non sposta niente o dopo `giri_max` giri.

ripara(W, div, L, esporta=None, M, S, V, giri_max) -> (Divisione nuova, info)
info: giri, candidati, istruzioni spostate, prima / dopo (registri), stima_finale (giro -> core -> conto stimato a
fine giro), stima_arrivo (giro -> core d'arrivo -> conto stimato a fine giro), M, S, V, secondi.
"""
import collections
import heapq
import time

import calendario as C
import dividi as D

R = 2048
M_SERIE, S_SERIE, V_SERIE, GIRI_SERIE = 64, 128, 4, 8      # deciso da Claude, da rivedere (REGISTRI.md §2)


def _candidati(nodi, c, g, con_mem, S):
    """Sottoalberi (radice, membri) dei nodi `op` del core c: tutti i pezzi, nodi singoli compresi."""
    dentro = {z.n for z in nodi if z.core == c and z.tipo == 'op'}
    lettori = collections.defaultdict(set)
    for z in nodi:
        if z.n in dentro:
            for s, _ in z.succ:
                if s.n in dentro:
                    lettori[z.n].add(s.n)
    padre = {n: next(iter(lettori[n])) for n in dentro if len(lettori[n]) == 1}
    figli = collections.defaultdict(list)
    for n, p in padre.items():
        figli[p].append(n)
    misura = {}
    for n in sorted(dentro):                     # i nodi `op` sono in ordine topologico: figli prima dei padri
        misura[n] = 1 + sum(misura[f] for f in figli[n])
    out = []
    for n in sorted(dentro):
        if misura[n] <= S and (n not in padre or misura[padre[n]] > S):
            membri, pila = [], [n]
            while pila:
                x = pila.pop()
                membri.append(x)
                pila.extend(figli[x])
            vs = {g.vertice[nodi[x].k] for x in membri}
            if vs & con_mem:
                continue
            out.append((n, vs))
    return out


def ripara(W, div, L, esporta=None, M=M_SERIE, S=S_SERIE, V=V_SERIE, giri_max=GIRI_SERIE):
    t0 = time.time()
    g = D.Grafo(W)
    con_mem = set(g.memoria_di.values())
    next_di = {x: n for s in W.stato.values() for x, n in zip(s['parole'], s['next'])}
    di_next = collections.defaultdict(list)       # valore del next -> parole di stato
    for x, n in next_di.items():
        di_next[n].append(x)
    uscite = {x for _n, _w, xs in W.uscite for x in xs}
    lunghi = uscite | set(di_next)   # vivi fino alla fine del Vcycle: uscite del chip e `next` (scritti con `scrivi`)
    NX, NY = div.NX, div.NY
    core = dict(div.core)
    soglia = R - M
    info = {'giri': 0, 'candidati': 0, 'istruzioni': 0, 'prima': None, 'dopo': None, 'stima_finale': {},
            'stima_arrivo': {},
            'M': M, 'S': S, 'V': V}
    for giro in range(1, giri_max + 1):
        d_ora = D.Divisione(core, dict(div.mem_core), NX, NY, div.k, div.km1, div.secondi)
        P = C.pianifica(W, d_ora, L, esporta, solo_conto=True)
        usati = dict(P.registri_usati)
        if info['prima'] is None:
            info['prima'] = {c: n for c, n in usati.items() if n > R}
        if max(usati.values(), default=0) <= R:
            info['dopo'] = max(usati.values(), default=0)
            break
        info['giri'] = giro
        nodi = P.nodi
        # valori fissi per core: ingressi, costanti, copie di stato (il padrone tiene la sua parola)
        fissi = {}
        for c in set(usati):
            f = set(P.ingr.get(c, ())) | set(P.cost.get(c, {}))
            fissi[c] = f
        for x, o in P.padrone.items():
            for c in P.copie[x]:
                fissi.setdefault(c, set()).add(x)
            fissi.setdefault(o, set()).add(('padrone', x))
        stima = collections.Counter(usati)
        nuovo_core = dict(core)
        presenti = {c: set(v) for c, v in fissi.items()}
        mossi = set()
        fine_giro = {}
        arrivi = set()
        for c in sorted((c for c in usati if usati[c] > soglia), key=lambda c: (-usati[c], c)):
            cand = _candidati(nodi, c, g, con_mem, S)
            del_core = [z for z in nodi if z.core == c and z.tipo == 'op']
            nodo_di = collections.defaultdict(list)          # istruzione -> nodi `op` del core c
            for z in del_core:
                nodo_di[z.k].append(z)
            membri_di = {r: [z for v in vs for k in g.gruppi[v] for z in nodo_di.get(k, ())] for r, vs in cand}
            chi = collections.defaultdict(set)     # valore fisso o parola di stato -> nodi del core c che lo leggono
            chi_t = collections.defaultdict(set)   # valore scritto nel core c -> nodi del core c che lo leggono
            for z in del_core:
                for x in set(z.legge):
                    if x in fissi.get(c, ()) or x in next_di:
                        chi[x].add(z.n)
                    else:
                        chi_t[x].add(z.n)

            def temporanei(zs, ids):
                """uscite del chip e valori `next` scritti dal candidato e letti da nessun altro nodo del core: vivono
                fino alla fine del Vcycle (`calendario._alloca`), escono dal core con lui"""
                return sum(1 for z in zs if z.scrive in lunghi and not (chi_t.get(z.scrive, set()) - ids))

            def scritte(zs):
                """parole di stato di cui il core c è padrone e il candidato scrive il `next`"""
                return {x for z in zs if z.scrive is not None for x in di_next.get(z.scrive, ())
                        if P.padrone.get(x) == c}

            def porta(zs):
                """valori fissi e copie che il candidato porta nel core d'arrivo, e parole di cui diventa padrone"""
                vals = {x for z in zs for x in z.legge if x in fissi.get(c, ()) or x in next_di}
                return (vals | {('padrone', x) for x in scritte(zs)}
                        | {('uscita', z.scrive) for z in zs if z.scrive in lunghi})

            def guadagno(zs):
                ids = {z.n for z in zs}
                quanti = collections.Counter(x for z in zs for x in set(z.legge) if x in fissi.get(c, ()))
                gq = sum(q / len(chi[x]) for x, q in quanti.items() if chi[x])
                gq += sum(1 for x in scritte(zs) if not (chi.get(x, set()) - ids))
                return gq + temporanei(zs, ids)

            def liberati(zs):
                """registri fissi che il core c non tiene più dopo lo spostamento (conto sulla stima)"""
                ids = {z.n for z in zs}
                n = 0
                for x in {x for z in zs for x in set(z.legge) if x in chi}:
                    prima = bool(chi[x])
                    chi[x] -= ids
                    if prima and not chi[x] and x in fissi.get(c, ()):
                        n += 1
                n += sum(1 for x in scritte(zs) if not chi.get(x))
                n += temporanei(zs, ids)
                for x in {x for z in zs for x in set(z.legge) if x in chi_t}:
                    chi_t[x] -= ids
                return n
            coda = [(-guadagno(membri_di[r]), r) for r, _ in cand]
            heapq.heapify(coda)
            vertici = dict(cand)
            vicini = [d for d in range(NX * NY) if d != c and D.salti(d, c, NX, NY) <= V]
            while coda and stima[c] >= soglia:
                ng, r = heapq.heappop(coda)
                if vertici[r] & mossi:
                    continue
                zs = membri_di[r]
                gq = guadagno(zs)
                if gq != -ng:                      # guadagno cambiato dopo uno spostamento: si rimette in coda
                    if gq > 0:
                        heapq.heappush(coda, (-gq, r))
                    continue
                if gq <= 0:
                    break
                cosa = porta(zs)
                ok = []
                for d in vicini:
                    pd = presenti.get(d, set())
                    nuovi = sum(1 for x in cosa if x not in pd and ('padrone', x) not in pd)
                    if stima[d] + nuovi <= soglia:
                        ok.append((stima[d] + nuovi, d, nuovi))
                if not ok:
                    continue
                _s, d, nuovi = min(ok)
                stima[c] -= liberati(zs)
                stima[d] += nuovi
                arrivi.add(d)
                presenti.setdefault(d, set()).update(cosa)
                mossi |= vertici[r]
                for v in vertici[r]:
                    for k in g.gruppi[v]:
                        nuovo_core[k] = d
                info['candidati'] += 1
                info['istruzioni'] += sum(len(g.gruppi[v]) for v in vertici[r])
            fine_giro[c] = stima[c]
        info['stima_finale'][giro] = fine_giro
        info['stima_arrivo'][giro] = {d: stima[d] for d in sorted(arrivi)}
        if not mossi:
            peggiore = max(sorted(usati), key=lambda c: usati[c])
            raise C.ErroreRegistri(f'riparto dei registri: giro {giro} senza spostamenti, core {peggiore}: '
                                   f'{usati[peggiore]} registri, più di 2.048')
        core = nuovo_core
    else:
        d_ora = D.Divisione(core, dict(div.mem_core), NX, NY, div.k, div.km1, div.secondi)
        P = C.pianifica(W, d_ora, L, esporta, solo_conto=True)
        usati = P.registri_usati
        if max(usati.values(), default=0) > R:
            peggiore = max(sorted(usati), key=lambda c: usati[c])
            raise C.ErroreRegistri(f'riparto dei registri: dopo {giri_max} giri core {peggiore}: '
                                   f'{usati[peggiore]} registri, più di 2.048')
        info['dopo'] = max(usati.values(), default=0)
    info['secondi'] = time.time() - t0
    return D.Divisione(core, dict(div.mem_core), NX, NY, div.k, div.km1, div.secondi), info
