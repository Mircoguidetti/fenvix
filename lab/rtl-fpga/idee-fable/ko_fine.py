"""Knock-out più fine (R2, decisione D2 di Mirco del 21/12/2026): docs/rtl-fpga/idee-fable/PIANO-KO-FINE.md.

Usa knockout.py, risveglio.py, due_rocket.py e base_stesso_compilatore.py da fuori, così come sono.

Passi (sottocomandi, ognuno scrive in DATI):
  traccia C      : valori nati fuori da S' e dal banco (operazioni senza const e memr, registri), da K_S a N del
                   carico C: cambia o no, valore a K_S -> DATI/tracce/C.json                       (passo 2)
  costruisci     : costanti, 13 varianti, ingressi per l'host (regola unica), controlli, lascia-uno-fuori
                   -> DATI/varianti.json e DATI/varianti/NOME.fnx                                    (passi 3, 5b)
  confronta C    : ogni variante costruita dal .fnx del carico C, confronto con l'originale -> DATI/confronti/C.json (passo 4)
  compila NOME   : M1 a k = 9-32 e M2 a k = 16-40 (più k - 1 se sta al k più piccolo) -> DATI/compilati/NOME.json (passo 5)
  conto          : guadagni con velocita() di base_stesso_compilatore.py -> DATI/conto.json          (passo 5)

Uso: /home/claude/strumenti/venv/bin/python -I ko_fine.py DATI SOTTOCOMANDO [ARG]
  DATI contiene A.fnx, A.ist.json, B.fnx, roms/Cn/rom.img (genera_risveglio.sh).
"""
import collections
import json
import os
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import knockout as KO  # noqa: E402
import risveglio as RV  # noqa: E402

RIS = os.path.join(QUI, 'risultati')
CARICHI = ('A', 'B') + RV.CARICHI                        # 11 carichi
ALLENAMENTO = ('A', 'B') + tuple(c for c in RV.CARICHI if c != RV.TENUTO_FUORI)   # 10: A, B, C0-C7
BANCO = KO.BANCO


class ErroreKoFine(Exception):
    pass


# ---------- dati di base ----------

def base(dati):
    """-> dizionario con f (A), m, S, S1 (S'), W (16 istanze tolte), K_S, N dei carichi, sveglie per carico."""
    r = json.load(open(os.path.join(RIS, 'test3-knockout.json')))
    v = json.load(open(os.path.join(RIS, 'risveglio.json')))
    S = set(r['AB']['spente_alte'])
    W = set(v['S_primo']['tolte'])
    S1 = S - W
    if len(S1) != v['S_primo']['istanze']:
        raise ErroreKoFine('S\' non ha le istanze di risveglio.json')
    N = {'A': v['A']['N'], 'B': v['B']['N']}
    N.update({c: v['carichi'][c]['N'] for c in RV.CARICHI})
    sveglie = {c: set(v['carichi'][c]['sveglie']) for c in RV.CARICHI}
    quanti = {p: sum(p in sveglie[c] for c in RV.CARICHI) for p in W}
    testo_a = open(os.path.join(dati, 'A.fnx')).read()
    f = KO.fnx.leggi_testo(testo_a)
    m = json.load(open(os.path.join(dati, 'A.ist.json')))
    return {'f': f, 'm': m, 'testo_a': testo_a, 'S': S, 'W': W, 'S1': S1, 'K_S': v['K_S'], 'N': N,
            'sveglie': sveglie, 'quanti_carichi': quanti}


def testo_carico(dati, b, c):
    if c == 'A':
        return b['testo_a']
    if c == 'B':
        return open(os.path.join(dati, 'B.fnx')).read()
    if '_rom' not in b:
        b['_rom'] = RV.trova_rom(b['testo_a'], open(RV.ROM_A, 'rb').read())
    ids, dtb = b['_rom']
    return RV.metti_rom(b['testo_a'], ids, open(os.path.join(dati, 'roms', c, 'rom.img'), 'rb').read(), dtb)


def in_insieme(ist, insieme):
    return ist is not None and any(KO.dentro(ist, p) for p in insieme)


