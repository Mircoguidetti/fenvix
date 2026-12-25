"""Stima grossa dei tempi, dalla rete che fa Yosys: il percorso peggiore fra i registri di un pezzo, o di ogni classe della regola nella
CL intera. Serve a trovare gratis le catene di logica troppo lunghe prima di pagare Vivado: il metro è il core di oggi.
`larghi` cerca l'altro difetto, che qui i tempi non mostrano: un registro solo collegato a tutti i core, che sono sparsi su tutto il chip.

I tempi sono STIMATI (nanosecondi): LUT 0,10 più `filo` a ogni salto; BRAM 1,02 dal clock ai dati (DS923, tabella 33); DSP 1,75. Per una URAM
senza registro d'uscita DS923 non dà quel tempo ma solo il clock massimo, 500 MHz a -2 e 0,85 V (tabella 34, FMAX_NOPIPELINE): quindi 2,0 al più.
Gli altri numeri qui sotto. Il filo vero lo sa solo Vivado: si guarda con più valori (FILI). I MHz valgono solo per confrontare i pezzi fra loro.
"""
import json
import re

FILI, ARRIVO = (0.20, 0.30, 0.40), 0.05
REGISTRI, MEM_LUT = re.compile(r'FD\w+|RAMB\w+|SRL\w+|URAM288\w*'), re.compile(r'RAM(32|64|128|256|512)\w+')
URAM_NS = 2.0
CLOCK = {'C', 'CLK', 'CLKARDCLK', 'CLKBWRCLK', 'WCLK'}


def _uscita(t):                                                 # dal clock all'uscita
    return URAM_NS if t.startswith('URAM') else 1.02 if t.startswith('RAMB') else 0.60 if t.startswith('SRL') else 0.08


def _logica(t):                                                 # da un ingresso all'uscita
    return 1.75 if t.startswith('DSP') else 0.06 if t.startswith('CARRY') else 0.05 if t.startswith('MUXF') else 0.10


def rete(file, modulo):
    """(parte, viene, arrivi): filo -> (ns dal clock, registro); filo -> [(ingresso, ns senza filo, livelli)]; [(filo, registro d'arrivo)].
    Un registro è (nome della cella, nomi dei suoi fili d'uscita, dal più corto, file da cui viene)."""
    m = json.load(open(file))['modules'][modulo]
    nomi = {}
    for n, x in m['netnames'].items():
        if n[0] != '$':
            for i, b in enumerate(x['bits']):
                if isinstance(b, int):
                    nomi.setdefault(b, []).append((n.count('.'), len(n), f'{n}[{i}]'))
    parte, viene, arrivi = {}, {}, []
    for cella, c in m['cells'].items():
        t, verso = c['type'], c['port_directions']
        fili = lambda d: [(p, b) for p, bs in c['connections'].items() if verso[p] == d and p not in CLOCK for b in bs if isinstance(b, int)]
        entra, esce = fili('input'), fili('output')
        if t in ('BUFG', 'IBUF', 'OBUF') or not esce:
            continue
        chi = (cella, tuple(n for *_, n in sorted(k for _p, b in esce for k in nomi.get(b, ()))),
               c['attributes'].get('src', '').split(':')[0])
        if REGISTRI.fullmatch(t):
            parte.update((b, (_uscita(t), chi)) for _p, b in esce)
            arrivi += [(b, chi) for _p, b in entra]
        elif MEM_LUT.match(t):                                  # si scrive al clock, si legge come una LUT; la partenza dal contenuto non si conta: provata, non cambia i peggiori
            dati = lambda p: p.startswith('D') or p == 'WE'
            arrivi += [(b, chi) for p, b in entra if dati(p)]
            viene.update((b, [(x, .10, 1) for p, x in entra if not dati(p)]) for _p, b in esce)
        else:
            catena = lambda p: p == 'CI' and t.startswith('CARRY')
            viene.update((b, [(x, .02, 0) if catena(p) else (x, _logica(t), 1) for p, x in entra]) for _p, b in esce)
    return parte, viene, arrivi


