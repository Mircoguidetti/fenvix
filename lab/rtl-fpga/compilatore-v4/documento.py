"""Dal calendario al programma ISA v2 (PIANO §3.9): una parte per FPGA, poi l'unione con la tabella degli scambi.

`parte` scrive tutto quello che dipende da una FPGA sola. `unisci` mette insieme le parti: chi riceve ogni casella, il valore iniziale delle
parole che arrivano (quello della parola giusta del registro), le copie nelle altre FPGA. Nelle copie, le parole che una FPGA non riceve
portano il posto del padrone. `da_sola` fa di una parte un programma con F = 1, per eseguire una FPGA alla volta.
"""
import collections

import percorsi  # noqa: F401
import calendario as CAL
import compila as COMPILA
import compila_fpga as CF

P_MAX = COMPILA.P_MAX
TOO_LONG = 'programmi oltre'


def parte(q, div, Pn, tab, W_core, R, Rn, L):
    """q: fronte.Fpga. Solleva ErroreCompila se il core non basta (programma, memoria)."""
    W, p = q.W, q.p
    membase, uso, memorie = {}, collections.Counter(), {}
    for m, d in W.memorie.items():
        c = div.mem_core[m]
        membase[m] = uso[c]
        uso[c] += d['P'] * d['n']
        memorie[d['nome']] = {'fpga': p, 'core': c, 'base': membase[m], 'parole_per_voce': d['n'], 'profondita': d['P'], 'w': d['w']}
    if max(uso.values(), default=0) > W_core:
        raise COMPILA.ErroreCompila(f'memoria locale oltre {W_core} parole')
    prog = {c: parole for (_f, c), parole in COMPILA._programma(Pn, W, membase, tab).items()}
    lunghe = {c: len(x) for c, x in prog.items() if len(x) > P_MAX}
    if lunghe:
        raise COMPILA.ErroreCompila(f'{TOO_LONG} {P_MAX} parole: {lunghe}')

    def posto(c, x):
        return [p, c, Pn.reg[(c, x)]]
    init = collections.defaultdict(dict)
    registri = {}
    for s in W.stato.values():
        for j, x in enumerate(s['parole']):
            v = (s['init'] >> (16 * j)) & 0xFFFF
            for c in [Pn.padrone[x]] + Pn.copie[x]:
                if v:
                    init[c][Pn.reg[(c, x)]] = v
        padrone = [posto(Pn.padrone[x], x) for x in s['parole']]
        copie = [[posto(c, x) if c in Pn.copie[x] else y for x, y in zip(s['parole'], padrone)]
                 for c in sorted({c for x in s['parole'] for c in Pn.copie[x]})]
        registri[s['nome']] = {'w': s['w'], 'padrone': padrone, 'copie': copie}
    for c, cs in Pn.cost.items():
        for x, v in cs.items():
            if v:
                init[c][Pn.reg[(c, x)]] = v
    dove = collections.defaultdict(list)                                  # valore dell'host -> posti
    for c in sorted(Pn.ingr):
        for x in Pn.ingr[c]:
            dove[x].append(posto(c, x))
    ingressi = {d['nome']: {'w': d['w'], 'parole': [dove[x] for x in d['parole']]}
                for d in W.ingressi.values() if not (q.esterni and d['nome'].startswith(CF.COPIA))}
    arrivi = {rj: dove[x] for x, rj in q.arrivi.items()}
    uscite = {n: {'w': w, 'parole': [posto(Pn.posto_uscita[x], x) for x in xs]} for n, w, xs in W.uscite}
    core = set(prog) | set(init) | set(Pn.ingr) | {d['core'] for d in memorie.values()} | set(Pn.padrone.values())
    core |= set(Pn.posto_uscita.values())
    return {'p': p, 'NX': div.NX, 'NY': div.NY, 'vcpl': Pn.vcpl, 'R': R, 'Rn': Rn, 'L': L, 'W': W_core, 'prog': prog,
            'core': {c: dict(init.get(c, {})) for c in sorted(core)}, 'tabella': list(getattr(W, 'tabella', [0] * 32)),
            'registri': registri, 'ingressi': ingressi, 'uscite': uscite, 'memorie': memorie, 'arrivi': arrivi,
            'caselle': {(s['nome'], j): q.esporta[x] for s in W.stato.values() for j, x in enumerate(s['parole']) if x in q.esporta}}


