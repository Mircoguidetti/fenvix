"""Secondo modo per i valori vivi di registri_divisi.py (scritto a parte, altro metodo): per ogni registro si calcola
all'indietro, ciclo per ciclo e girando due volte intorno al Vcycle, se il registro serve ancora (una lettura più avanti
prima di una nuova scrittura visibile); poi ogni ciclo in cui serve si attribuisce alla scrittura che ha dato il valore
(l'ultima visibile, anche del Vcycle prima). In più il registro è occupato da ogni scrittura dal ciclo dopo l'emissione
all'arrivo. Conta per ciclo i registri occupati da valori della pipeline (Pv) e della rete (Nv).
Uso: python -I vivi_b.py PROG.pkl PRIMO.tsv [--core fpga:core ...] [--campione n]  (confronta con la tabella del primo)
"""
import argparse
import collections
import os
import pickle
import random
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, '..', '..', 'fase2', 'motore'))
import isa as ISA  # noqa: E402

LETTI = {'NOP': (), 'SET': (), 'LLD': ('a',), 'LST': ('a', 'b', 'c'), 'SEND': ('a',), 'XSEND': ('a',),
         'SHL': ('a',), 'SHR': ('a',), 'SRA': ('a',), 'FSHR': ('a', 'b'), 'SLICE': ('a',), 'GETC': ('a',),
         'ADDC': ('a', 'b', 'c'), 'SUBB': ('a', 'b', 'c'), 'MUX': ('a', 'b', 'c'), 'LUT': ('a', 'b', 'c', 'd')}


def main():
    a = argparse.ArgumentParser()
    a.add_argument('pkl')
    a.add_argument('primo')
    a.add_argument('--campione', type=int, default=0)
    o = a.parse_args()
    d = pickle.load(open(o.pkl, 'rb'))
    doc, prog = d['doc'], d['prog']
    tab = ISA.leggi_tabella()
    L, NX, NY, V = doc['L'], doc['NX'], doc['NY'], doc['vcpl']
    primo = {}
    for riga in open(o.primo).read().splitlines()[1:]:
        x = riga.split('\t')
        primo[(int(x[0]), int(x[1]))] = (int(x[9]), int(x[10]))
    scelti = sorted(primo)
    if o.campione:
        alti = [k for k in scelti if primo[k][0] > 900]
        random.seed(1)
        scelti = sorted(set(alti) | set(random.sample(scelti, min(o.campione, len(scelti)))))
    letture = collections.defaultdict(lambda: collections.defaultdict(list))
    scritture = collections.defaultdict(lambda: collections.defaultdict(list))   # (issue+1, visibile, chi)
    for (fp, c), parole in prog.items():
        t = 0
        for w in parole:
            nome, v = ISA.decodifica(tab, w)
            for campo in LETTI.get(nome, ('a', 'b')):
                if campo in v:
                    letture[(fp, c)][v[campo]].append(t)
            if nome == 'SEND':
                h = (v['core'] % NX - c % NX) % NX + (v['core'] // NX - c // NX) % NY
                scritture[(fp, v['core'])][v['rd']].append((t + 1, t + L + h + 1, 'N'))
            elif nome not in ('NOP', 'LST', 'XSEND'):
                scritture[(fp, c)][v['rd']].append((t + 1, t + L, 'P'))
            t += v['n'] if nome == 'NOP' else 1
    fine = collections.defaultdict(set)
    for e in doc.get('registri', {}).values():
        for y in e['padrone'] + [x for cp in e['copie'] for x in cp]:
            fine[(y[0], y[1])].add(y[2])
    for e in doc.get('uscite', {}).values():
        for y in e['parole']:
            fine[(y[0], y[1])].add(y[2])
    diversi = 0
    for fc in scelti:
        conto = {'P': [0] * (V + 1), 'N': [0] * (V + 1)}
        for r, sc in scritture[fc].items():
            vis = {}
            for (i, s, chi) in sc:
                vis[s] = chi
            letto = set(letture[fc][r])
            if r in fine[fc]:
                letto.add(V)
            serve = [False] * (V + 1)
            stato = False
            for _giro in range(2):                       # all'indietro, due volte per il giro intorno
                for t in range(V, -1, -1):
                    if t in letto:
                        stato = True
                    serve[t] = stato
                    if t in vis:                         # prima di t il valore letto da t in poi non c'è ancora
                        stato = False
            # chi ha dato il valore a ogni ciclo: l'ultima scrittura visibile (anche del Vcycle prima)
            ult = max(vis)
            chi = vis[ult]
            for t in range(V + 1):
                if t in vis:
                    chi = vis[t]
                if serve[t]:
                    conto[chi][t] += 1
            for (i, s, w) in sc:                         # in volo: dal ciclo dopo l'emissione all'arrivo
                for t in range(i, min(s, V + 1)):
                    if not serve[t]:
                        conto[w][t] += 1
        pv, nv = max(conto['P']), max(conto['N'])
        if (pv, nv) != primo[fc]:
            diversi += 1
            print(f'diverso {fc}: secondo modo Pv {pv} Nv {nv}, primo {primo[fc]}')
    print(f'core confrontati {len(scelti)}; diversi {diversi}; massimo Pv nel campione '
          f'{max(primo[k][0] for k in scelti)}')


if __name__ == '__main__':
    sys.exit(main())
