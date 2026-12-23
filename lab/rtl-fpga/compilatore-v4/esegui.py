"""Esegue un programma sul modello C++ dell'ISA v2 (`fase3/modello/veloce.py`) e lo confronta con l'interprete del FNX-IR a ogni ciclo: uscite,
registri e memorie per nome. Scrive quanti ne confronta e quanti cambiano: se non cambia niente la prova non vale e si ferma. Le uscite possono
anche non cambiare mai (dal reset, in pochi cicli): il numero è scritto, e lì il confronto delle uscite non prova niente.

Uso: python esegui.py CHIP.fnx NOME --cicli N [--reset 20] [--a-caso SEME [--ogni K]] [--pico FIRMWARE]
     python esegui.py --cartella NOME.lavoro --fpga P --candidato FILE --cicli N --a-caso SEME     (una FPGA da sola: PIANO P8)
CHIP.fnx è il chip compilato: se lo stato morto è stato tolto si confronta quello che resta (`--tolti NOME.tolti.txt` controlla i nomi).
--a-caso: ingressi a caso, e registri a caso all'inizio e ogni K cicli (0: solo all'inizio), uguali nel modello e nell'interprete. Il chip è
NOME.lavoro/chip.fnx: con più FPGA ha un registro per ogni lettura di memoria anticipata, e a caso va messo anche quello.
"""
import argparse
import json
import os
import pickle
import random
import sys
import time

import percorsi  # noqa: F401
import documento
import fnx
import interprete
import modello_rif
import veloce

PICO = {'testo': 'ok\n', 'fine': 3331305460, 'cicli': 621533}              # fase 1 (RIPORTATO da fase3/programmi/prova_v2.py)


class Diverso(Exception):
    pass


def scrivi_registro(m, p, nome, v):
    """un valore in tutti i posti di un registro: padrone e copie (anche nelle altre FPGA)."""
    d = p.registri[nome]
    for posti in [d['padrone']] + d['copie']:
        for j, (f, c, r) in enumerate(posti):
            i = m.indice[(f, c)]
            m.so.fnxm_scrivi_v(m.h, i, r, (v >> (16 * j)) & 0xFFFF)
            m.so.fnxm_scrivi_c(m.h, i, r, 0)


def confronta(f, p, cicli, ingressi, a_caso=None, ogni=0, osserva=None, tolti=()):
    """f: FNX-IR; p: Programma; ingressi(ciclo) -> valori. -> dict con quanti registri, memorie e uscite confrontati e cambiati."""
    m, rif = veloce.Macchina(p), interprete.Interprete(f)
    nomi_r = {d['nome']: i for i, d in f.regs.items()}
    anticipati = {n for n in p.registri if n not in nomi_r}
    mancano = [n for n in list(nomi_r) + [d['nome'] for d in f.mems.values()] if n not in p.registri and n not in p.memorie and n not in set(tolti)]
    if mancano:
        raise Diverso(f'nel chip ma non nel programma: {len(mancano)}, per esempio {mancano[:3]}')
    if a_caso and anticipati:
        raise Diverso('registri a caso: il chip deve avere anche i registri delle letture anticipate (NOME.lavoro/chip.fnx)')
    a_caso_su = [n for n in nomi_r if n in p.registri] if a_caso else []
    visti, cambiati, prima, uscite = set(), set(), {}, {}
    t_m = 0.0
    for c in range(cicli):
        if a_caso_su and (c == 0 or (ogni and c % ogni == 0)):
            for n in a_caso_su:
                v = a_caso.getrandbits(p.registri[n]['w'])
                scrivi_registro(m, p, n, v)
                rif.R[nomi_r[n]] = v
                prima[n] = v                                                  # messo dalla prova: non conta come cambiato
        val = ingressi(c)
        t = time.time()
        m.scrivi_ingressi(val)
        s = m.vcycle()
        t_m += time.time() - t
        rif.imposta(val)
        att = rif.valuta()
        rif.fronte()
        if s['uscite'] != att:
            raise Diverso(f'ciclo {c}: uscite diverse: {[n for n in att if s["uscite"].get(n) != att[n]][:5]}')
        for n, v in att.items():
            uscite.setdefault(n, set()).add(v)
        diversi = []
        stato = rif.stato()
        stato.update({n: rif.R[i] for n, i in nomi_r.items()})                # anche i registri interni
        for n, v in stato.items():
            z = s['registri'].get(n, s['memorie'].get(n))
            if z is None:
                continue                                                      # tolto: controllato all'inizio
            if z != v:
                diversi.append(n)
            visti.add(n)
            if n in prima and prima[n] != v:
                cambiati.add(n)
            prima[n] = v
        if diversi:
            raise Diverso(f'ciclo {c}: {len(diversi)} valori diversi, per esempio {diversi[:5]}')
        if osserva and osserva(c, s['uscite']):
            break
    if not cambiati:
        raise Diverso('in tutta la corsa non cambia niente: la prova non vale')
    mem = set(p.memorie)
    return {'cicli': c + 1, 'registri': len(visti - mem), 'registri_cambiati': len(cambiati - mem), 'memorie': len(visti & mem),
            'memorie_cambiate': len(cambiati & mem), 'uscite': len(uscite), 'uscite_cambiate': sum(len(v) > 1 for v in uscite.values()),
            'anticipati': len(anticipati), 'vcycle_al_secondo': round((c + 1) / max(t_m, 1e-9), 1)}