def _parola(v, j):
    return (v >> (16 * j)) & 0xFFFF


def _documento(parti, F, **resto):
    x = parti[0]
    core = [{'fpga': q['p'], 'core': c, 'init': sorted([r, v] for r, v in i.items()), 'tabella': q['tabella']}
            for q in parti for c, i in q['core'].items()]
    doc = {'isa': 2, 'F': F, 'NX': x['NX'], 'NY': x['NY'], 'R': x['R'], 'Rn': x['Rn'], 'W': max(q['W'] for q in parti), 'P': P_MAX,
           'L': x['L'], 'vcpl': max(q['vcpl'] for q in parti), 'core': core, **resto}
    return doc, {(q['p'], c): v for q in parti for c, v in q['prog'].items()}


def unisci(parti, F, stati):
    """parti: una per FPGA, None se la FPGA è vuota. stati: {registro: (larghezza, init, FPGA del padrone)}. -> (doc, istruzioni)."""
    vive = [dict(q, core={c: dict(i) for c, i in q['core'].items()}) for q in parti if q]
    if len({(q['NX'], q['NY'], q['R'], q['Rn'], q['L']) for q in vive}) != 1:
        raise CF.ErroreCompilaFpga('FPGA con parametri diversi')
    caselle = {(q['p'], s): rj for q in vive for rj, s in q['caselle'].items()}
    casella = {rj: (o, s) for (o, s), rj in caselle.items()}
    scambi = {k: [] for k in sorted(caselle)}
    registri, ingressi, uscite, memorie = {}, {}, {}, {}
    for q in vive:
        registri.update({n: dict(v, copie=list(v['copie'])) for n, v in q['registri'].items()})
        uscite.update(q['uscite'])
        memorie.update(q['memorie'])
        for n, v in q['ingressi'].items():
            e = ingressi.setdefault(n, {'w': v['w'], 'parole': [[] for _ in v['parole']]})
            for tutti, qui in zip(e['parole'], v['parole']):
                tutti += qui
    for q in vive:
        per_copia = collections.defaultdict(dict)                         # (registro, core) -> {numero della parola: posto}
        for (rn, j), posti in q['arrivi'].items():
            scambi[casella[(rn, j)]] += posti
            for x in posti:
                v = _parola(stati[rn][1], j)
                if v:
                    q['core'][x[1]][x[2]] = v
                per_copia[(rn, x[1])][j] = x
        for (rn, _c), ws in sorted(per_copia.items()):
            registri[rn]['copie'].append([ws.get(j, y) for j, y in enumerate(registri[rn]['padrone'])])
    return _documento(vive, F, scambi=[{'fpga': o, 'casella': s, 'destinazioni': d} for (o, s), d in scambi.items()],
                      registri=registri, ingressi=ingressi, uscite=uscite, memorie=memorie)


def da_sola(q, stati):
    """la FPGA q come un chip a sé: le parole che arrivano sono ingressi `x:REGISTRO`, le caselle non vanno a nessuno."""
    if q.get('images'):
        raise CF.ErroreCompilaFpga(f'una FPGA da sola non porta il contenuto iniziale delle memorie (immagine): {q["images"]}')
    q = dict(q, p=0)

    def z(posti):
        return [[0, c, r] for _p, c, r in posti]
    ingressi = {n: {'w': v['w'], 'parole': [z(x) for x in v['parole']]} for n, v in q['ingressi'].items()}
    for rn in sorted({rn for rn, _j in q['arrivi']}):
        w = stati[rn][0]
        ingressi[CF.COPIA + rn] = {'w': w, 'parole': [z(q['arrivi'].get((rn, j), [])) for j in range(-(-w // 16))]}
    return _documento([q], 1, scambi=[{'fpga': 0, 'casella': s, 'destinazioni': []} for s in sorted(q['caselle'].values())],
                      registri={n: {'w': v['w'], 'padrone': z(v['padrone']), 'copie': [z(x) for x in v['copie']]}
                                for n, v in q['registri'].items()},
                      ingressi=ingressi, uscite={n: {'w': v['w'], 'parole': z(v['parole'])} for n, v in q['uscite'].items()},
                      memorie={n: dict(v, fpga=0) for n, v in q['memorie'].items()})


__all__ = ['parte', 'unisci', 'da_sola', 'P_MAX', 'CAL']