def candidati(f, m, S1):
    """valori che si possono mettere a costante: operazioni (non const, non memr) e registri nati fuori da S' e dal
    banco. -> (nodi, registri) ordinati."""
    nodi = [i for i, (op, _w, _a, _x) in f.nodi.items() if op not in ('const', 'memr')
            and not in_insieme(m['nodi'][str(i)], S1) and not in_insieme(m['nodi'][str(i)], BANCO)]
    regs = [r for r, d in f.regs.items() if not in_insieme(m['registri'][d['nome']], S1)
            and not in_insieme(m['registri'][d['nome']], BANCO)]
    return sorted(nodi), sorted(regs)


# ---------- passo 2: traccia ----------

def traccia(f, nodi, regs, N, K):
    """-> {id: [cambia (0/1), valore a K]} per nodi e registri, da K a N compresi."""
    g = KO.fnx.leggi_testo(f.testo())
    base_usc = len(f.uscite)
    for j, v in enumerate(nodi):
        g.uscita(f'__t{j}', v)
    it = KO.interprete.Interprete(g, 'generato')
    pos = [base_usc + j for j in range(len(nodi))]
    att_n, att_r = None, None
    for k in range(N + 1):
        it.imposta({'reset': KO.reset(k)})
        res = it._fn(it.I, it.R, it.M)
        it._ultimo = res
        out = res[0]
        if k == K:
            val_n = [out[p] for p in pos]
            val_r = [it.R[r] for r in regs]
            att_n = list(range(len(nodi)))
            att_r = list(range(len(regs)))
            base_n, base_r = list(val_n), list(val_r)
        elif k > K:
            if [out[pos[i]] for i in att_n] != [base_n[i] for i in att_n]:
                att_n = [i for i in att_n if out[pos[i]] == base_n[i]]
            if [it.R[regs[i]] for i in att_r] != [base_r[i] for i in att_r]:
                att_r = [i for i in att_r if it.R[regs[i]] == base_r[i]]
        it.fronte()
    fermi_n, fermi_r = set(att_n), set(att_r)
    out = {}
    for i, v in enumerate(nodi):
        out[str(v)] = [0 if i in fermi_n else 1, val_n[i]]
    for i, r in enumerate(regs):
        out[str(r)] = [0 if i in fermi_r else 1, val_r[i]]
    return out


def cmd_traccia(dati, c):
    b = base(dati)
    t0 = time.time()
    fc = KO.fnx.leggi_testo(testo_carico(dati, b, c))
    nodi, regs = candidati(fc, b['m'], b['S1'])
    tr = traccia(fc, nodi, regs, b['N'][c], b['K_S'])
    os.makedirs(os.path.join(dati, 'tracce'), exist_ok=True)
    json.dump({'carico': c, 'N': b['N'][c], 'K': b['K_S'], 'nodi': len(nodi), 'registri': len(regs),
               'secondi': round(time.time() - t0), 'valori': tr}, open(os.path.join(dati, 'tracce', c + '.json'), 'w'))
    print(c, 'traccia', len(nodi), 'nodi', len(regs), 'registri', round(time.time() - t0), 's',
          sum(x[0] == 0 for x in tr.values()), 'fermi', flush=True)


# ---------- passo 3: costanti, pulizia, ingressi ----------

def costanti_da(tracce, carichi, ammessi):
    """valori di `ammessi` fermi in tutti i carichi dati e con lo stesso valore -> {id: valore}."""
    out = {}
    for v in ammessi:
        s = str(v)
        xs = [tracce[c][s] for c in carichi]
        if all(x[0] == 0 for x in xs) and len({x[1] for x in xs}) == 1:
            out[v] = xs[0][1]
    return out


def vivi(f, radici_reg_mem, costanti, radici_in_piu):
    """stessa visita di knockout.knockout (r. 199-227): -> (nodi, registri, memorie) vivi."""
    ingr = {i for i, _n, _w in f.ingressi}
    vn, vr, vm = set(), set(), set()
    pila = [v for _n, v in f.uscite] + list(radici_reg_mem) + list(radici_in_piu)
    while pila:
        v = pila.pop()
        if v in costanti or v in ingr:
            continue
        if v in f.nodi:
            if v not in vn:
                vn.add(v)
                pila.extend(f.nodi[v][2])
        elif v in f.regs:
            if v not in vr:
                vr.add(v)
                pila.append(f.regs[v]['next'])
        elif v in f.mems:
            if v not in vm:
                vm.add(v)
                for t in f.mems[v]['scritture']:
                    pila.extend(t)
        else:
            raise ErroreKoFine(f'valore %{v} sconosciuto')
    return vn, vr, vm