def main():
    a = argparse.ArgumentParser()
    a.add_argument('fnx', nargs='?')
    a.add_argument('nome', nargs='?')
    a.add_argument('--cicli', type=int, default=300)
    a.add_argument('--reset', type=int, default=20)
    a.add_argument('--a-caso', type=int)
    a.add_argument('--ogni', type=int, default=0)
    a.add_argument('--tolti')
    a.add_argument('--pico')
    a.add_argument('--cartella')
    a.add_argument('--fpga', type=int)
    a.add_argument('--candidato')
    x = a.parse_args()
    t0 = time.time()
    if x.cartella:
        with open(os.path.join(x.cartella, 'stati.json'), encoding='utf-8') as h:
            stati = json.load(h)
        with open(os.path.join(x.cartella, x.candidato), 'rb') as h:
            q = pickle.load(h)['parte']
        p = modello_rif.Programma(*documento.da_sola(q, stati))
        x.fnx = os.path.join(x.cartella, f'pezzo{x.fpga}.fnx')
        del q
    else:
        p = modello_rif.Programma.da_file(x.nome)
    with open(x.fnx, encoding='utf-8') as h:
        f = fnx.leggi_testo(h.read())
    tolti = open(x.tolti, encoding='utf-8').read().split('\n') if x.tolti else ()
    print(f'letti programma e chip: {time.time() - t0:.0f} s; VCPL {p.vcpl}, F {p.F}, core {len(p.core)}', flush=True)
    osserva, r = None, None
    if x.pico:
        from banco_pico import BancoPico
        with open(x.pico, 'rb') as h:
            banco = BancoPico(h.read())
        ingressi = banco.ingressi

        def osserva(c, uscite):
            banco.osserva(c, uscite)
            return banco.finito
    elif x.a_caso is not None:
        r = random.Random(x.a_caso)
        ingressi = lambda _c: {n: r.getrandbits(d['w']) for n, d in p.ingressi.items()}
    else:
        ingressi = lambda c: {n: int(n == 'reset' and c < x.reset) for n in p.ingressi}
    try:
        e = confronta(f, p, x.cicli, ingressi, r, x.ogni, osserva, tolti)
    except Diverso as e:
        sys.exit(f'DIVERSO: {e}')
    if x.pico:
        print('firmware:', repr(banco.testo), banco.fine, e['cicli'], flush=True)
        if (banco.testo, banco.fine, e['cicli']) != (PICO['testo'], PICO['fine'], PICO['cicli']):
            sys.exit(f'DIVERSO: il firmware doveva finire con {PICO}')
    print(f'UGUALE all\'interprete a ogni ciclo: {e}; {time.time() - t0:.0f} s', flush=True)


if __name__ == '__main__':
    main()
