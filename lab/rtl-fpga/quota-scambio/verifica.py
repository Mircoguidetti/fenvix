"""Controllo di un calendario scritto a parte dalle regole dell'ISA (v2 §2-4, v4 §2.2, §3, §5.4), senza usare gli archi del grafo né
lista.cpp: parte dal programma FNX-W e rilegge chi c'è in quale core a quale ciclo. Torna la lista degli errori (vuota = giusto).
Conta anche i registri nelle due parti del banco (R - Rn = 1.792 della pipeline, Rn = 256 della rete) e la cassetta."""
import collections

from legalizza import CAMPI_REG
from rete import COPIA, GIRA, INVIO, L, OP, SCRIVI, XINVIO, XRCV

MAX = 8                 # errori scritti per tipo


def percorso(a, b, NX, NY):
    """collegamenti (nodo, verso) dei salti, prima x poi y (ISA §4)."""
    out, x, y = [], a % NX, a // NX
    while x != b % NX:
        out.append((x, y, 'x'))
        x = (x + 1) % NX
    while y != b // NX:
        out.append((x, y, 'y'))
        y = (y + 1) % NY
    return out


def verifica(g, t, P, a=None):
    """g: Grafo; t: ciclo di ogni nodo; P: periodo; a: {(FPGA che manda, casella): scadenza del lotto} o None (niente XRCV)."""
    f, W, err = g.f, g.f.W, collections.defaultdict(list)
    NX, NY = f.NX, f.NY
    t = [int(x) for x in t]
    core, tipo, dest, val = g.core.tolist(), g.tipo.tolist(), g.dest.tolist(), g.val.tolist()
    cost = {d['rd'] for d in W.istr if d['nome'] == 'SET'}
    stato = {x for s in W.stato.values() for x in s['parole']}
    nxt = {x: n for s in W.stato.values() for x, n in zip(s['parole'], s['next'])}
    host = {x for d in W.ingressi.values() for x in d['parole']} - set(f.arrivi)
    pronto = {}                                         # (core, valore) -> primo ciclo in cui si legge
    posti, fili, arrivi = set(), set(), set()
    scrive, copia = {}, {}                              # parola di stato -> (core, ciclo); (parola, core) -> ciclo d'arrivo
    istr_di = {}
    ops = [k for k, d in enumerate(W.istr) if d['nome'] != 'SET']
    nodi_op = [n for n in range(g.n) if tipo[n] == OP]
    k_di = {n: f.k_di[n] for n in nodi_op}
    if sorted(k_di.values()) != ops:
        err['istruzioni mancanti o doppie'].append(len(nodi_op))

    def segna(chi, quando, n):
        if chi in pronto:
            err['valore scritto due volte'].append((chi, n))
        pronto[chi] = quando
    for n in range(g.n):
        c, q = core[n], t[n]
        if q < 0 or (c, q) in posti:
            err['due istruzioni nello stesso ciclo'].append((c, q))
        posti.add((c, q))
        fine = q + L
        if tipo[n] in (INVIO, COPIA, GIRA):
            via = percorso(c, dest[n], NX, NY)
            for i, x in enumerate(via):
                if (x, q + L + i) in fili:
                    err['scontro su un collegamento'].append((n, x))
                fili.add((x, q + L + i))
            if (dest[n], q + L + len(via)) in arrivi:
                err['due arrivi insieme'].append((n, dest[n]))
            arrivi.add((dest[n], q + L + len(via)))
            fine = q + L + len(via) + 1
        if fine > P:
            err['effetto dopo la fine del periodo'].append((n, fine))
        if tipo[n] == OP:
            istr_di[k_di[n]] = n
            rd = W.istr[k_di[n]]['rd']
            if rd is not None:
                segna((c, rd), fine, n)
        elif tipo[n] in (INVIO, GIRA):
            segna((dest[n], val[n]), fine, n)
        elif tipo[n] == XRCV:
            segna((c, val[n]), fine, n)
            if a is None or q < a[f.arrivi[val[n]]]:
                err['XRCV prima della scadenza'].append((n, q))
        elif tipo[n] == SCRIVI:
            if val[n] in scrive:
                err['stato scritto due volte'].append(val[n])
            scrive[val[n]] = (c, q)
        elif tipo[n] == COPIA:
            copia[(val[n], dest[n])] = fine
    if set(scrive) != stato:
        err['stato senza scrittura'].append(len(stato - set(scrive)))
    ultima = {}                                         # (core, valore) -> ultima lettura

    def legge(n, x):
        c, q = core[n], t[n]
        ultima[c, x] = max(ultima.get((c, x), -1), q)
        if x in cost or x in host or (a is None and x in f.arrivi):
            return
        if x in stato:                                  # si legge il valore vecchio: prima che parta la scrittura nuova
            if scrive[x][0] == c:
                if q >= scrive[x][1]:
                    err['stato letto con la scrittura in volo'].append((n, x))
            elif (x, c) not in copia:
                err['copia dello stato che non arriva'].append((n, x))
            elif q >= copia[x, c] - (L + len(percorso(scrive[x][0], c, NX, NY)) + 1) + 1:
                err['stato letto con la copia in volo'].append((n, x))
        elif pronto.get((c, x), P + 1) > q:
            err['valore letto prima che ci sia'].append((n, x))
    mem = collections.defaultdict(list)
    for n in range(g.n):
        if tipo[n] == OP:
            d = W.istr[k_di[n]]
            for campo in CAMPI_REG:
                if campo in d:
                    legge(n, d[campo])
            if 'mem' in d:
                mem[d['mem']].append((k_di[n], d['nome'], t[n], core[n]))
        elif tipo[n] in (INVIO, GIRA):
            legge(n, val[n])
        elif tipo[n] in (SCRIVI, COPIA, XINVIO):
            legge(n, nxt[val[n]])
    for m, v in mem.items():
        v.sort()
        lst = [x for x in v if x[1] == 'LST']
        if len({x[3] for x in v}) > 1:
            err['memoria in due core'].append(m)
        if any(x[2] >= y[2] for x, y in zip(lst, lst[1:])):
            err['LST fuori ordine'].append(m)
        for x in v:
            if x[1] == 'LLD' and any((y[0] > x[0]) != (y[2] > x[2]) for y in lst):
                err['LLD dalla parte sbagliata di una LST'].append(m)
    mandati = {val[n] for n in range(g.n) if tipo[n] == XINVIO}
    if mandati != set(f.esporta):
        err['XSEND mancanti'].append(len(set(f.esporta) - mandati))
    # registri nelle due parti, e cassetta
    uscite = {x for _n, _w, xs in W.uscite for x in xs}
    ev, fissi, cassetta = collections.defaultdict(list), collections.Counter(), collections.Counter()
    for n in range(g.n):
        c, q = core[n], t[n]
        if tipo[n] == OP and W.istr[k_di[n]]['rd'] is not None:
            x = W.istr[k_di[n]]['rd']
            fine = P if x in uscite else max(q, ultima.get((c, x), q))
            ev['pipeline', c] += [(q, 1), (max(fine, q + 1), -1)]
        elif tipo[n] == XRCV:
            cassetta[c] += 1
            ev['pipeline', c] += [(q, 1), (max(q + 1, ultima.get((c, val[n]), q)), -1)]
        elif tipo[n] in (INVIO, GIRA):
            ev['rete', dest[n]] += [(q, 1), (max(q + 1, ultima.get((dest[n], val[n]), q)), -1)]
        elif tipo[n] == SCRIVI:
            fissi['pipeline', c] += 1
        elif tipo[n] == COPIA:
            fissi['rete', dest[n]] += 1
    for c, x in ultima:
        if x in cost or x in host or (a is None and x in f.arrivi):
            fissi['pipeline', c] += 1
    usati = {}
    for chi in set(ev) | set(fissi):
        ora = massimo = 0
        for _q, d in sorted(ev[chi]):
            ora += d
            massimo = max(massimo, ora)
        usati[chi] = massimo + fissi[chi]
    parole = collections.Counter()                      # parole di programma: istruzioni e NOP nei buchi
    per_core = collections.defaultdict(list)
    for c, q in posti:
        per_core[c].append(q)
    for c, qq in per_core.items():
        qq.sort()
        parole[c] = len(qq) + sum(1 for x, y in zip([-1] + qq, qq) if y > x + 1)
    conti = dict(pipeline=max((v for (z, _c), v in usati.items() if z == 'pipeline'), default=0),
                 rete=max((v for (z, _c), v in usati.items() if z == 'rete'), default=0),
                 cassetta=max(cassetta.values(), default=0), parole=max(parole.values(), default=0))
    return {k: v[:MAX] for k, v in err.items()}, conti


