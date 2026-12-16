"""C5 (COMPILATORE.md): coni di AND, OR, XOR con al più 4 foglie fusi in una sola istruzione `LUT rd, a, b, c, d, #f`.

Passo sull'FNX-W dopo la legalizzazione e il bilanciamento (C5a), prima della divisione: un cono diventa un vertice solo.
- Coni: dall'ultima istruzione in giù; una radice è un AND/OR/XOR non ancora preso, con a != b; un figlio entra se è
  un AND/OR/XOR con a != b, il suo valore è usato una volta sola (istruzioni, uscite, `next`), non è letto come riporto
  (`c` di ADDC/SUBB, `a` di GETC) e le foglie diverse restano al più 4. In un XOR la costante 0xFFFF (il NOT, che L13
  non piega) non è una foglia: dentro il cono vale "tutti i bit a 1". Un cono di una istruzione sola resta com'è.
- Tavola: foglie nell'ordine in cui il cono le incontra, in a, b, c, d (bit a + 2b + 4c + 8d); con meno di 4 foglie i
  posti vuoti ripetono la prima foglia e la tavola non dipende da loro. Classe = la tavola più piccola fra i 24 ordini
  delle foglie; si tengono le 32 classi che tolgono più istruzioni, una tabella sola per tutti i core (ISA §1); un cono
  di una classe tenuta mette le foglie nell'ordine che dà la voce della classe; gli altri restano come prima.

fondi(W) -> (W2, info): W2 è un FNX-W nuovo (W non cambia) con `W2.tabella` (32 voci, 0 quelle non usate); la radice
tiene il suo `rd` e il suo posto; le istruzioni prese dentro un cono e le costanti che non servono più si tolgono, e
`W2.origine` si rifà come in `legalizza.togli_inutili`.
"""
import collections
import copy
import itertools

from legalizza import CAMPI_REG, M16, FnxW

LOGICHE = {'AND': lambda a, b: a & b, 'OR': lambda a, b: a | b, 'XOR': lambda a, b: a ^ b}
VOCI = 32
ORDINI = list(itertools.permutations(range(4)))


def permuta(t, p):
    """tavola con la foglia del posto i spostata al posto p[i]."""
    u = 0
    for idx in range(16):
        if t >> idx & 1:
            u |= 1 << sum(((idx >> i) & 1) << p[i] for i in range(4))
    return u


def _usi(W):
    usi = collections.Counter()
    for d in W.istr:
        for c in CAMPI_REG:
            if c in d:
                usi[d[c]] += 1
    for _n, _w, xs in W.uscite:
        usi.update(xs)
    for s in W.stato.values():
        usi.update(s['next'])
    return usi


def _riporti(W):
    """valori letti come riporto: `c` di ADDC/SUBB, `a` di GETC (legami di L14)."""
    r = set()
    for d in W.istr:
        if d['nome'] in ('ADDC', 'SUBB'):
            r.add(d['c'])
        elif d['nome'] == 'GETC':
            r.add(d['a'])
    return r


def trova_coni(W):
    """{radice: (istruzioni dentro, foglie)} con la radice per prima in `dentro`."""
    I = W.istr
    prod = {d['rd']: k for k, d in enumerate(I) if d['rd'] is not None}
    usi, riporti = _usi(W), _riporti(W)

    def logica(k):
        d = I[k]
        return d['nome'] in LOGICHE and d['a'] != d['b'] and set(d) == {'nome', 'rd', 'a', 'b'} \
            and d['rd'] not in riporti

    def non_foglie(k):                           # argomenti dell'istruzione k che non sono foglie (il NOT)
        d = I[k]
        return [x for x in (d['a'], d['b'])
                if d['nome'] == 'XOR' and x in prod and I[prod[x]]['nome'] == 'SET' and I[prod[x]]['v'] == M16]

    def argomenti(k):
        nf = non_foglie(k)
        return [x for x in (I[k]['a'], I[k]['b']) if x not in nf]
    preso, coni = set(), {}
    for k in range(len(I) - 1, -1, -1):
        if k in preso or not logica(k):
            continue
        foglie, dentro, cambiato = list(dict.fromkeys(argomenti(k))), [k], True
        while cambiato:
            cambiato = False
            for x in list(foglie):
                j = prod.get(x)
                if j is not None and j not in preso and logica(j) and usi[x] == 1:
                    nuove = list(dict.fromkeys([y for y in foglie if y != x] + argomenti(j)))
                    if len(nuove) <= 4:
                        foglie, cambiato = nuove, True
                        dentro.append(j)
                        preso.add(j)
                        break
        if len(dentro) > 1 and foglie:           # senza foglie (solo costanti 0xFFFF) non è un cono: resta com'è
            coni[k] = (dentro, foglie)
    return coni