def ingressi(file, modulo):
    """{filo: nome} degli ingressi del modulo, tranne il clock: il filo dopo l'IBUF che synth_xilinx mette su ognuno."""
    m = json.load(open(file))['modules'][modulo]
    dopo = {c['connections']['I'][0]: c['connections']['O'][0] for c in m['cells'].values() if c['type'] == 'IBUF'}
    return {dopo.get(b, b): n for n, p in m['ports'].items() if p['direction'] == 'input' and n != 'clk' for b in p['bits'] if isinstance(b, int)}


def detto(chi):
    cella, nomi, _file = chi
    return nomi[0] if nomi else cella


def pezzo_di(r, registri, atteso, tabella):
    """la funzione che dice in che pezzo sta un registro della rete, dall'elenco dei registri di prova_rapporti.py. Yosys tiene un nome solo
    per filo: a volte è quello del filo a cui il registro è collegato, in un modulo più in alto o più in basso. Un registro che Yosys ha
    spostato e lasciato senza nome sta nel pezzo da cui arrivano tutti i suoi ingressi, se è uno solo; se no è "altro", come in rapporti.tcl."""
    parte, viene, arrivi = r
    entra = {}
    for b, a in arrivi:
        entra.setdefault(a, []).append(b)
    veri, moduli, per_nome = {}, {}, {}
    for n, modulo, s in registri:
        campo = '.' in n.rpartition('/')[2]                     # campo di una struct, o segnale dentro un generate
        n = re.sub(r'\[\d+:\d+\]$', '', n.replace('/', '.'))
        veri[n], moduli[n.rpartition('.')[0]] = (modulo, s), modulo
        if not campo:
            per_nome.setdefault(n.rpartition('.')[2], []).append(n)
    costante = lambda modulo: tabella[modulo] if isinstance(tabella.get(modulo), str) else None
    memoria = {}
    alias = {'.o_stato': '.stato', '.c_rd': '.h_rd', 'u_m.m_rd': 'u_m.u_m4.h_rd'}      # fili che Yosys preferisce al nome del registro

    def cerca(chi):
        cella, nomi, file = chi
        puliti = [(re.sub(r'(\[\d+\])+$', '', re.sub('|'.join(map(re.escape, alias)), lambda x: alias[x[0]], n)), n) for n in nomi]
        for x, n in [(cella, cella), *puliti]:                  # il suo nome vero; di una memoria, "m.0.3" o "m.0"
            while x:
                if x in veri:
                    i = re.match(r'\[(\d+)\]\[', n[len(x):])
                    return atteso(*veri[x], int(i[1]) if i else None)
                x = x.rpartition('.')[0]
        for x, _n in puliti:                                    # un registro con lo stesso nome più in basso o più in alto
            dove, _, s = x.rpartition('.')
            for vale in (lambda v: v.startswith(dove + '.' if dove else ''), lambda v: dove.startswith(v.rpartition('.')[0])):
                p = {atteso(*veri[v]) for v in per_nome.get(s, ()) if vale(v)}
                if len(p) == 1:
                    return p.pop()
        if (p := costante(file.removesuffix('.sv'))):
            return p
        for x, _n in puliti:
            if (p := costante(moduli.get(x.rpartition('.')[0]))):
                return p
        if nomi:
            return 'altro'
        pila, visti, da = list(entra.get(chi, ())), set(), set()
        while pila:
            b = pila.pop()
            if b not in visti:
                visti.add(b)
                if b in parte and (parte[b][1][1] or parte[b][1][0][0] != '$'):
                    da.add(pezzo(parte[b][1]))
                pila += [i for i, *_ in viene.get(b, ())]
        da -= {'ponte'} if len(da) > 1 else set()
        return da.pop() if len(da) == 1 else 'altro'

    def pezzo(chi):
        if chi not in memoria:
            memoria[chi] = cerca(chi)
        return memoria[chi]
    pezzo.visti = memoria
    return pezzo