def verifica_lotti(grafi, tempi, P, X, fase, lotto_di=lambda o, s, g: (o, g)):
    """i lotti in tempo, rifatti parola per parola senza le strutture di scambio.py (ISA-v4 §5.4 con le fasi): un lotto parte dopo il suo
    ultimo XSEND e deve essere arrivato, X cicli dopo l'effetto, prima del suo primo XRCV del periodo dopo. X: numero o funzione del lotto.
    Torna (errori, {lotto: (ultimo XSEND, primo XRCV, margine)})."""
    manda, err = {}, []
    for g, t in zip(grafi, tempi):
        for n, s in zip(g.xs.tolist(), g.casella.tolist()):
            manda[g.f.p, s] = int(t[n])
    ultimo, primo = {}, {}
    for g, t in zip(grafi, tempi):
        prese = {}
        for n in range(g.n):
            if g.tipo[n] == XRCV:
                y = int(g.val[n])
                prese[y] = min(prese.get(y, P), int(t[n]))
        for y in g.f.lettori:
            o, s = g.f.arrivi[y]
            i = lotto_di(o, s, g.f.p)
            if y not in prese:
                err.append(('parola letta senza XRCV', g.f.p, y))
                continue
            ultimo[i] = max(ultimo.get(i, -1), manda[o, s])
            primo[i] = min(primo.get(i, P - 1), prese[y])
        for y in set(g.f.arrivi) - set(g.f.lettori):            # parole che nessuno legge: basta che arrivino entro la fine del periodo dopo
            o, s = g.f.arrivi[y]
            i = lotto_di(o, s, g.f.p)
            ultimo[i] = max(ultimo.get(i, -1), manda[o, s])
            primo[i] = min(primo.get(i, P - 1), P - 1)
    fuori = {}
    for i in ultimo:
        o, g = i[0], i[1]
        margine = int(fase[g]) + P + primo[i] - int(fase[o]) - ultimo[i] - L - (X(i) if callable(X) else X)
        fuori[i] = (ultimo[i], primo[i], margine)
        if margine < 0:
            err.append(('lotto in ritardo', i, margine))
    return err, fuori


def troppo(conti):
    """quello che non sta nel core v4 (carica4.LIMITI, banco N4): registri, cassetta, programma."""
    tetto = dict(pipeline=1792, rete=256, cassetta=256, parole=4096)
    return {k: (conti[k], v) for k, v in tetto.items() if conti[k] > v}
