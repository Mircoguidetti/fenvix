"""Compilatore dentro una FPGA: FNX-W -> programma per il modello (COMPILATORE.md C1-C4, C6).

compila(W, k=None, L=14, lut=True) -> (doc, istruzioni, info). Con lut, prima fonde i coni in LUT (C5, `lut.py`).
Con k = None compila k = 1, 2, 4, ... fino a K_MAX, tiene quelli
che stanno (P parole di programma, R registri, W parole di memoria per core) e sceglie il più piccolo con VCPL al più
TOLLERANZA volte il migliore (C5a); salta subito un k se le istruzioni in media per core sono più di P (allora nessuna
divisione sta: COMPILATORE.md C1, filtro corretto dopo la misura su Rocket).
Con sposta (di serie), dopo la scelta di k la divisione si migliora spostando alberi fra core (`sposta.py`,
docs/rtl-fpga/fase2/SPOSTA.md §4); la scansione dei k resta senza spostamento. sposta=False dà il compilatore di prima.
Il risultato va a `modello_rif.Programma` o a `modello_rif.scrivi_file`.
"""
import collections
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, '..', 'motore'))
import isa as ISA  # noqa: E402

from calendario import ErroreCalendario, ErroreRegistri, pianifica  # noqa: E402
from dividi import ErroreDividi, Grafo, dividi  # noqa: E402
from legalizza import CAMPI_REG  # noqa: E402
import lut as LUT  # noqa: E402
import registri as RG  # noqa: E402
import sposta as SP  # noqa: E402

R, P_MAX, URAM, W_MAX, NOP_MAX = 2048, 4096, 16384, 32768, 65535
# C5a, scelta di k (deciso da Claude, da rivedere): k della serie fino a K_MAX, il più piccolo con VCPL al più
# TOLLERANZA volte il migliore. K_MAX = 256: la potenza di 2 sotto i circa 400 core del caso prudente
# (PROGETTO-fase2 T1).
K_MAX, TOLLERANZA = 256, 1.05
# REGISTRI.md §2: se un core supera 2.048 registri si spostano i lettori di valori fissi (`registri.py`) prima dello
# spostamento di alberi. Le analisi che misurano la divisione di KaHyPar com'è la mettono a False.
RIPARO_REGISTRI = True


class ErroreCompila(Exception):
    pass


def _programma(Pn, W, membase, tab):
    """C6: parole di 64 bit per core, con `NOP #n` nei buchi."""
    per_core = collections.defaultdict(list)
    for z in Pn.nodi:
        per_core[z.core].append(z)
    prog = {}
    for c, zs in per_core.items():
        zs.sort(key=lambda z: z.t)
        out, ciclo = [], 0
        for z in zs:
            while z.t > ciclo:                   # `NOP #n` ha n da 16 bit: un buco lungo prende più NOP
                n = min(z.t - ciclo, NOP_MAX)
                out.append(ISA.codifica(tab, 'NOP', n=n))
                ciclo += n
            ciclo = z.t + 1
            g = lambda x: Pn.reg[(c, x)]
            if z.tipo == 'op':
                d = W.istr[z.k]
                campi = {f: v for f, v in d.items() if f not in ('nome', 'rd', 'mem', 'i')}
                for f in CAMPI_REG:
                    if f in d:
                        campi[f] = g(d[f])
                if 'mem' in d:
                    campi['base'] = membase[d['mem']] + d['i']
                if d['rd'] is not None:
                    campi['rd'] = g(d['rd'])
                out.append(ISA.codifica(tab, d['nome'], **campi))
            elif z.tipo == 'invio':
                out.append(ISA.codifica(tab, 'SEND', core=z.dest, rd=Pn.reg[(z.dest, z.x)], a=g(z.x)))
            elif z.tipo == 'xinvio':                 # FRA-FPGA.md X3: valore nuovo allo scambio fra FPGA
                out.append(ISA.codifica(tab, 'XSEND', slot=z.dest, a=g(z.legge[0])))
            elif z.tipo == 'scrivi':
                out.append(ISA.codifica(tab, 'OR', rd=g(z.x), a=g(z.legge[0]), b=g(z.legge[0])))
            else:                                    # copia
                out.append(ISA.codifica(tab, 'SEND', core=z.dest, rd=Pn.reg[(z.dest, z.x)], a=g(z.legge[0])))
        prog[(0, c)] = out
    return prog