def peggiori(r, filo, gruppo=lambda chi: '', classe=lambda da, a: ''):
    """{classe: (ns, livelli, da, a)}: il percorso peggiore di ogni classe, che si decide dai gruppi di partenza e di arrivo."""
    parte, viene, arrivi = r
    quando = {b: {gruppo(chi): (ns, 0, chi)} for b, (ns, chi) in parte.items()}       # filo -> {gruppo di partenza: il più lento}
    pila = []
    for b, _a in arrivi:
        pila.append(b)
        while pila:
            x = pila[-1]
            if x in quando:
                pila.pop()
                continue
            manca = [i for i, *_ in viene.get(x, ()) if i not in quando]
            if manca:
                pila += manca
                continue
            q = {}                                              # vuoto: un ingresso del pezzo, senza registro prima, non conta
            for i, ns, liv in viene.get(x, ()):
                for g, (n0, l0, chi) in quando[i].items():
                    n1 = n0 + ns + (filo if liv else 0)
                    if g not in q or n1 > q[g][0]:
                        q[g] = (n1, l0 + liv, chi)
            quando[x] = q
            pila.pop()
    out = {}
    for b, a in arrivi:
        ga = gruppo(a)
        for g, (ns, liv, da) in quando[b].items():
            c, ns = classe(g, ga), ns + filo + ARRIVO
            if c not in out or ns > out[c][0]:
                out[c] = (ns, liv, detto(da), detto(a))
    return out


def larghi(r, core, copia, tutti, fuori):
    """(andata, ritorno, (livelli, da), senza_nome, ingressi): i registri che senza un altro registro in mezzo arrivano dentro tutti i core; quelli che
    dipendono da tutti i core; la strada con più livelli verso le copie dei segnali, che ogni core ha apposta per tenere corto quel filo;
    quanti registri non si sa dove stanno; gli ingressi (`fuori`, {filo: nome}: dietro c'è un registro del top) che arrivano a tutti i core o
    alle loro copie. `core(chi)`: il core in cui sta un registro, o None; `copia(chi)`: è una di quelle copie."""
    parte, viene, arrivi = r
    ordine, visti = [], set()                                   # ogni filo dopo quelli da cui dipende
    for b, _a in arrivi:
        pila = [b]
        while pila:
            x = pila[-1]
            if x in visti:
                pila.pop()
                continue
            manca = [i for i, *_ in viene.get(x, ()) if i not in visti]
            if manca:
                pila += manca
            else:
                visti.add(x)
                ordine.append(x)
                pila.pop()
    va, vc, da, liv = {}, {}, {b: {core(chi)} - {None} for b, (_ns, chi) in parte.items()}, {}
    for b, a in arrivi:
        if core(a) is not None:
            vc.setdefault(b, set()).add(core(a))
        if copia(a):
            liv[b] = 0
        elif core(a) is not None:
            va.setdefault(b, set()).add(core(a))
    for b in reversed(ordine):
        for i, _ns, n in viene.get(b, ()):
            for v in (va, vc):
                if b in v:
                    v.setdefault(i, set()).update(v[b])
            if b in liv:
                liv[i] = max(liv.get(i, 0), liv[b] + n)
    for b in ordine:
        da.setdefault(b, set()).update(*(da.get(i, ()) for i, *_ in viene.get(b, ())))
    corto = lambda chi: re.sub(r'(\[\d+\])+$', '', detto(chi))
    andata = {corto(chi) for b, (_ns, chi) in parte.items() if va.get(b, set()) >= tutti}
    ritorno = {corto(a) for b, a in arrivi if da[b] >= tutti}
    senza = {chi for _ns, chi in parte.values() if not chi[1] and chi[0][0] == '$'}
    lunga = max((n, corto(parte[b][1])) for b, n in liv.items() if b in parte)
    usati = {i for x in viene.values() for i, *_ in x} | {b for b, _a in arrivi}
    assert len(usati & set(fuori)) > len(fuori) / 2, f'solo {len(usati & set(fuori))} ingressi su {len(fuori)} si trovano nella rete'
    entra = {n for b, n in fuori.items() if vc.get(b, set()) >= tutti}
    return sorted(andata), sorted(ritorno), lunga, len(senza), sorted(entra)
