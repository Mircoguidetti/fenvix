"""C5a (COMPILATORE.md): alberi bilanciati di AND, OR, XOR sull'FNX-W, dopo la legalizzazione e prima della divisione.

Un albero è fatto di istruzioni con la stessa operazione (AND, OR o XOR, con a != b) in cui ogni nodo interno è usato
una volta sola, dal suo padre (non è un'uscita, un `next` di registro, né letto da altre istruzioni). Le foglie sono i
valori che entrano nell'albero da fuori. L'albero si rifà mettendo insieme per prime le due foglie che arrivano prima
(arrivo = profondità del valore: 0 per stato e ingressi, 1 + la più grande degli argomenti per un'istruzione): stesse
istruzioni (n - 1 per n foglie), cammino più corto. Esatto: AND, OR, XOR a 16 bit sono associative e commutative, e
le foglie restano le stesse, con le stesse ripetizioni.

bilancia(W) -> (W2, info): W2 è un FNX-W nuovo (W non cambia); la radice tiene il suo valore (`rd`), quindi chi la
legge non cambia; i nodi interni vecchi spariscono (origine None) e quelli nuovi hanno valori nuovi.
"""
import copy
import heapq
import itertools

from legalizza import CAMPI_REG, FnxW

ASSOCIATIVE = ('AND', 'OR', 'XOR')


def _usi(W):
    usi = [0] * len(W.origine)
    for d in W.istr:
        for c in CAMPI_REG:
            if c in d:
                usi[d[c]] += 1
    for _n, _w, xs in W.uscite:
        for x in xs:
            usi[x] += 1
    for s in W.stato.values():
        for x in s['next']:
            usi[x] += 1
    return usi


def bilancia(W):
    prod = {d['rd']: k for k, d in enumerate(W.istr) if d['rd'] is not None}
    usi = _usi(W)

    def associativa(d):
        return d['nome'] in ASSOCIATIVE and d['a'] != d['b'] and set(d) == {'nome', 'rd', 'a', 'b'}

    def interno(x, nome):          # x è un nodo interno di un albero di `nome`
        j = prod.get(x)
        return j is not None and W.istr[j]['nome'] == nome and associativa(W.istr[j]) and usi[x] == 1

    figlio_interno = set()         # istruzioni che stanno dentro un albero (non radici)
    for d in W.istr:
        if associativa(d):
            for c in ('a', 'b'):
                if interno(d[c], d['nome']):
                    figlio_interno.add(prod[d[c]])

    W2 = FnxW()
    W2.origine = list(W.origine)
    W2.stato = copy.deepcopy(W.stato)
    W2.ingressi = copy.deepcopy(W.ingressi)
    W2.memorie = copy.deepcopy(W.memorie)
    W2.uscite = copy.deepcopy(W.uscite)
    prof = {}                      # valore -> profondità (assente = 0: stato, ingressi)
    nuove = []
    alberi = 0

    def emetti(d):                 # `SET` non conta: il compilatore mette le costanti nei registri all'inizio (C2)
        if d['rd'] is not None:
            prof[d['rd']] = 0 if d['nome'] == 'SET' else 1 + max((prof.get(d[c], 0) for c in CAMPI_REG if c in d),
                                                                 default=0)
        nuove.append(d)

    for k, d in enumerate(W.istr):
        if k in figlio_interno:
            W2.origine[d['rd']] = None                     # rifatto dentro la sua radice
            continue
        if not associativa(d) or not any(interno(d[c], d['nome']) for c in ('a', 'b')):
            emetti(dict(d))
            continue
        foglie, pila = [], [d['b'], d['a']]
        while pila:
            x = pila.pop()
            if interno(x, d['nome']):
                pila += [W.istr[prod[x]]['b'], W.istr[prod[x]]['a']]
            else:
                foglie.append(x)
        alberi += 1
        ordine = itertools.count()                          # a parità di arrivo: prima le foglie, nell'ordine di prima
        coda = [(prof.get(x, 0), next(ordine), x) for x in foglie]
        heapq.heapify(coda)
        while len(coda) > 2:
            _pa, _ia, a = heapq.heappop(coda)
            _pb, _ib, b = heapq.heappop(coda)
            v = W2.valore(None)
            emetti({'nome': d['nome'], 'rd': v, 'a': min(a, b), 'b': max(a, b)})
            heapq.heappush(coda, (prof[v], next(ordine), v))
        (_pa, _ia, a), (_pb, _ib, b) = coda
        emetti({'nome': d['nome'], 'rd': d['rd'], 'a': min(a, b), 'b': max(a, b)})
    W2.istr = nuove
    for j, d in enumerate(nuove):
        if d['rd'] is not None:
            W2.origine[d['rd']] = ('istr', j)
    profondita = max((p for p in prof.values() if p is not None), default=0)
    return W2, {'alberi': alberi, 'istruzioni': len(nuove), 'cammino': profondita}