def tavola(W, prod, radice, foglie):
    """tavola di verità a 16 bit del cono: bit idx = valore con la foglia i al bit i di idx; i posti oltre le foglie
    non contano (la tavola si legge solo sui bit bassi)."""
    I = W.istr
    n = len(foglie)
    t = 0
    for idx in range(16):
        basso = idx % (1 << n)                   # i posti vuoti non contano: si legge solo sui bit delle foglie
        val0 = {x: (basso >> i) & 1 for i, x in enumerate(foglie)}
        memo = dict(val0)
        pila = [I[radice]['rd']]                 # a mano, senza ricorsione: un cono può essere una catena lunga
        while pila:                              # (molte istruzioni con le stesse 4 foglie)
            x = pila[-1]
            if x in memo:
                pila.pop()
                continue
            d = I[prod[x]]
            if d['nome'] == 'SET':               # solo 0xFFFF in un XOR arriva qui (non è una foglia)
                memo[x] = 1 if d['v'] == M16 else 0
                pila.pop()
                continue
            manca = [y for y in (d['a'], d['b']) if y not in memo]
            if manca:
                pila.extend(manca)
            else:
                memo[x] = LOGICHE[d['nome']](memo[d['a']], memo[d['b']])
                pila.pop()
        if memo[I[radice]['rd']]:
            t |= 1 << idx
    return t


def fondi(W, voci=VOCI):
    """voci: quante classi tenere (al più 32, la tabella resta sempre di 32 voci: le prove usano meno voci)."""
    if not 1 <= voci <= VOCI:
        raise ValueError(f'voci = {voci}: la tabella dei core ha {VOCI} voci (ISA §1)')
    I = W.istr
    if hasattr(W, 'tabella') or any(d['nome'] == 'LUT' for d in I):   # una seconda passata riscriverebbe la tabella
        raise ValueError('FNX-W già fuso in LUT: fondi si fa una volta sola')       # e le LUT vecchie cambierebbero
    prod = {d['rd']: k for k, d in enumerate(I) if d['rd'] is not None}
    coni = trova_coni(W)
    scelta = {}                                  # radice -> (classe, ordine delle foglie in a, b, c, d)
    guadagno = collections.Counter()
    for k, (dentro, foglie) in coni.items():
        t = tavola(W, prod, k, foglie)
        posti = foglie + [foglie[0]] * (4 - len(foglie))
        migliore = min((permuta(t, p), p) for p in ORDINI)
        c, p = migliore
        ordinate = [None] * 4
        for i in range(4):
            ordinate[p[i]] = posti[i]
        scelta[k] = (c, ordinate)
        guadagno[c] += len(dentro) - 1
    tenute = sorted(guadagno, key=lambda c: (-guadagno[c], c))[:voci]
    indice = {c: j for j, c in enumerate(tenute)}
    fusi = {k for k in coni if scelta[k][0] in indice}
    tolte = {j for k in fusi for j in coni[k][0][1:]}

    W2 = FnxW()
    W2.origine = list(W.origine)
    W2.stato = copy.deepcopy(W.stato)
    W2.ingressi = copy.deepcopy(W.ingressi)
    W2.memorie = copy.deepcopy(W.memorie)
    W2.uscite = copy.deepcopy(W.uscite)
    W2.tabella = tenute + [0] * (VOCI - len(tenute))
    nuove = []
    for k, d in enumerate(I):
        if k in tolte:
            continue
        if k in fusi:
            c, (a, b, c_, d_) = scelta[k]
            nuove.append({'nome': 'LUT', 'rd': d['rd'], 'a': a, 'b': b, 'c': c_, 'd': d_, 'f': indice[c]})
        else:
            nuove.append(dict(d))
    # le costanti (0xFFFF dei NOT) e le istruzioni rimaste senza lettori si tolgono, come in togli_inutili
    vivi = set()
    for _n, _w, xs in W2.uscite:
        vivi.update(xs)
    for s in W2.stato.values():
        vivi.update(s['next'])
    tieni = [False] * len(nuove)
    for j in range(len(nuove) - 1, -1, -1):
        d = nuove[j]
        if d['nome'] == 'LST' or d['rd'] in vivi:
            tieni[j] = True
            vivi.update(d[c] for c in CAMPI_REG if c in d)
    for j, d in enumerate(nuove):
        if not tieni[j] and d['rd'] is not None:
            W2.origine[d['rd']] = None
    for k in tolte:
        W2.origine[I[k]['rd']] = None
    W2.istr = [d for j, d in enumerate(nuove) if tieni[j]]
    for j, d in enumerate(W2.istr):
        if d['rd'] is not None:
            W2.origine[d['rd']] = ('istr', j)
    info = {'coni': len(coni), 'coni_fusi': len(fusi), 'classi': len(guadagno), 'classi_usate': len(tenute),
            'istruzioni_tolte': len(I) - len(W2.istr)}
    return W2, info