def tutte_le_istanze(m):
    """insieme per cui nessun registro e nessuna memoria fa da radice in knockout.knockout (pulizia F2)."""
    return {''} | {p for p in KO.istanze(m) if '/' not in p}


def memorie_banco(f, m):
    return {x for x, d in f.mems.items() if in_insieme(m['memorie'][d['nome']], BANCO)}


def radici_knockout(f, m, Sx):
    """registri e memorie che knockout.knockout prende come radici con l'insieme Sx (r. 206-207)."""
    return ([r for r, d in f.regs.items() if not in_insieme(m['registri'][d['nome']], Sx)] +
            [x for x, d in f.mems.items() if not in_insieme(m['memorie'][d['nome']], Sx)])


def letti(f, v):
    if v in f.nodi:
        return list(f.nodi[v][2])
    if v in f.regs:
        return [f.regs[v]['next']]
    return [a for t in f.mems[v]['scritture'] for a in t]


def cono(f, costanti):
    """valori da cui dipendono le costanti (verso gli ingressi): la logica che può morire per colpa loro."""
    out, pila = set(), list(costanti)
    while pila:
        v = pila.pop()
        if v in out:
            continue
        out.add(v)
        if v in f.nodi or v in f.regs or v in f.mems:
            pila.extend(letti(f, v))
    return out


def costruisci_variante(f, m, b, pulizia, cost, rad0, regione, controllo_cono=None):
    """-> spec (S, costanti, radici_in_piu) e conteggi. Regola unica degli ingressi (PIANO-KO-FINE.md passo 3):
    logica tolta = viva nell'intero con la stessa pulizia e non viva qui; deve nascere dentro `regione`
    (o, con controllo_cono, stare nel cono delle costanti); ingressi = valori non tolti letti dalla logica tolta,
    const esclusi; una memoria fra gli ingressi è sostituita dalle memr tolte che la leggono."""
    const_n = {i for i, d in f.nodi.items() if d[0] == 'const'}
    if pulizia == 'F1':
        Sx = set(b['S1']) if cost else set()
        rr = radici_knockout(f, m, Sx)
        base_v = vivi(f, radici_knockout(f, m, set()), {}, ())
        extra = set()
    else:
        Sx = tutte_le_istanze(m)
        rr = []
        extra = memorie_banco(f, m)
        base_v = vivi(f, [], {}, extra)
    def ammesso(v):
        ist = m['memorie'][f.mems[v]['nome']] if v in f.mems else KO.nasce(f, m, v)
        return in_insieme(ist, regione) or (controllo_cono is not None and v in controllo_cono)
    rad = set(rad0)
    for giro in range(50):
        vn, vr, vm = vivi(f, rr, cost, rad | extra)
        tolti = (base_v[0] - vn - const_n) | (base_v[1] - vr) | (base_v[2] - vm)
        # come ingressi_di: si guarda solo la logica tolta che può essere tolta (regione, o cono per B1); quello che
        # legge e che nasce fuori diventa ingresso, resta calcolato nel chip, e al giro dopo non è più tolto
        tolti_ok = {v for v in tolti if ammesso(v)}
        nuovi = set()
        for v in tolti_ok:
            if v in f.nodi and f.nodi[v][0] == 'memr' and f.nodi[v][2][0] not in tolti_ok:
                nuovi.add(v)                  # memr tolta che legge una memoria viva: va all'host il valore letto
                continue
            for a in letti(f, v):
                if a not in tolti_ok and a not in const_n and a not in cost:
                    nuovi.add(a)
        nuovo_rad = set(rad0) | nuovi         # ingressi = bordo della logica tolta di questo giro (più quelli di S')
        if nuovo_rad == rad:
            break
        rad = nuovo_rad
    else:
        raise ErroreKoFine('ingressi per l\'host: nessun punto fisso in 50 giri')
    # controlli: logica tolta solo nella regione (o nel cono delle costanti, per B1); la visita è quella di knockout
    fuori = [v for v in tolti if not ammesso(v)]
    if fuori:
        raise ErroreKoFine(f'{len(fuori)} valori tolti fuori dalla regione, per esempio %{sorted(fuori)[:5]}')
    g, n = KO.knockout(f, m, Sx, cost, rad | extra)
    if n['operazioni'] != len(vn) or n['registri'] != len(vr) or n['memorie'] != len(vm):
        raise ErroreKoFine(f'visita diversa da knockout.knockout: {n} contro {len(vn)}, {len(vr)}, {len(vm)}')
    ingressi = sorted(x for x in rad if x not in cost and x not in f.mems)
    bit = sum(f.larghezza(x) for x in ingressi)
    conti = {'operazioni_senza_const': sum(1 for x in vn if x not in const_n), 'registri': len(vr),
             'memorie': len(vm), 'costanti': len(cost), 'ingressi_host': len(ingressi),
             'ingressi_host_bit_per_ciclo': bit, 'tolti': len(tolti), 'giri_punto_fisso': giro + 1,
             'operazioni_senza_const_intero': len(base_v[0] - const_n)}
    spec = {'S': sorted(Sx), 'costanti': {str(k): v for k, v in cost.items()}, 'radici': sorted(rad | extra)}
    return g, spec, conti