def parole_per_core(W):
    """T1: memoria locale = numero intero di URAM (16.384 parole) che contiene la memoria più grande, 1 o 2."""
    piu_grande = max((d['P'] * d['n'] for d in W.memorie.values()), default=0)
    return min(max(URAM, -(-piu_grande // URAM) * URAM), W_MAX)


def compila_k(W, k, L=14, tab=None, disposizione='migliore', esporta=None, sposta=False):
    """esporta: {parola di stato: casella} delle parole lette da altre FPGA (FRA-FPGA.md X3); vuoto con F = 1.
    sposta: dopo la divisione, lo spostamento di alberi fra core (`sposta.py`, SPOSTA.md §4)."""
    tab = tab or ISA.leggi_tabella()
    div = dividi(W, k, parole_per_core(W), disposizione=disposizione)
    div, primo = _riparando(W, div, L, tab, esporta, con_piano=sposta)
    if sposta:
        return compila_spostando(W, div, L, tab, esporta, primo=primo)
    return primo


def _riparando(W, div, L, tab, esporta, con_piano):
    """REGISTRI.md §2 punto 6: compila `div`; se un core supera 2.048 registri ripara la divisione (`registri.py`) e
    ricompila. -> (divisione compilata, (doc, prog, info)); con il riparto info['riparto_registri']."""
    try:
        return div, _compila_divisione(W, div, L, tab, esporta, con_piano=con_piano)
    except ErroreRegistri:
        if not RIPARO_REGISTRI:
            raise
    div2, inf = RG.ripara(W, div, L, esporta)
    r = _compila_divisione(W, div2, L, tab, esporta, con_piano=con_piano)
    r[2]['riparto_registri'] = inf
    return div2, r


def compila_spostando(W, div, L, tab, esporta, primo=None):
    """Sposta alberi partendo da `div` (non toccata) e restituisce la compilazione della divisione tenuta, con
    info['sposta']. info['km1'] resta quello di KaHyPar (info['sposta']['km1_kahypar']). primo: la compilazione di
    `div` già fatta (con il Piano), per non rifarla."""
    def prova(d):
        return _compila_divisione(W, d, L, tab, esporta, con_piano=True)
    _div2, (doc, prog, info), inf = SP.sposta(W, div, prova, errori=(ErroreCompila, ErroreCalendario), primo=primo)
    info.pop('piano', None)
    if primo is not None and 'riparto_registri' in primo[2]:
        info['riparto_registri'] = primo[2]['riparto_registri']
    info['sposta'] = dict(inf, applicato=inf['passi_tenuti'] > 0)
    return doc, prog, info


def _compila_divisione(W, div, L, tab, esporta, con_piano=False):
    """Calendario, memoria, programma, P_MAX e documento di una divisione data (il codice di `compila_k` prima
    dello spostamento, invariato). con_piano: il Piano del calendario in info['piano']."""
    W_core = parole_per_core(W)
    k = div.k
    Pn = pianifica(W, div, L, esporta)
    membase, uso = {}, collections.Counter()
    memorie = {}
    for m, d in W.memorie.items():
        c = div.mem_core[m]
        membase[m] = uso[c]
        uso[c] += d['P'] * d['n']
        memorie[d['nome']] = {'fpga': 0, 'core': c, 'base': membase[m], 'parole_per_voce': d['n'],
                              'profondita': d['P'], 'w': d['w']}
    if max(uso.values(), default=0) > W_core:
        raise ErroreCompila(f'memoria locale oltre {W_core} parole')
    prog = _programma(Pn, W, membase, tab)
    lunghe = {c: len(p) for c, p in prog.items() if len(p) > P_MAX}
    if lunghe:
        raise ErroreCompila(f'programmi oltre {P_MAX} parole: {lunghe}')
    init = collections.defaultdict(dict)                 # core -> registro -> valore
    for s in W.stato.values():
        for j, x in enumerate(s['parole']):
            v = (s['init'] >> (16 * j)) & 0xFFFF
            for c in [Pn.padrone[x]] + Pn.copie[x]:
                if v:
                    init[c][Pn.reg[(c, x)]] = v
    for c, cs in Pn.cost.items():
        for x, v in cs.items():
            if v:
                init[c][Pn.reg[(c, x)]] = v
    cores = set(c for _f, c in prog) | set(init) | set(Pn.ingr) | {d['core'] for d in memorie.values()}
    cores |= set(Pn.padrone.values()) | set(Pn.posto_uscita.values())

    def posto(c, x):
        return [0, c, Pn.reg[(c, x)]]
    registri = {}
    for s in W.stato.values():
        padrone = [posto(Pn.padrone[x], x) for x in s['parole']]
        copie = []
        for c in sorted({c for x in s['parole'] for c in Pn.copie[x]}):
            copie.append([posto(c, x) if c in Pn.copie[x] else posto(Pn.padrone[x], x) for x in s['parole']])
        registri[s['nome']] = {'w': s['w'], 'padrone': padrone, 'copie': copie}
    ingressi = {}
    for d in W.ingressi.values():
        ingressi[d['nome']] = {'w': d['w'], 'parole': [[[0, c, Pn.reg[(c, x)]] for c in sorted(Pn.ingr)
                                                        if x in Pn.ingr[c]] for x in d['parole']]}
    uscite = {n: {'w': w, 'parole': [posto(Pn.posto_uscita[x], x) for x in xs]} for n, w, xs in W.uscite}
    doc = {'isa': 1, 'F': 1, 'NX': div.NX, 'NY': div.NY, 'R': R, 'W': W_core,
           'P': P_MAX, 'L': L, 'vcpl': Pn.vcpl,
           'core': [{'fpga': 0, 'core': c, 'init': sorted([r, v] for r, v in init[c].items()),
                     'tabella': list(getattr(W, 'tabella', [0] * 32))}
                    for c in sorted(cores)],
           'registri': registri, 'ingressi': ingressi, 'uscite': uscite, 'memorie': memorie}
    conta = collections.Counter(z.tipo for z in Pn.nodi)
    nop = {c: sum(1 for p in prog[(0, c)] if (p >> 59) == 0) for _f, c in prog}
    info = {'k': k, 'NX': div.NX, 'NY': div.NY, 'vcpl': Pn.vcpl, 'km1': div.km1, 'kahypar_s': div.secondi,
            'istruzioni': {c: len(p) for (_f, c), p in prog.items()}, 'nop': nop,
            'invii': conta['invio'], 'copie': conta['copia'], 'xinvii': conta['xinvio'], 'scritture_padrone': conta['scrivi'],
            'registri': dict(Pn.registri_usati), 'div': div}
    if con_piano:
        info['piano'] = Pn
    return doc, prog, info


def scegli_k(vcpl, tolleranza=TOLLERANZA):
    """C5a: dato {k: VCPL}, il k più piccolo con VCPL al più tolleranza volte il migliore."""
    migliore = min(vcpl.values())
    return min(k for k, v in vcpl.items() if v <= tolleranza * migliore)


def compila(W, k=None, L=14, tab=None, disposizione='migliore', k_max=K_MAX, tolleranza=TOLLERANZA, lut=True,
            esporta=None, sposta=True):
    info_lut = None
    if lut:                                          # C5: coni fusi in LUT prima della divisione
        W, info_lut = LUT.fondi(W)
    if k is not None:
        doc, prog, info = compila_k(W, k, L, tab, disposizione, esporta, sposta=sposta)
        info['lut'] = info_lut
        return doc, prog, info
    errori, provati, k = [], {}, 1
    pesi = sum(Grafo(W).pesi)
    while k <= k_max:
        if pesi > k * P_MAX:
            errori.append((k, f'in media più di {P_MAX} istruzioni per core'))
        else:
            try:
                provati[k] = compila_k(W, k, L, tab, disposizione, esporta)
            except (ErroreCompila, ErroreCalendario, ErroreDividi) as e:
                errori.append((k, str(e)[:200]))
        k *= 2
    if not provati:
        raise ErroreCompila(f'nessun k fino a {k_max} sta: {errori}')
    k = scegli_k({k: r[2]['vcpl'] for k, r in provati.items()}, tolleranza)
    doc, prog, info = provati[k]
    if sposta:                                       # SPOSTA.md §4, F = 1: si sposta solo il k scelto
        tab = tab or ISA.leggi_tabella()
        r2 = compila_spostando(W, info['div'], L, tab, esporta)
        if r2[2]['vcpl'] < info['vcpl']:             # SPOSTA.md §4: si tiene se il VCPL scende
            if 'riparto_registri' in info:           # la divisione di partenza era già riparata
                r2[2]['riparto_registri'] = info['riparto_registri']
            doc, prog, info = r2
        else:                                        # passi tenuti solo sul minimo di Jackson: non applicati
            info['sposta'] = dict(r2[2]['sposta'], applicato=False)
    info['scartati'] = errori
    info['provati'] = {k: r[2]['vcpl'] for k, r in sorted(provati.items())}
    info['lut'] = info_lut
    return doc, prog, info
