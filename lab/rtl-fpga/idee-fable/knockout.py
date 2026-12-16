"""Test 3 di Fable, knock-out (docs/rtl-fpga/idee-fable/PIANO-TEST3.md, passi T2-T5).

Funzioni (gli strumenti del progetto si usano come sono: interprete, costo.py, compila_fpga):
- traccia(f, m, N, K): valori delle porte marcate e cambi dei registri per istanza in [K, N] (T2).
- spente(m, tr): istanze SPENTE (0 cambi su tutte le porte), le più alte, cima e banco di prova esclusi (T3).
- costo_attribuito(f, m, S): somma dei costi L2 di operazioni, next e memw dentro S (T3, regola di Fable).
- knockout(f, m, S, costanti): FNX-IR con le porte di S nate dentro S messe a costante e la pulizia a punto fisso
  (radici: uscite della cima, registri e memorie fuori da S) (T4).
- confronta(f, g, N, K): l'originale fino a K, poi lo stato copiato per nome nel knock-out g; confronto a ogni ciclo
  fino a N di registri, memorie e uscite di g (T5). -> primo ciclo diverso o None.

Uso: /home/claude/strumenti/venv/bin/python -I knockout.py A.fnx A.ist.json NA B.fnx B.ist.json NB USCITA_DIR
"""
import collections
import json
import os
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, '..', 'fase1', 'fnxir'))
sys.path.insert(0, os.path.join(QUI, '..', 'fase2', 'compilatore'))
import fnx  # noqa: E402
import interprete  # noqa: E402

BANCO = ('mem', 'mmio_mem')        # memorie del banco di prova (SimAXIMem), non sono il chip
RESET = 20                          # come prova_rocket.py: reset alto nei primi 20 cicli


class ErroreKnockout(Exception):
    pass


def dentro(ist, p):
    """l'istanza ist è p o un suo figlio."""
    return ist == p or ist.startswith(p + '/')


def istanza_valore(f, m, v):
    """istanza in cui nasce il valore v (operazione o registro), None per un ingresso."""
    if v in f.nodi:
        return m['nodi'][str(v)]
    if v in f.regs:
        return m['registri'][f.regs[v]['nome']]
    return None


def porte_per_istanza(m):
    d = collections.defaultdict(dict)
    for chiave, v in m['porte'].items():
        p, porta = chiave.split('|', 1)
        d[p][porta] = v
    return d


def istanze(m):
    tutte = set(m['nodi'].values()) | set(m['registri'].values()) | set(m['memorie'].values())
    tutte |= {k.split('|', 1)[0] for k in m['porte']} | {k.split('|', 1)[0] for k in m['porte_senza_valore']}
    for p in list(tutte):                       # anche gli antenati senza niente di proprio
        parti = p.split('/')
        for j in range(1, len(parti)):
            tutte.add('/'.join(parti[:j]))
    tutte.discard('')
    return tutte


def reset(k):
    return 1 if k < RESET else 0


def traccia(f, m, N, K):
    """T2. -> {'porte': {chiave: (cambi in [K, N], valore al ciclo K)}, 'reg_cambiano': {istanza: n registri}}.
    Un cambio è fra due cicli consecutivi entrambi in [K, N] (k-1 -> k con K < k <= N)."""
    if not 0 < K <= N:
        raise ErroreKnockout(f'serve 0 < K <= N, dati K = {K}, N = {N}')
    g = fnx.leggi_testo(f.testo())
    chiavi = sorted(m['porte'])
    uscite = {}
    for j, ch in enumerate(chiavi):
        v = m['porte'][ch]
        if v in g.nodi:
            uscite[ch] = f'__porta{j}'
            g.uscita(uscite[ch], v)
    it = interprete.Interprete(g, 'generato')
    ingr = {i for i, _n, _w in f.ingressi}
    cambi = dict.fromkeys(chiavi, 0)
    valore_k, prima = {}, None
    regs = list(f.regs)
    reg_prima, reg_cambia = None, set()
    for k in range(N + 1):
        it.imposta({'reset': reset(k)})
        o = it.valuta()
        ora = {}
        for ch in chiavi:
            v = m['porte'][ch]
            if ch in uscite:
                ora[ch] = o[uscite[ch]]
            elif v in f.regs:
                ora[ch] = it.R[v]
            elif v in ingr:
                ora[ch] = it.I[v]
            else:
                raise ErroreKnockout(f'porta {ch}: valore %{v} né operazione né registro né ingresso')
        rv = [it.R[i] for i in regs]
        if k == K:
            valore_k = dict(ora)
        if k > K:
            for ch in chiavi:
                if ora[ch] != prima[ch]:
                    cambi[ch] += 1
            for i, a, b in zip(regs, reg_prima, rv):
                if a != b:
                    reg_cambia.add(i)
        prima, reg_prima = ora, rv
        it.fronte()
    reg_ist = collections.Counter(m['registri'][f.regs[i]['nome']] for i in reg_cambia)
    return {'porte': {ch: (cambi[ch], valore_k[ch]) for ch in chiavi}, 'reg_cambiano': dict(reg_ist)}