def da_spec(f, m, spec):
    cost = {int(k): v for k, v in spec['costanti'].items()}
    return KO.knockout(f, m, set(spec['S']), cost, spec['radici'])[0]


def lascia_uno_fuori(f, m, tracce, ammessi):
    """per ogni carico L: costanti imparate dagli altri 10 e rotte da L, istanza per istanza."""
    out = {}
    for L in CARICHI:
        altri = [c for c in CARICHI if c != L]
        cost = costanti_da(tracce, altri, ammessi)
        rotte = collections.defaultdict(list)
        for v, val in cost.items():
            x = tracce[L][str(v)]
            if x[0] or x[1] != val:
                rotte[KO.nasce(f, m, v)].append(v)
        out[L] = {'imparate': len(cost), 'rotte': sum(len(x) for x in rotte.values()),
                  'per_istanza': {p: {'quante': len(x), 'esempi': [segnale(f, m, v) for v in sorted(x)[:3]]}
                                  for p, x in sorted(rotte.items())}}
    return out


def segnale(f, m, v):
    if v in f.regs:
        return 'registro ' + f.regs[v]['nome']
    return f'%{v} {f.nodi[v][0]} in {m["nodi"][str(v)]}'


def cmd_costruisci(dati):
    t0 = time.time()
    b = base(dati)
    f, m, S1, W = b['f'], b['m'], b['S1'], b['W']
    tracce = {c: json.load(open(os.path.join(dati, 'tracce', c + '.json')))['valori'] for c in CARICHI}
    nodi, regs = candidati(f, m, S1)
    tutti = nodi + regs
    if any(set(tracce[c]) != {str(v) for v in tutti} for c in CARICHI):
        raise ErroreKoFine('tracce con valori diversi dai candidati')
    W_uno = {p for p in W if b['quanti_carichi'][p] == 1}
    W_prov = W - W_uno
    if len(W_uno) != 5 or len(W_prov) != 11:
        raise ErroreKoFine(f'attese 5 istanze svegliate da un solo carico, trovate {sorted(W_uno)}')
    nasce = {v: KO.nasce(f, m, v) for v in tutti}
    regioni = {'F_provato': [v for v in tutti if in_insieme(nasce[v], W_prov)],
               'F_tutto': [v for v in tutti if in_insieme(nasce[v], W)],
               'B1_provato': [v for v in tutti if not in_insieme(nasce[v], W_uno)],
               'B1_tutto': tutti}
    r3 = json.load(open(os.path.join(RIS, 'test3-knockout.json')))
    trA = KO.traccia(f, m, r3['A']['N'], r3['A']['K'])           # come risveglio.py: costanti delle porte di S'
    cost1, _ = KO.costanti_di(f, m, S1, trA)
    ingr1, _ = KO.ingressi_di(f, m, S1)
    out = {'W_uno': sorted(W_uno), 'W_provato': sorted(W_prov), 'candidati': {'nodi': len(nodi), 'registri': len(regs)},
           'varianti': {}, 'lascia_uno_fuori': {}, 'C8': {}}
    os.makedirs(os.path.join(dati, 'varianti'), exist_ok=True)
    regione_base = S1 | W

    def salva(nome, g, spec, conti):
        open(os.path.join(dati, 'varianti', nome + '.fnx'), 'w').write(g.testo())
        out['varianti'][nome] = {'spec': spec, 'conti': conti}
        print(nome, json.dumps(conti), flush=True)

    # intero e S' (vecchia regola: ingressi_di, come risveglio.py)
    g, n = KO.knockout(f, m, set(), {})
    salva('intero', g, {'S': [], 'costanti': {}, 'radici': []},
          {'operazioni_senza_const': sum(1 for x, d in g.nodi.items() if d[0] != 'const')})
    g, s, c = costruisci_variante(f, m, b, 'F2', {}, (), set())
    salva('intero_F2', g, s, c)
    g, n = KO.knockout(f, m, S1, cost1, ingr1)
    salva('Sp_vecchia', g, {'S': sorted(S1), 'costanti': {str(k): v for k, v in cost1.items()}, 'radici': sorted(ingr1)},
          {'operazioni_senza_const': sum(1 for x, d in g.nodi.items() if d[0] != 'const'),
           'ingressi_host_bit_per_ciclo': KO.ingressi_di(f, m, S1)[1]})
    for pul in ('F1', 'F2'):
        g, s, c = costruisci_variante(f, m, b, pul, dict(cost1), ingr1, regione_base)
        salva('Sp' + ('' if pul == 'F1' else '_F2'), g, s, c)
    for nome, ammessi in regioni.items():
        cw = costanti_da(tracce, ALLENAMENTO, ammessi)
        cost = dict(cost1)
        cost.update(cw)
        rot8 = [v for v, val in cw.items() if tracce['C8'][str(v)][0] or tracce['C8'][str(v)][1] != val]
        out['C8'][nome] = {'costanti': len(cw), 'rotte_da_C8': len(rot8), 'esempi': [segnale(f, m, v) for v in rot8[:5]]}
        b1 = nome.startswith('B1')
        for pul in ('F1', 'F2'):
            g, s, c = costruisci_variante(f, m, b, pul, cost, ingr1, regione_base, cono(f, cw) if b1 else None)
            c['costanti_nuove'] = len(cw)
            salva(f'{nome}_{pul}', g, s, c)
        out['lascia_uno_fuori'][nome] = lascia_uno_fuori(f, m, tracce, ammessi)
    out['secondi'] = round(time.time() - t0)
    json.dump(out, open(os.path.join(dati, 'varianti.json'), 'w'), indent=1, sort_keys=True)
    print('costruisci fine', out['secondi'], 's', json.dumps(out['C8']), flush=True)


