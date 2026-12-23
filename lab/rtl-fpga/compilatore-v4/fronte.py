"""Dal FNX-IR a un FNX-W per FPGA (PIANO §3.2 e §3.3): gli stessi passi, con le stesse funzioni e nello stesso ordine, di
`fase2/compilatore/compila_fpga.py` fino alle LUT; poi le parole che nessuno legge.

prepara(f, F, ...) -> Fronte. Per ogni FPGA: il programma `W` (dopo le LUT), `esporta` {parola di stato: casella},
`arrivi` {valore di W: (registro, numero della parola)} delle sole parole che hanno un posto. Il numero della parola è quello del registro del
chip e non cambia mai, anche se le altre parole dello stesso registro non viaggiano.
"""
import collections
import json
import os
import pickle

import percorsi  # noqa: F401
import anticipa as ANT
import bilancia
import catene_mux
import compila_fpga as CF
import dividi_fpga as DF
import legalizza
import lut as LUT
import processi as PR
from legalizza import CAMPI_REG


class ErroreFronte(Exception):
    pass


class Fpga:
    """una FPGA: `W` è quello delle LUT, mai cambiato (il controllo a parte parte da lui)."""

    def __init__(self, p, W, esterni):
        self.p, self.W, self.esterni = p, W, esterni
        self.esporta, self.arrivi, self.non_lette = {}, {}, []


class Fronte:
    def __init__(self):
        self.F, self.fpga, self.stati, self.divisione, self.pezzi, self.info = 1, [], {}, None, [], {}
        self.chip = None                                                   # il FNX-IR che si divide: con i registri delle letture anticipate


def salva_divisione(d, nome):
    with open(nome, 'w', encoding='utf-8') as h:
        json.dump({'impronta': d.impronta, 'F': d.F, 'blocco_pozzo': [[t, i, b] for (t, i), b in d.blocco_pozzo.items()]}, h)


def divisione_da_file(nome, F):
    """-> funzione g -> DivisioneFpga. La divisione vale solo per il FNX-IR su cui è fatta (impronta)."""
    with open(nome, encoding='utf-8') as h:
        x = json.load(h)
    if x['F'] != F:
        raise ErroreFronte(f'{nome}: divisione per {x["F"]} FPGA, qui sono {F}')

    def divisione(g):
        if x['impronta'] != DF.impronta(g):
            raise ErroreFronte(f'{nome}: divisione fatta su un altro FNX-IR (impronta diversa)')
        return DF.dividi_fpga(g, F, fissa={(t, i): b for t, i, b in x['blocco_pozzo']})
    return divisione


def _parole_scritte(W):
    """un FNX-W per FPGA (o per tutto il chip, con F = 1) dopo legalizzazione, bilanciamento e LUT."""
    return LUT.fondi(bilancia.bilancia(legalizza.legalizza(W))[0])[0]


def _una(argomenti):
    p, h, nome = argomenti
    W = _parole_scritte(h)
    if nome is None:
        return W
    with open(nome, 'wb') as fh:
        pickle.dump(W, fh, protocol=4)
    return None


def valori_letti(W):
    """i valori che qualcuno usa: operandi, `next` delle parole di stato, uscite."""
    letti = {d[c] for d in W.istr if d['nome'] != 'SET' for c in CAMPI_REG if c in d}
    letti |= {n for s in W.stato.values() for n in s['next']}
    return letti | {x for _n, _w, xs in W.uscite for x in xs}