def spente(m, tr):
    """T3. -> (SPENTE più alte, tutte le SPENTE, SPENTE senza porte marcate)."""
    pp = porte_per_istanza(m)
    tutte = istanze(m)
    sp, senza_porte = set(), set()
    for p in tutte:
        if any(dentro(p, b) for b in BANCO):
            continue
        porte = pp.get(p, {})
        if all(tr['porte'][f'{p}|{q}'][0] == 0 for q in porte):
            sp.add(p)
            if not porte:
                senza_porte.add(p)
    alte = {p for p in sp if not any(dentro(p, a) and a != p for a in sp)}
    return alte, sp, senza_porte


def costo_attribuito(f, m, S, c):
    """somma dei costi L2 (c = costo.costi(f)) di operazioni, next e memw dentro le istanze di S."""
    def in_s(ist):
        return any(dentro(ist, p) for p in S)
    tot = sum(n for fid, n in c['op'].items() if in_s(m['nodi'][str(fid)]))
    tot += sum(n for r, n in c['next'].items() if in_s(m['registri'][f.regs[r]['nome']]))
    tot += sum(n for x, n in c['memw'].items() if in_s(m['memorie'][f.mems[x]['nome']]))
    return tot


def costanti_di(f, m, S, tr):
    """porte di S il cui valore nasce dentro S -> {valore FNX-IR: costante}; le altre non si toccano."""
    pp = porte_per_istanza(m)
    out, fuori = {}, 0
    for p in S:
        for q, v in pp.get(p, {}).items():
            ist = istanza_valore(f, m, v)
            if ist is None or not dentro(ist, p):
                fuori += 1
                continue
            cambi, val = tr['porte'][f'{p}|{q}']
            if cambi:
                raise ErroreKnockout(f'porta {p}|{q} cambia {cambi} volte: {p} non è SPENTA')
            if v in out and out[v] != val:
                raise ErroreKnockout(f'valore %{v} con due costanti')
            out[v] = val
    return out, fuori


def nasce(f, m, v):
    """istanza in cui nasce v (operazione, registro o memoria); None per un ingresso della cima."""
    if v in f.mems:
        return m['memorie'][f.mems[v]['nome']]
    return istanza_valore(f, m, v)


def ingressi_di(f, m, S):
    """valori nati fuori da S e letti dentro S (operazioni, next e scritture di memoria di S): sono gli ingressi che
    l'host deve ricevere per far girare S in ritardo, costanti escluse. Gli ingressi della cima (reset) li ha già
    l'host e non si contano. -> (insieme dei valori, bit per ciclo)."""
    def in_s(ist):
        return ist is not None and any(dentro(ist, p) for p in S)
    letti = []
    for i, (_op, _w, args, _int) in f.nodi.items():
        if in_s(m['nodi'][str(i)]):
            letti.extend(args)
    for r, d in f.regs.items():
        if in_s(m['registri'][d['nome']]):
            letti.append(d['next'])
    for x, d in f.mems.items():
        if in_s(m['memorie'][d['nome']]):
            for w3 in d['scritture']:
                letti.extend(w3)
    fuori = {v for v in letti if nasce(f, m, v) is not None and not in_s(nasce(f, m, v))
             and not (v in f.nodi and f.nodi[v][0] == 'const')}     # una costante non si spedisce
    bit = sum(f.larghezza(v) for v in fuori if v not in f.mems)
    if any(v in f.mems for v in fuori):
        raise ErroreKnockout('S legge una memoria nata fuori: i bit per l\'host non sono contati')
    return fuori, bit