# ---------- passo 4: confronto con l'originale ----------

def cmd_confronta(dati, c):
    b = base(dati)
    v = json.load(open(os.path.join(dati, 'varianti.json')))
    fc = KO.fnx.leggi_testo(testo_carico(dati, b, c))
    out = {}
    for nome, x in sorted(v['varianti'].items()):
        if nome in ('intero', 'Sp_vecchia'):
            continue                            # intero = originale; S' con la vecchia regola provato il 17/12
        t0 = time.time()
        g = da_spec(fc, b['m'], x['spec'])
        K = 0 if nome == 'intero_F2' else b['K_S']
        primo, cosa = KO.confronta(fc, g, b['N'][c], K)
        out[nome] = {'primo_diverso': primo, 'cosa': cosa, 'K': K, 'secondi': round(time.time() - t0)}
        print(c, nome, primo, cosa, out[nome]['secondi'], 's', flush=True)
    os.makedirs(os.path.join(dati, 'confronti'), exist_ok=True)
    json.dump(out, open(os.path.join(dati, 'confronti', c + '.json'), 'w'), indent=1, sort_keys=True)


# ---------- passo 5: compilazione e conto ----------

KS1 = tuple(range(9, 33))
KS2 = tuple(range(16, 41))


def cmd_compila(dati, nome):
    import due_rocket
    g = KO.fnx.leggi_testo(open(os.path.join(dati, 'varianti', nome + '.fnx')).read())
    g2 = due_rocket.due_copie(g)
    d = {'M1': {}, 'M2': {}}
    for M, ks, gg in (('M1', list(KS1), g), ('M2', list(KS2), g2)):
        while ks:
            k = ks.pop(0)
            x = due_rocket.misura(gg, k)
            d[M][str(k)] = x
            print('COMPILA', nome, M, k, 'sta' if x['sta'] else 'nonsta', x.get('vcpl', '-'), x.get('istruzioni', '-'),
                  flush=True)
            piu_piccolo = min(int(z) for z in d[M])
            if x['sta'] and k == piu_piccolo and k > 2:
                ks.insert(0, k - 1)            # sta al k più piccolo: si prova k - 1 (PIANO-KO-FINE.md passo 5)
    os.makedirs(os.path.join(dati, 'compilati'), exist_ok=True)
    json.dump(d, open(os.path.join(dati, 'compilati', nome + '.json'), 'w'), indent=1, sort_keys=True)


