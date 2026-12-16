"""Prove del compilatore dentro una FPGA (COMPILATORE.md §3): FNX-IR legalizzato, compilato in k core, eseguito nel
modello di riferimento (che si ferma a ogni regola dell'ISA violata: letture in volo, due effetti in volo, collisioni
sulla rete, porta di arrivo, VCPL, copie diverse dal padrone) e confrontato a ogni ciclo con l'interprete.

Uso (KaHyPar è nel venv della fase 1): /home/claude/strumenti/venv/bin/python test/test_compila.py   (da compilatore/).
"""
import collections
import os
import random
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import test_legalizza as T  # noqa: E402  (mette compilatore/, motore/ e fase1/fnxir nel percorso)
import bilancia  # noqa: E402
import compila  # noqa: E402
import mgen  # noqa: E402
import interprete  # noqa: E402
import modello_rif  # noqa: E402

COMP = compila             # test_guasti_compila.py lo sostituisce con un compilatore guasto
BIL = bilancia             # e anche il bilanciamento (C5a)
MG = mgen                  # e mgen
COMBINAZIONI = [(k, L) for k in (1, 2, 4, 8) for L in (1, 14)]


def confronta(f, k, L, cicli=6, ingressi=None, disposizione='migliore', bil=False):
    """compila f in k core (con bil: dopo il bilanciamento C5a), lo esegue nel modello e nell'interprete; si ferma
    alla prima differenza."""
    W = T.LEG.legalizza(f)
    if bil:
        W, _info = BIL.bilancia(W)
    doc, prog, info = COMP.compila(W, k=k, L=L, tab=T.TAB, disposizione=disposizione)
    m = modello_rif.Macchina(modello_rif.Programma(doc, prog, T.TAB))
    rif = interprete.Interprete(f)
    for c in range(cicli):
        val = ingressi(c) if ingressi else {n: T.valore(w) for _i, n, w in f.ingressi}
        rif.imposta(val)
        atteso = rif.valuta()
        rif.fronte()
        if val:
            m.scrivi_ingressi(val)
        s = m.vcycle()
        assert s['uscite'] == atteso, f'k={k} L={L} ciclo {c}: uscite {s["uscite"]} invece di {atteso}'
        for n, v in rif.stato().items():
            got = s['registri'].get(n, s['memorie'].get(n))
            assert got == v, f'k={k} L={L} ciclo {c}: {n} = {got} invece di {v}'
    return W, doc, info