def knockout(f, m, S, costanti, radici_in_piu=()):
    """T4: FNX-IR nuovo. radici_in_piu: valori da tenere vivi (gli ingressi di S, variante "con controllo").
    -> (g, conteggi)."""
    def in_s(ist):
        return any(dentro(ist, p) for p in S)
    ingr = {i for i, _n, _w in f.ingressi}
    vivi_n, vivi_r, vivi_m = set(), set(), set()
    pila = [v for _n, v in f.uscite]
    pila += [r for r, d in f.regs.items() if not in_s(m['registri'][d['nome']])]
    pila += [x for x, d in f.mems.items() if not in_s(m['memorie'][d['nome']])]
    pila += list(radici_in_piu)
    while pila:
        v = pila.pop()
        if v in costanti or v in ingr:
            continue
        if v in f.nodi:
            if v not in vivi_n:
                vivi_n.add(v)
                pila.extend(f.nodi[v][2])
        elif v in f.regs:
            if v not in vivi_r:
                vivi_r.add(v)
                pila.append(f.regs[v]['next'])
        elif v in f.mems:
            if v not in vivi_m:
                vivi_m.add(v)
                for en, ind, dato in f.mems[v]['scritture']:
                    pila.extend((en, ind, dato))
        else:
            raise ErroreKnockout(f'valore %{v} sconosciuto')
    g = fnx.Fnx()
    g.nome, g.clock = f.nome, f.clock
    nuovo = {}
    for i, nome, w in f.ingressi:
        nuovo[i] = g.ingresso(nome, w)
    for r, d in f.regs.items():
        if r in vivi_r:
            nuovo[r] = g.registro(d['nome'], d['larghezza'], d['init'], d['interno'])
    for x, d in f.mems.items():
        if x in vivi_m:
            nuovo[x] = g.memoria(d['nome'], d['larghezza'], d['profondita'], d['vnome'])

    def val(v):
        if v in costanti:
            if ('k', v) not in nuovo:
                nuovo[('k', v)] = g.op('const', f.larghezza(v), [], [costanti[v]])
            return nuovo[('k', v)]
        return nuovo[v]
    for i, (op, w, args, interi) in f.nodi.items():
        if i in vivi_n:
            nuovo[i] = g.op(op, w, [val(a) for a in args], interi)
    for r in f.regs:
        if r in vivi_r:
            g.prossimo(nuovo[r], val(f.regs[r]['next']))
    for x in f.mems:
        if x in vivi_m:
            for en, ind, dato in f.mems[x]['scritture']:
                g.scrivi(nuovo[x], val(en), val(ind), val(dato))
    for nome, v in f.uscite:
        g.uscita(nome, val(v))
    for j, v in enumerate(sorted(x for x in radici_in_piu if x not in f.mems and x not in costanti)):
        g.uscita(f'__ingresso_host{j}', val(v))     # valore mandato all'host: resta calcolato
    return g, {'operazioni': len(vivi_n), 'registri': len(vivi_r), 'memorie': len(vivi_m),
               'costanti': len(costanti)}


def confronta(f, g, N, K):
    """T5: -> (primo ciclo diverso o None, cosa differisce)."""
    a = interprete.Interprete(f, 'generato')
    b = interprete.Interprete(g, 'generato')
    for k in range(K):
        a.imposta({'reset': reset(k)})
        a.valuta()
        a.fronte()
    ra = {d['nome']: i for i, d in f.regs.items()}
    ma = {d['nome']: i for i, d in f.mems.items()}
    coppie_r = [(ra[d['nome']], i, d['nome']) for i, d in g.regs.items()]
    coppie_m = [(ma[d['nome']], i, d['nome']) for i, d in g.mems.items()]
    for ia, ib, _n in coppie_r:
        b.R[ib] = a.R[ia]
    for ia, ib, _n in coppie_m:
        b.M[ib] = list(a.M[ia])
    for k in range(K, N + 1):
        for x in (a, b):
            x.imposta({'reset': reset(k)})
        oa, ob = a.valuta(), b.valuta()
        if any(oa[n] != ob[n] for n in oa):          # le uscite della cima (g può averne in più per l'host)
            return k, 'uscite'
        for ia, ib, n in coppie_r:
            if a.R[ia] != b.R[ib]:
                return k, f'registro {n}'
        for ia, ib, n in coppie_m:
            if a.M[ia] != b.M[ib]:
                return k, f'memoria {n}'
        a.fronte()
        b.fronte()
    return None, ''


def compila_misura(g, ks=(32, 64, 128)):
    """istruzioni dopo la LUT senza nop e copie, e VCPL, a k fisso."""
    import compila_fpga
    out = {}
    for k in ks:
        _doc, _prog, info = compila_fpga.compila_fpga(g, 1, k=k)
        ist = sum(info['istruzioni'].values())
        nop = sum(info['nop'].values())
        out[k] = {'istruzioni': ist, 'nop': nop, 'copie': info['copie'], 'utili': ist - nop - info['copie'],
                  'vcpl': info['vcpl']}
    return out