def cmd_conto(dati):
    from base_stesso_compilatore import velocita
    v = json.load(open(os.path.join(dati, 'varianti.json')))
    comp = {n: json.load(open(os.path.join(dati, 'compilati', n + '.json'))) for n in v['varianti']}
    # passo 4 del piano: una variante che diverge su un carico di allenamento ferma il conto; su C8 vale solo come tetto
    diverse = {}
    for c in CARICHI:
        conf = json.load(open(os.path.join(dati, 'confronti', c + '.json')))
        if set(conf) != set(v['varianti']) - {'intero', 'Sp_vecchia'}:
            raise ErroreKoFine(f'confronti di {c} incompleti')
        for n, x in conf.items():
            if x['primo_diverso'] is not None:
                if c != RV.TENUTO_FUORI:
                    raise ErroreKoFine(f'{n} diverge su {c} al ciclo {x["primo_diverso"]}: codice sbagliato')
                diverse[n] = x['primo_diverso']
    out = {'C_266': {}, 'C_libero': {}, 'diverge_su_C8': diverse}
    for C, chiave in ((RV.C_PRUDENTE, 'C_266'), (None, 'C_libero')):
        vel = {n: velocita(comp[n], C) for n in comp}
        for n in comp:
            base_n = 'intero_F2' if n.endswith('F2') else 'intero'
            out[chiave][n] = {'guadagno': vel[n][0] / vel[base_n][0], 'migliore': vel[n][1], 'base': base_n}
    # soglia per 1,15 con 266 core, come base_stesso_compilatore.py, per ogni base
    out['soglia_1_15'] = {}
    for n in comp:
        base_n = 'intero_F2' if n.endswith('F2') else 'intero'
        v_int, _bi = velocita(comp[base_n], RV.C_PRUDENTE)
        _vv, best = velocita(comp[n], RV.C_PRUDENTE)
        M, k = best.split(' k=')
        x = comp[n][M][k]
        copie = (2 if M == 'M2' else 1) * (RV.C_PRUDENTE // int(k))
        vmax = copie / (1.15 * v_int)
        out['soglia_1_15'][n] = {'migliore': best, 'vcpl': x['vcpl'], 'vcpl_max': vmax, 'istruzioni': x['istruzioni'],
                                 'istruzioni_obiettivo': vmax * x['istruzioni'] / x['vcpl']}
    json.dump(out, open(os.path.join(dati, 'conto.json'), 'w'), indent=1, sort_keys=True)
    for n in sorted(comp):
        print(f"{n:16s} C266 {out['C_266'][n]['guadagno']:.4f} ({out['C_266'][n]['migliore']})  "
              f"C libero {out['C_libero'][n]['guadagno']:.4f}")


def main():
    dati, cmd = sys.argv[1], sys.argv[2]
    arg = sys.argv[3] if len(sys.argv) > 3 else None
    {'traccia': lambda: cmd_traccia(dati, arg), 'costruisci': lambda: cmd_costruisci(dati),
     'confronta': lambda: cmd_confronta(dati, arg), 'compila': lambda: cmd_compila(dati, arg),
     'conto': lambda: cmd_conto(dati)}[cmd]()


if __name__ == '__main__':
    main()
