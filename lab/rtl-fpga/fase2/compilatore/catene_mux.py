"""T6 passo 1 (CATENE-MUX.md): catene di priorità di `mux` riscritte come albero bilanciato, sul FNX-IR.

Catena: m_1 = mux(c_1, d_1, m_2), m_2 = mux(c_2, d_2, m_3), ..., m_n = mux(c_n, d_n, r), dove ogni m_i interno
(i >= 2) ha una sola lettura in tutto il FNX-IR (argomenti dei nodi contati per argomento, `next` dei registri,
scritture delle memorie, uscite), è il terzo argomento del mux sopra e ha la sua stessa larghezza.
Semantica (contratto FNX-IR, `mux` = a[1] if a[0] else a[2]): il primo c_i vero sceglie d_i; nessuno vero: r.
Albero: foglia i = (q_i = c_i, v_i = d_i); unione di A (prima) e B (dopo): q = or(q_A, q_B), v = mux(q_A, v_A, v_B);
radice: mux(q, v, r). Profondità ceil(log2 n) + 1 invece di n; in più n − 1 `or` da 1 bit.

catene_mux(f, n_min=N_MIN) -> (g, info). Senza catene da almeno n_min restituisce f stesso (S5). Deterministica:
stesso f, stesso testo di g. info = {'catene': quante trasformate, 'mux': mux in quelle catene, 'piu_lunga': n}.
"""
import collections
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, '..', '..', 'fase1', 'fnxir'))
import fnx  # noqa: E402

N_MIN = 8          # deciso da Claude, da rivedere: sotto 8 legalizzazione e C5a bastano; si misura


def letture(f):
    """id -> quante volte è letto (per argomento), compresi next, scritture e uscite."""
    usi = collections.Counter()
    for _op, _w, args, _i in f.nodi.values():
        for a in args:
            usi[a] += 1
    for d in f.regs.values():
        if d['next'] is not None:
            usi[d['next']] += 1
    for d in f.mems.values():
        for en, ind, dato in d['scritture']:
            usi[en] += 1
            usi[ind] += 1
            usi[dato] += 1
    for _n, x in f.uscite:
        usi[x] += 1
    return usi


def trova(f, n_min=N_MIN):
    """{testa: [m_1, ..., m_n]} per le catene con n >= n_min, in ordine di testa."""
    usi = letture(f)
    sotto = {}                                   # mux -> il mux interno nel suo terzo argomento
    interni = set()
    for i, (op, w, args, _x) in f.nodi.items():
        if op != 'mux':
            continue
        a = args[2]
        if a in f.nodi and f.nodi[a][0] == 'mux' and f.nodi[a][1] == w and usi[a] == 1:
            sotto[i] = a
            interni.add(a)
    catene = {}
    for i, (op, _w, _a, _x) in f.nodi.items():
        if op != 'mux' or i in interni:
            continue
        cat = [i]
        while cat[-1] in sotto:
            cat.append(sotto[cat[-1]])
        if len(cat) >= n_min:
            catene[i] = cat
    return catene


def _albero(g, foglie):
    """(q, v) del segmento di foglie [(c, d), ...], diviso a metà."""
    if len(foglie) == 1:
        return foglie[0]
    m = len(foglie) // 2
    qa, va = _albero(g, foglie[:m])
    qb, vb = _albero(g, foglie[m:])
    return g.op('or', 1, [qa, qb]), g.op('mux', g.larghezze[va], [qa, va, vb])


def catene_mux(f, n_min=N_MIN):
    catene = trova(f, n_min)
    info = {'catene': len(catene), 'mux': sum(len(c) for c in catene.values()),
            'piu_lunga': max((len(c) for c in catene.values()), default=0)}
    if not catene:
        return f, info
    salta = {x for c in catene.values() for x in c[1:]}
    g = fnx.Fnx()
    g.nome, g.clock = f.nome, f.clock
    mp = {}
    for i, n, w in f.ingressi:
        mp[i] = g.ingresso(n, w)
    for i, d in f.regs.items():
        mp[i] = g.registro(d['nome'], d['larghezza'], d['init'], d['interno'])
    for i, d in f.mems.items():
        mp[i] = g.memoria(d['nome'], d['larghezza'], d['profondita'], d['vnome'])
    for i, (op, w, args, interi) in f.nodi.items():
        if i in salta:
            continue
        if i in catene:                          # tutti i c_i, d_i e r vengono prima della testa (ordine topologico)
            cat = catene[i]
            foglie = [(mp[f.nodi[m][2][0]], mp[f.nodi[m][2][1]]) for m in cat]
            r = mp[f.nodi[cat[-1]][2][2]]
            q, v = _albero(g, foglie)
            mp[i] = g.op('mux', w, [q, v, r])
        else:
            mp[i] = g.op(op, w, [mp[a] for a in args], interi)
    for i, d in f.regs.items():
        g.prossimo(mp[i], mp[d['next']])
    for i, d in f.mems.items():
        for en, ind, dt in d['scritture']:
            g.scrivi(mp[i], mp[en], mp[ind], mp[dt])
    for n, v in f.uscite:
        g.uscita(n, mp[v])
    return fnx.leggi_testo(g.testo()), info