def main():
    import costo
    A, MA, NA, B, MB, NB, DIR = sys.argv[1:8]
    NA, NB = int(NA), int(NB)
    os.makedirs(DIR, exist_ok=True)
    rap = {}
    car = {}
    for nome, fp, mp, N in (('A', A, MA, NA), ('B', B, MB, NB)):
        t0 = time.time()
        f = fnx.leggi_testo(open(fp).read())
        m = json.load(open(mp))
        K = N // 10
        tr = traccia(f, m, N, K)
        alte, tutte, senza = spente(m, tr)
        c = costo.costi(f)
        car[nome] = (f, m, N, K, tr, alte, tutte, c)
        rap[nome] = {'N': N, 'K': K, 'istanze': len(istanze(m)), 'spente_tutte': len(tutte),
                     'spente_alte': sorted(alte), 'spente_senza_porte': len(senza), 'secondi_traccia': time.time() - t0}
        print(nome, 'tracciato', rap[nome]['istanze'], 'istanze,', len(tutte), 'spente,', len(alte), 'più alte',
              f'{time.time() - t0:.0f} s', flush=True)
    # A ∩ B: SPENTE in tutti e due con le stesse costanti
    ma_ = car['A'][1]
    sa, sb = car['A'][6], car['B'][6]
    inter = sa & sb
    pp = porte_per_istanza(ma_)
    uguali = {p for p in inter
              if all(car['A'][4]['porte'][f'{p}|{q}'][1] == car['B'][4]['porte'][f'{p}|{q}'][1] for q in pp.get(p, {}))}
    alte_ab = {p for p in uguali if not any(dentro(p, a) and a != p for a in uguali)}
    rap['AB'] = {'spente_tutte': len(inter), 'stesse_costanti': len(uguali), 'spente_alte': sorted(alte_ab)}
    if sorted(car['A'][4]['porte']) != sorted(car['B'][4]['porte']):
        raise ErroreKnockout('A e B hanno porte diverse: mappe delle istanze diverse')
    # istanze di S_A che con il carico B non sono più SPENTE o hanno un'altra costante ("si svegliano")
    sveglie = sorted(p for p in car['A'][5]
                     if any(car['B'][4]['porte'][f'{p}|{q}'][0] or
                            car['B'][4]['porte'][f'{p}|{q}'][1] != car['A'][4]['porte'][f'{p}|{q}'][1]
                            for q in pp.get(p, {})))
    rap['A_su_B_sveglie'] = sveglie
    insiemi = {'A': ('A', 'A', car['A'][5]), 'B': ('B', 'B', car['B'][5]), 'AB': ('A', 'A', alte_ab),
               'A_su_B': ('A', 'B', car['A'][5]), 'AB_su_B': ('A', 'B', alte_ab)}       # knock-out di A (S e costanti) fatto girare con il carico B
    for chiave, (da, carico, S) in insiemi.items():
        f, m, N, K, tr, _a, _t, c = car[carico]
        costanti, fuori = costanti_di(car[da][0], car[da][1], S, car[da][4])
        attr = costo_attribuito(f, m, S, c)
        con_reg = costo_attribuito(f, m, {p for p in S if any(dentro(i, p) for i in tr['reg_cambiano'])}, c)
        per_ist = sorted(((costo_attribuito(f, m, {p}, c), p) for p in S), reverse=True)[:20]
        g0, n0 = knockout(f, m, set(), {})
        g, n1 = knockout(f, m, S, costanti)
        ingr_s, bit = ingressi_di(f, m, S)
        gc, n2 = knockout(f, m, S, costanti, ingr_s)
        c0, c1, c2 = costo.costi(g0)['totale'], costo.costi(g)['totale'], costo.costi(gc)['totale']
        t0 = time.time()
        primo, cosa = confronta(f, g, N, K)
        r = {'carico': carico, 'S': len(S), 'porte_costanti': len(costanti), 'porte_nate_fuori': fuori,
             'costo_totale_L2': c['totale'], 'costo_attribuito': attr, 'costo_attribuito_con_registri_che_cambiano': con_reg,
             'top20': per_ist, 'riferimento': n0, 'knockout': n1, 'legalizzate_rif': c0, 'legalizzate_ko': c1,
             'ingressi_host_valori': len(ingr_s), 'ingressi_host_bit_per_ciclo': bit, 'knockout_con_ingressi': n2,
             'legalizzate_ko_con_ingressi': c2, 'primo_ciclo_diverso': primo, 'cosa_diverso': cosa, 'secondi_confronto': time.time() - t0}
        pc, _cc = confronta(f, gc, N, K)
        r['primo_ciclo_diverso_con_ingressi'] = pc
        if chiave in ('A', 'B', 'AB'):
            r['compilato_rif'], r['compilato_ko'] = compila_misura(g0), compila_misura(g)
            r['compilato_ko_con_ingressi'] = compila_misura(gc)
        rap[chiave + '_misura'] = r
        print(chiave, json.dumps({k: v for k, v in r.items() if k != 'top20'}), flush=True)
    json.dump(rap, open(os.path.join(DIR, 'knockout.json'), 'w'), indent=1, sort_keys=True)


if __name__ == '__main__':
    main()
