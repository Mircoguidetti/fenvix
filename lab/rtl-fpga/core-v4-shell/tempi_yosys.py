"""Stima grossa dei tempi di un pezzo, dalla rete che fa Yosys: il percorso peggiore fra i suoi registri. Serve a trovare gratis le
catene di logica troppo lunghe prima di pagare Vivado: il metro è la ALU, che nel core di oggi e in quello v4 è la stessa.

I tempi sono STIMATI (nanosecondi): LUT 0,10 più 0,20 di filo a ogni salto; BRAM 1,02 dal clock ai dati (DS923); DSP 1,75; gli altri
numeri qui sotto. Non contano i fili lunghi, né i percorsi che entrano da un altro pezzo: quelli si vedono nella CL intera 2 x 2. I MHz valgono solo per confrontare i pezzi fra loro.
"""
import json
import re

FILO, ARRIVO = 0.20, 0.05
REGISTRI, MEM_LUT = re.compile(r'FD\w+|RAMB\w+|SRL\w+'), re.compile(r'RAM(32|64|128|256|512)\w+')
CLOCK = {'C', 'CLK', 'CLKARDCLK', 'CLKBWRCLK', 'WCLK'}


def _uscita(t):                                                 # dal clock all'uscita
    return 1.02 if t.startswith('RAMB') else 0.60 if t.startswith('SRL') else 0.08


def _logica(t):                                                 # da un ingresso all'uscita
    return 1.75 if t.startswith('DSP') else 0.06 if t.startswith('CARRY') else 0.05 if t.startswith('MUXF') else 0.10


def peggiore(file, modulo):
    """(ns, livelli, registro di partenza, registro d'arrivo); None se nel pezzo nessun percorso va da un registro a un altro."""
    m = json.load(open(file))['modules'][modulo]
    nomi = {}
    for n, x in m['netnames'].items():                          # di ogni filo il nome più corto e più in alto
        if n[0] != '$':
            for i, b in enumerate(x['bits']):
                k = (n.count('.'), len(n), n, i)
                if isinstance(b, int) and (b not in nomi or k < nomi[b]):
                    nomi[b] = k
    nome = lambda b: f'{nomi[b][2]}[{nomi[b][3]}]' if b in nomi else '?'
    parte, viene, arrivi = {}, {}, []
    for cella, c in m['cells'].items():
        t, verso = c['type'], c['port_directions']
        fili = lambda d: [(p, b) for p, bs in c['connections'].items() if verso[p] == d and p not in CLOCK for b in bs if isinstance(b, int)]
        entra, esce = fili('input'), fili('output')
        if t in ('BUFG', 'IBUF', 'OBUF') or not esce:
            continue
        chi = next((nome(b) for _p, b in esce if b in nomi), f'{t} senza nome ({c["attributes"].get("src", cella).split("|")[0]})')
        if REGISTRI.fullmatch(t):
            parte.update((b, _uscita(t)) for _p, b in esce)
            arrivi += [(b, chi) for _p, b in entra]
        elif MEM_LUT.match(t):                                  # si scrive al clock, si legge come una LUT
            dati = lambda p: p.startswith('D') or p == 'WE'
            arrivi += [(b, chi) for p, b in entra if dati(p)]
            viene.update((b, [(x, FILO + .10, 1) for p, x in entra if not dati(p)]) for _p, b in esce)
        else:
            catena = lambda p: p == 'CI' and t.startswith('CARRY')
            viene.update((b, [(x, .02, 0) if catena(p) else (x, FILO + _logica(t), 1) for p, x in entra]) for _p, b in esce)
    quando = {b: (ns, 0, b) for b, ns in parte.items()}         # filo -> (ns, livelli, da dove)

    def calcola(b):
        pila, aperti = [b], set()
        while pila:
            x = pila[-1]
            manca = [i for i, *_ in viene.get(x, []) if i not in quando]
            if x in quando:
                pila.pop()
            elif manca and x not in aperti:
                aperti.add(x)
                pila += manca
            else:                                               # un ingresso del pezzo, senza registro prima, non conta: -99
                quando[x] = max(((quando[i][0] + ns, quando[i][1] + liv, quando[i][2]) for i, ns, liv in viene.get(x, []) if i in quando),
                                default=(-99, 0, x))
                pila.pop()
        return quando[b]
    ns, liv, da, a = max((*calcola(b), a) for b, a in arrivi)
    return (ns + FILO + ARRIVO, liv, nome(da), a) if ns > 0 else None