def prova_circuiti_a_caso():
    # i 1.500 circuiti di test_legalizza.py, ognuno con una delle 8 combinazioni (k, L) a turno, e il bilanciamento
    # (C5a) a giri alterni di 8: ogni combinazione con e senza
    r = random.Random(11)
    alberi = 0
    for i in range(1500):
        k, L = COMBINAZIONI[i % 8]
        f = T.circuito_a_caso(r)
        bil = (i // 8) % 2 == 1
        if bil:
            W0 = T.LEG.legalizza(f)
            W, info = BIL.bilancia(W0)
            alberi += info['alberi']
            assert _cammino(W) == _cammino_ottimo(W0), (i, _cammino(W), _cammino_ottimo(W0))   # alberi più corti
            ottimo_per_valore(W0, W)
        confronta(f, k, L, bil=bil)
    print(f'circuiti a caso: {alberi} alberi bilanciati (C5a) nei 748 con il bilanciamento')
    assert alberi >= 50, f'solo {alberi} alberi nei circuiti a caso: la prova non prova il bilanciamento'


def _cammino(W):
    import mgen
    return mgen.cammino(W)


def _cammino_ottimo(W):
    return max(_profondita_ottime(W).values(), default=0) or 1     # come `mgen.cammino` senza istruzioni


def _profondita_ottime(W):
    """cammino critico atteso dopo C5a, calcolato senza `bilancia.py`: ogni albero (stessa regola: AND, OR, XOR con
    a != b e solo a, b; figlio interno usato una volta) arriva a ⌈log2 Σ 2^arrivo delle foglie⌉, il minimo per un
    albero binario; SET a 0, come in `mgen.cammino`. Dà {indice dell'istruzione in W: profondità} per le istruzioni
    che restano dopo C5a (radici e istruzioni fuori dagli alberi), con le foglie che arrivano già al loro minimo."""
    prod = {d['rd']: k for k, d in enumerate(W.istr) if d['rd'] is not None}
    usi = collections.Counter(d[c] for d in W.istr for c in ('a', 'b', 'c', 'd') if c in d)
    usi.update(x for _n, _w, xs in W.uscite for x in xs)
    usi.update(x for s in W.stato.values() for x in s['next'])
    ass = lambda d: d['nome'] in ('AND', 'OR', 'XOR') and d['a'] != d['b'] and set(d) == {'nome', 'rd', 'a', 'b'}
    dentro = lambda x, n: x in prod and W.istr[prod[x]]['nome'] == n and ass(W.istr[prod[x]]) and usi[x] == 1
    figli = {prod[d[c]] for d in W.istr if ass(d) for c in 'ab' if dentro(d[c], d['nome'])}
    prof, per_istr = {}, {}
    for k, d in enumerate(W.istr):
        if d['nome'] == 'SET' or k in figli:
            continue
        if ass(d):
            foglie, pila = [], [d['a'], d['b']]
            while pila:
                x = pila.pop()
                pila += [W.istr[prod[x]]['a'], W.istr[prod[x]]['b']] if dentro(x, d['nome']) else []
                foglie += [] if dentro(x, d['nome']) else [x]
            t = (sum(2 ** prof.get(x, 0) for x in foglie) - 1).bit_length()
        else:
            t = 1 + max((prof.get(d[c], 0) for c in ('a', 'b', 'c', 'd') if c in d), default=0)
        if d['rd'] is not None:
            prof[d['rd']] = t
        per_istr[k] = t
    return per_istr


def _profondita_per_valore(W):
    """profondità di ogni valore prodotto in W (SET a 0), come la conta `mgen.cammino`."""
    prof = {}
    for d in W.istr:
        if d['rd'] is not None:
            prof[d['rd']] = 0 if d['nome'] == 'SET' else \
                1 + max((prof.get(d[c], 0) for c in ('a', 'b', 'c', 'd') if c in d), default=0)
    return prof


def ottimo_per_valore(W0, W):
    """ogni valore che resta dopo C5a arriva al suo minimo (non solo il cammino più lungo del circuito)."""
    att = {W0.istr[k]['rd']: t for k, t in _profondita_ottime(W0).items() if W0.istr[k]['rd'] is not None}
    got = _profondita_per_valore(W)
    diversi = {x: (got.get(x), t) for x, t in att.items() if got.get(x) != t}
    assert not diversi, f'valori non al minimo (avuto, minimo): {dict(list(diversi.items())[:5])}'


def prova_bilancia_diretta():
    # C5a: casi scelti, con la profondità attesa e l'esecuzione nel modello
    f = T.nuovo()                                   # catena di 64 OR: profondità 63 -> 6
    xs = [f.ingresso(f'x{i}', 16) for i in range(64)]
    c = xs[0]
    for x in xs[1:]:
        c = f.op('or', 16, [c, x])
    f.uscita('o', c)
    W0 = T.LEG.legalizza(f)
    W, info = BIL.bilancia(W0)
    assert (_cammino(W0), _cammino(W), info['alberi'], len(W.istr)) == (63, 6, 1, len(W0.istr)), \
        (_cammino(W0), _cammino(W), info)
    for k, L in ((1, 3), (4, 14)):
        confronta(f, k, L, bil=True)
    f = T.nuovo()                                   # foglie che arrivano in tempi diversi: la lenta va in cima
    lenta = f.ingresso('a', 16)
    for i in range(10):
        lenta = f.op('add', 16, [lenta, f.ingresso(f'b{i}', 16)])
    c = lenta
    for i in range(7):
        c = f.op('xor', 16, [c, f.ingresso(f'y{i}', 16)])
    f.uscita('o', c)
    W, info = BIL.bilancia(T.LEG.legalizza(f))
    assert _cammino(W) == 11, _cammino(W)           # 10 ADD + 1 XOR: le 7 foglie veloci fatte prima
    confronta(f, 2, 14, bil=True)
    f = T.nuovo()                                   # figlio usato due volte, figlio che è un'uscita o un next: non
    a, b, c_, d = (f.ingresso(n, 16) for n in 'abcd')   # entrano nell'albero (restano foglie); operazioni diverse
    #                                                   non mescolate; l'unico albero è l'OR finale con o2 e o3 dentro
    t = f.op('and', 16, [a, b])
    u = f.op('and', 16, [t, c_])                    # t usato da u e da v
    v = f.op('and', 16, [t, d])
    f.uscita('u', u)
    f.uscita('v', v)
    o1 = f.op('or', 16, [a, b])
    f.uscita('o1', o1)                              # o1 è un'uscita e figlio di o2
    o2 = f.op('or', 16, [o1, c_])
    r = f.registro('r', 16, 0)
    n1 = f.op('or', 16, [c_, d])
    f.prossimo(r, n1)                               # n1 è un next e figlio di o3
    o3 = f.op('or', 16, [n1, o2])
    x1 = f.op('xor', 16, [a, b])
    x2 = f.op('and', 16, [x1, c_])                  # AND sopra XOR sopra AND: tre alberi diversi
    x3 = f.op('xor', 16, [x2, d])
    f.uscita('o3', f.op('or', 16, [o3, x3]))
    W0 = T.LEG.legalizza(f)
    W, info = BIL.bilancia(W0)
    altre = lambda W: [d for d in W.istr if d['nome'] != 'OR']
    assert info['alberi'] == 1 and altre(W) == altre(W0), (info, W.testo())   # AND e XOR come prima
    vi = {n: x for x, o in enumerate(W0.origine) if o and o[0] == 'ingresso' for n in [W0.ingressi[o[1]]['nome']]}
    rd = {(d['nome'], d['a'], d['b']): d['rd'] for d in W0.istr}
    o1_, n1_ = rd[('OR', vi['a'], vi['b'])], rd[('OR', vi['c'], vi['d'])]
    x3_ = [d['rd'] for d in W0.istr if d['nome'] == 'XOR'][-1]
    ors = [d for d in W.istr if d['nome'] == 'OR' and d['rd'] not in (o1_, n1_)]
    foglie = sorted(x for d in ors for x in (d['a'], d['b']) if x not in {e['rd'] for e in ors})
    assert foglie == sorted([o1_, vi['c'], n1_, x3_]), (foglie, W.testo())   # o1 e n1 restano foglie
    confronta(f, 2, 3, bil=True)
    f = T.nuovo()                                   # figlio letto anche come selettore di un MUX (campo c, non a o b)
    a, b, c_, p, q = (f.ingresso(n, 1) for n in 'abcpq')
    x = f.op('and', 1, [a, b])
    f.uscita('y', f.op('and', 1, [x, c_]))
    f.uscita('z', f.op('mux', 1, [x, p, q]))
    W, info = BIL.bilancia(T.LEG.legalizza(f))
    assert info['alberi'] == 0, info
    confronta(f, 2, 3, bil=True)
    f = T.nuovo()                                   # due foglie lente e 8 veloci: i nodi nuovi rientrano nella coda
    c = f.ingresso('x0', 16)                        # con il loro arrivo vero: cammino 4 (MISURATO dal revisore: 5 se
    for i in range(1, 8):                           # rientrano a 0)
        c = f.op('or', 16, [c, f.ingresso(f'x{i}', 16)])
    for j in range(2):
        c = f.op('or', 16, [c, f.op('add', 16, [f.ingresso(f'p{j}', 16), f.ingresso(f'q{j}', 16)])])
    f.uscita('o', c)
    W0 = T.LEG.legalizza(f)
    W, info = BIL.bilancia(W0)
    assert (_cammino(W), _cammino_ottimo(W0)) == (4, 4), (_cammino(W), _cammino_ottimo(W0), W.testo())
    confronta(f, 2, 3, bil=True)
    f = T.nuovo()                                   # 3 foglie veloci e una che arriva a 2: cammino 3 (con i nodi nuovi
    xs = [f.ingresso(f'x{i}', 16) for i in range(3)]   # rimessi in coda un passo dopo: 4, MISURATO dal revisore)
    lenta = f.op('add', 16, [f.op('add', 16, [f.ingresso('p', 16), f.ingresso('q', 16)]), f.ingresso('r', 16)])
    c = f.op('or', 16, [f.op('or', 16, [f.op('or', 16, xs[:2]), xs[2]]), lenta])
    f.uscita('o', c)
    W0 = T.LEG.legalizza(f)
    W, info = BIL.bilancia(W0)
    assert (_cammino(W), _cammino_ottimo(W0)) == (3, 3), (_cammino(W), W.testo())
    ottimo_per_valore(W0, W)
    confronta(f, 2, 3, bil=True)
    f = T.nuovo()                                   # alberi annidati: la radice di 8 OR (7 -> 3) entra in un albero
    c = f.ingresso('y0', 16)                        # di XOR con una catena di 5 ADD e un ingresso: cammino 6, perché
    for i in range(1, 8):                           # l'arrivo della radice va preso dal grafo nuovo (7 dal vecchio,
        c = f.op('or', 16, [c, f.ingresso(f'y{i}', 16)])   # MISURATO dal revisore)
    lenta = f.ingresso('a0', 16)
    for i in range(5):
        lenta = f.op('add', 16, [lenta, f.ingresso(f'a{i + 1}', 16)])
    f.uscita('o', f.op('xor', 16, [f.op('xor', 16, [c, lenta]), f.ingresso('z', 16)]))
    W0 = T.LEG.legalizza(f)
    W, info = BIL.bilancia(W0)
    assert (_cammino(W), _cammino_ottimo(W0), info['alberi']) == (6, 6, 2), (_cammino(W), info, W.testo())
    ottimo_per_valore(W0, W)
    confronta(f, 2, 3, bil=True)
    for prima in (True, False):                     # costante come foglia: arriva a 0 come gli ingressi (C2), quindi
        f = T.nuovo()                               # va con x0 e l'ADD resta in cima: cammino 2 (con la costante a 1
        x0 = f.ingresso('x0', 16)                   # si mette l'ADD con x0 e il cammino è 3, MISURATO); le due
        if prima:                                   # numerazioni cambiano l'ordine delle foglie a pari arrivo
            c = f.op('const', 16, [], [0x1234])
        lenta = f.op('add', 16, [f.ingresso('y', 16), f.ingresso('z', 16)])
        if not prima:
            c = f.op('const', 16, [], [0x1234])
        f.uscita('o', f.op('or', 16, [f.op('or', 16, [lenta, c]), x0]))
        W, info = BIL.bilancia(T.LEG.legalizza(f))
        assert (_cammino(W), info['alberi']) == (2, 1), (prima, _cammino(W), info, W.testo())
        confronta(f, 1, 3, bil=True)


def prova_bordi():
    for k, L in COMBINAZIONI:
        f = T.nuovo()
        a = f.ingresso('a', 20)
        f.ingresso('muto', 5)                                       # ingresso che nessuno legge
        r1 = f.registro('r1', 20, 0x12345)
        f.prossimo(r1, f.op('const', 20, [], [0xABCDE]))            # next costante
        r2 = f.registro('r2', 20, 7)
        f.prossimo(r2, a)                                           # next = ingresso
        m = f.memoria('m', 16, 4, 'm')                              # memoria mai usata
        assert m is not None
        f.uscita('k', f.op('const', 20, [], [0x54321]))             # uscita costante
        f.uscita('a', a)                                            # uscita = ingresso
        f.uscita('s', f.op('add', 20, [r1, r2]))
        confronta(f, k, L, cicli=5)


def prova_registro_largo_letto_a_meta():
    # un registro da 64 bit di cui altri core leggono solo una parola: la copia si completa con il padrone (C2)
    copie = 0
    for k, L in COMBINAZIONI:
        f = T.nuovo()
        r = f.registro('r', 64, 0x0123456789ABCDEF)
        f.prossimo(r, f.op('add', 64, [r, f.op('const', 64, [], [0x10001])]))
        b = f.ingresso('b', 16)
        for j in range(4):
            f.uscita(f'o{j}', f.op('xor', 16, [f.op('extract', 16, [r], [16 * j]), b]))
        _W, doc, _i = confronta(f, k, L, cicli=6)
        copie += sum(len(v['copie']) for v in doc['registri'].values())
    assert copie > 0, 'nessuna copia: la prova non prova le copie per nome intero'


def prova_legami():
    # catene di riporto e memorie mai divise, una sola scrittura del padrone per parola di stato, registri ≤ 2.048
    r = random.Random(5)
    for i in range(300):
        f = T.circuito_a_caso(r)
        W = T.LEG.legalizza(f)
        k = (2, 4, 8)[i % 3]
        div = COMP.dividi(W, k)
        prod = {d['rd']: j for j, d in enumerate(W.istr) if d['rd'] is not None}
        mem = {}
        for j, d in enumerate(W.istr):
            if d['nome'] in ('ADDC', 'SUBB'):
                assert div.core[j] == div.core[prod[d['c']]], 'catena di riporto divisa'
            if d['nome'] == 'GETC':
                assert div.core[j] == div.core[prod[d['a']]], 'GETC lontano dal suo riporto'
            if 'mem' in d:
                assert mem.setdefault(d['mem'], div.core[j]) == div.core[j], 'memoria divisa'
                assert div.mem_core[d['mem']] == div.core[j], 'memoria lontana dalle sue LLD/LST'
        _doc, _prog, info = COMP.compila(W, k=k, L=3, tab=T.TAB)
        assert info['scritture_padrone'] == sum(len(s['parole']) for s in W.stato.values())
        assert max(info['registri'].values(), default=0) <= 2048
        Pn = COMP.pianifica(W, div, 3)                      # C3: padrone e copie dopo le letture, controllati qui
        letture = collections.defaultdict(list)             # (core, parola di stato) -> tempi delle letture
        for z in Pn.nodi:
            if z.tipo == 'op':
                for x in z.legge:
                    letture[(z.core, x)].append(z.t)
        for z in Pn.nodi:
            if z.tipo == 'scrivi':
                assert all(t < z.t for t in letture[(z.core, z.x)]), 'padrone scritto prima di una lettura'
            elif z.tipo == 'copia':
                assert all(t <= z.t for t in letture[(z.dest, z.x)]), 'copia mandata prima di una lettura'


def prova_disposizioni():
    # il risultato non dipende da dove stanno i pezzi sul toro (C1-bis è qualità, non correttezza)
    r = random.Random(23)
    for i in range(60):
        f = T.circuito_a_caso(r)
        for disp in ('in fila', 'a caso', 'migliore'):
            confronta(f, 8, 3, disposizione=disp)


def prova_memoria_troppo_grande():
    f = T.nuovo()
    for j in range(3):
        m = f.memoria(f'm{j}', 16, 10000, f'm{j}')
        f.uscita(f'q{j}', f.op('memr', 16, [m, f.ingresso(f'a{j}', 16)]))
    W = T.LEG.legalizza(f)
    for passo in (lambda: COMP.dividi(W, 1, 16384), lambda: COMP.compila(W, k=1, L=3, tab=T.TAB)):
        try:                                                        # la divisione rifiuta da sola, e anche compila
            passo()
        except (COMP.ErroreCompila, COMP.ErroreDividi):
            pass
        else:
            raise AssertionError('30.000 parole di memoria accettate in un core da 16.384')
    confronta(f, 4, 3, cicli=3)                                    # con 4 core stanno: le memorie si spostano


def prova_due_memorie_in_un_core():
    # due memorie nello stesso core: basi diverse, nessuna sovrapposizione (il modello la controlla)
    for k, L in COMBINAZIONI:
        f = T.nuovo()
        for j, (w, P) in enumerate(((16, 5), (33, 3))):
            m = f.memoria(f'm{j}', w, P, f'm{j}')
            f.scrivi(m, f.ingresso(f'e{j}', 1), f.ingresso(f'i{j}', 3), f.ingresso(f'd{j}', w))
            f.uscita(f'q{j}', f.op('memr', w, [m, f.ingresso(f'a{j}', 3)]))
        confronta(f, k, L, cicli=12)


def prova_memorie_spostate():
    # C1: se KaHyPar mette troppe memorie in un pezzo, le più piccole vanno nei pezzi con meno memoria
    f = T.nuovo()
    for j in range(3):
        m = f.memoria(f'm{j}', 16, 10000, f'm{j}')
        f.uscita(f'q{j}', f.op('memr', 16, [m, f.ingresso(f'a{j}', 16)]))
    W = T.LEG.legalizza(f)
    D = COMP.dividi.__globals__
    g = D['Grafo'](W)
    pezzo = [0] * len(g.pesi)                                       # tutto nel pezzo 0, come una divisione cattiva
    dove = D['_memorie'](W, g, pezzo, 4, 16384)
    uso = {}
    for m, p in dove.items():
        uso[p] = uso.get(p, 0) + W.memorie[m]['P'] * W.memorie[m]['n']
        assert pezzo[g.memoria_di[m]] == p, 'memoria spostata senza le sue LLD/LST'
    assert max(uso.values()) <= 16384, f'memorie non spostate: {uso}'


def prova_attesa_lunga():
    # una catena di 7.000 XOR in 4 core con L = 14: l'ultimo core aspetta più di 65.535 cicli, che non stanno in un
    # solo `NOP #n` (n da 16 bit): il buco si spezza in più NOP
    f = T.nuovo()
    c, b = f.ingresso('a', 16), f.ingresso('b', 16)
    for i in range(7000):
        c = f.op('xor', 16, [c, b if i % 2 else f.ingresso(f'x{i}', 16) if i < 7 else b])
    f.uscita('o', c)
    _W, _doc, info = confronta(f, 4, 14, cicli=2)
    assert info['vcpl'] > 65535, info['vcpl']


def prova_memoria_da_due_uram():
    # T1: una memoria da 32.768 parole (2 URAM, come quella più grande di Rocket grande) si compila in un core
    for k in (1, 2):
        f = T.nuovo()
        m = f.memoria('m', 16, 32768, 'm')
        f.scrivi(m, f.ingresso('e', 1), f.ingresso('i', 15), f.ingresso('d', 16))
        f.uscita('q', f.op('memr', 16, [m, f.ingresso('a', 15)]))
        _W, doc, _i = confronta(f, k, 3, cicli=20, ingressi=lambda c: {'e': 1, 'i': (c * 4099) % 32768, 'd': c,
                                                                        'a': (c * 4099 - 4099) % 32768})
        assert doc['W'] == 32768, doc['W']


def esegui(W, doc, prog, cicli=3):
    m = modello_rif.Macchina(modello_rif.Programma(doc, prog, T.TAB))
    for _c in range(cicli):
        m.scrivi_ingressi({d['nome']: 1 for d in W.ingressi.values()})
        m.vcycle()


def prova_scegli_k():
    # C5a: il bordo della tolleranza (uguale a 1,05 volte il migliore: preso), il più piccolo vicino, un k solo
    assert COMP.scegli_k({1: 105, 2: 100, 4: 100}) == 1
    assert COMP.scegli_k({1: 106, 2: 103, 4: 100}) == 2
    assert COMP.scegli_k({8: 7}) == 8
    assert COMP.scegli_k({1: 110, 2: 104, 4: 100, 8: 120}) == 2      # il migliore non è all'ultimo k
    assert (COMP.K_MAX, COMP.TOLLERANZA) == (256, 1.05)               # i valori scritti in COMPILATORE.md (C5a)


def prova_regola_di_k():
    # C5a: con k = None si tiene il k più piccolo con VCPL al più 1,05 volte il migliore fra quelli provati
    f = T.nuovo()                                   # 16 catene indipendenti di 40 ADD: più core, VCPL più corto
    for j in range(16):
        c = f.ingresso(f'a{j}', 16)
        for i in range(40):
            c = f.op('add', 16, [c, f.ingresso(f'b{j}_{i}', 16) if i < 2 else c])
        f.uscita(f'o{j}', c)
    W = T.LEG.legalizza(f)
    doc, prog, info = COMP.compila(W, L=3, tab=T.TAB, k_max=32)
    assert doc['L'] == 3 and info['vcpl'] == COMP.compila(W, k=info['k'], L=3, tab=T.TAB)[2]['vcpl'], \
        (doc['L'], info['vcpl'])                    # la ricerca di k compila con la L data
    pr = info['provati']
    assert sorted(pr) == [1, 2, 4, 8, 16, 32], pr
    migliore = min(pr.values())
    assert pr[info['k']] <= 1.05 * migliore, pr
    assert all(pr[k] > 1.05 * migliore for k in pr if k < info['k']), (info['k'], pr)
    assert info['k'] > 1 and pr[1] > 1.05 * migliore, pr
    confronta(f, info['k'], 3, cicli=2)


def prova_mgen():
    # mgen.py (C5a): di base bilancia e prova k fino a compila.K_MAX; --senza-bilancia lo toglie
    import contextlib
    import io
    import tempfile
    assert (MG.argomenti(['x']).k_max, MG.argomenti(['x']).senza_bilancia) == (COMP.K_MAX, False)
    f = T.nuovo()
    c = f.ingresso('x0', 16)
    for i in range(1, 6):
        c = f.op('or', 16, [c, f.ingresso(f'x{i}', 16)])
    f.uscita('o', c)
    with tempfile.TemporaryDirectory() as d:
        nome = os.path.join(d, 'c.fnx')
        open(nome, 'w').write(f.testo())
        for extra, alberi in (([], '1'), (['--senza-bilancia'], 'no')):
            out = io.StringIO()
            with contextlib.redirect_stdout(out):
                MG.main([nome, '--cicli', '3', '--L', '3', '--k-max', '4'] + extra)
            testo = out.getvalue()
            assert f'alberi bilanciati (C5a): {alberi}' in testo and 'VCPL dei k provati {1:' in testo, testo


def prova_scelta_di_k():
    # compila(k=None): un k che non sta per le parole di programma o per i registri fa provare il k dopo (C1)
    f = T.nuovo()                                   # 4.000 XOR in catena con L = 14: 4.000 istruzioni e circa
    c, b = f.ingresso('a', 16), f.ingresso('b', 16)  # 4.000 NOP in un core solo, più di 4.096 parole
    for i in range(4000):
        c = f.op('xor', 16, [c, b if i % 2 else f.ingresso(f'x{i}', 16) if i < 7 else b])
    f.uscita('o', c)
    W = T.LEG.legalizza(f)
    doc, prog, info = COMP.compila(W, L=14, tab=T.TAB, k_max=16)
    assert info['k'] > 1 and 'parole' in info['scartati'][0][1], info['scartati']
    assert max(len(p) for p in prog.values()) <= 4096
    confronta(f, info['k'], 14, cicli=2)
    f = T.nuovo()                                   # 2.200 parole di stato lette tutte: più di 2.048 registri
    r = f.registro('r', 16 * 2200, 1)
    f.prossimo(r, f.op('xor', 16 * 2200, [r, f.ingresso('a', 16 * 2200)]))
    f.uscita('o', f.op('extract', 16, [r], [0]))
    W = T.LEG.legalizza(f)
    doc, prog, info = COMP.compila(W, L=3, tab=T.TAB, k_max=16)
    assert any('registri' in m for _k, m in info['scartati']), info['scartati']
    assert max(info['registri'].values()) <= 2048
    esegui(W, doc, prog)


if __name__ == '__main__':
    n = 0
    for nome, fn in list(globals().items()):
        if nome.startswith('prova_'):
            fn()
            n += 1
    print(f'test_compila: {n} prove passate')