def prepara(f, F, divisione=None, alfa=1.0, tieni_parole=False, cartella=None, processi=1, detto=lambda *_: None):
    """divisione: funzione g -> DivisioneFpga (come `compila_fpga(divisione=...)`), o None: la fa `dividi_fpga`.
    cartella: con F > 1 e processi > 1 i pezzi si legalizzano in processi separati, passando di lì."""
    r = Fronte()
    r.F = F
    f, r.info['catene'] = catene_mux.catene_mux(f)
    if F == 1:
        r.pezzi, r.chip = [f], f
        r.stati = {x['nome']: (x['larghezza'], x['init'], 0) for x in f.regs.values()}
        r.fpga = [Fpga(0, _parole_scritte(f), [])]
        r.info.update(lette=0, non_lette=0, caselle=[0])
        return r
    nomi_x = [n for _i, n, _w in f.ingressi if n.startswith(CF.COPIA)]
    if nomi_x:
        raise ErroreFronte(f'ingressi del chip con il prefisso {CF.COPIA!r}, riservato alle copie fra FPGA: {nomi_x[:3]}')
    g, letture = ANT.anticipa(f)
    d = divisione(g) if divisione else DF.dividi_fpga(g, F, alfa=alfa)
    if d.F != F or d.impronta != DF.impronta(g):
        raise ErroreFronte('la divisione data non è di questo FNX-IR o ha un altro numero di FPGA')
    r.divisione = d                                                        # quella da salvare: sul FNX-IR con tutte le letture anticipate
    nome_d = {n: i for i, n in letture.items()}
    id_d = {x['nome']: i for i, x in g.regs.items()}
    tagliate = [nome_d[n] for n in nome_d if any(id_d[n] in d.letti[p] for p in range(F) if p != d.fpga_reg[id_d[n]])]
    g, letture = ANT.anticipa(f, solo=tagliate)
    d = DF.dividi_fpga(g, F, alfa=alfa, fissa=d.blocco_pozzo)
    pezzi, r.chip = [CF.pezzo(g, d, p) for p in range(F)], g
    r.stati = {x['nome']: (x['larghezza'], x['init'], d.fpga_reg[i]) for i, x in g.regs.items()}
    r.pezzi = [h if (h.nodi or h.regs or h.mems or h.uscite or h.ingressi) else None for h, _e in pezzi]
    r.info.update(km1_fpga=d.km1, metodo=d.metodo, letture_anticipate=len(letture), operazioni_fpga=[len(x) for x in d.ops])
    detto(f'divise le FPGA: km1 {d.km1}, operazioni {r.info["operazioni_fpga"]}')
    vive = [p for p in range(F) if r.pezzi[p] is not None]
    if cartella and processi > 1:
        nomi = {p: os.path.join(cartella, f'w{p}.pkl') for p in vive}
        for _x, _r in PR.in_processi(_una, [(p, r.pezzi[p], nomi[p]) for p in vive], processi, lambda x: f'legalizzazione della FPGA {x[0]}'):
            pass
        Ws = {}
        for p in vive:
            with open(nomi[p], 'rb') as fh:
                Ws[p] = pickle.load(fh)
            os.remove(nomi[p])
    else:
        Ws = {p: _parole_scritte(r.pezzi[p]) for p in vive}
    r.fpga = [Fpga(p, Ws[p], pezzi[p][1]) if p in Ws else None for p in range(F)]
    _caselle(r, g, tieni_parole)
    return r


def _caselle(r, g, tieni_parole):
    """chi legge che cosa, dopo le LUT di TUTTE le FPGA; poi una casella per ogni parola che serve ad almeno una FPGA."""
    chieste, lette, non_lette = collections.defaultdict(set), 0, 0
    for q in r.fpga:
        if q is None:
            continue
        usati = valori_letti(q.W)
        for i in q.W.ingressi.values():
            if not i['nome'].startswith(CF.COPIA):
                continue
            rn = i['nome'][len(CF.COPIA):]
            for j, y in enumerate(i['parole']):
                if y in usati:
                    lette += 1
                else:
                    non_lette += 1
                    q.non_lette.append((rn, j))
                if y in usati or tieni_parole:
                    q.arrivi[y] = (rn, j)
                    chieste[rn].add(j)
    casella = [dict() for _ in range(r.F)]
    for x in g.regs.values():                                               # stesso ordine di compila_fpga
        rn = x['nome']
        o = r.stati[rn][2]
        for j in sorted(chieste.get(rn, ())):
            casella[o][(rn, j)] = len(casella[o])
    if max(len(c) for c in casella) > 0x10000:
        raise ErroreFronte('più di 65.536 caselle in una FPGA')
    for q in r.fpga:
        if q is not None:
            q.esporta = {x: casella[q.p][(s['nome'], j)] for s in q.W.stato.values() for j, x in enumerate(s['parole'])
                         if (s['nome'], j) in casella[q.p]}
            if len(q.esporta) != len(casella[q.p]):
                raise ErroreFronte(f'FPGA {q.p}: parole da mandare senza un padrone')
    r.info.update(lette=lette, non_lette=non_lette, caselle=[len(c) for c in casella])
