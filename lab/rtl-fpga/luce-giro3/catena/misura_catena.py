"""Prototipo "catena di montaggio" (luce giro 3, idea L2): K test diversi nello stesso programma del motore, a turno.

Idea (lo schema di Olix: modello steso su tanti chip in fila + molte richieste in volo, così il collegamento non
ferma mai il calcolo): ogni istruzione del programma si esegue K volte di fila, una per test (K banchi di registri,
UN solo programma). Fra un'istruzione e quella che dipende da lei passano così K cicli di macchina, che coprono la
latenza della pipeline (L = 14 cicli, compila.py) e, fra le FPGA, lo scambio lento: le FPGA non aspettano mai.

Misura, con il compilatore vero (non modificato, usato da fuori): un programma a turno con K test equivale, per ogni
test, a un programma compilato con latenza L' = ceil(L / K); un ciclo del chip per K test costa K x VCPL(L') cicli di
macchina. Velocità totale (tutti i test insieme) = f / VCPL(L'); velocità di un test = f / (K x VCPL(L')).
La latenza dei salti di rete (h) non si divide per K: il conto è prudente (dà meno guadagno del vero).

Uso: /home/claude/strumenti/venv/bin/python -I misura_catena.py CHIP.fnx USCITA.json [--k 4,8,...] [--K 1,2,4,8,14]
Scrive per ogni (k, K): VCPL, istruzioni del core più carico, registri e parole di memoria usate per core (che
servono K volte: il limite vero della catena), velocità totale relativa al migliore con K = 1.
"""
import argparse
import json
import math
import os
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
F2 = os.path.join(QUI, '..', '..', 'fase2')
sys.path[:0] = [os.path.join(F2, 'compilatore'), os.path.join(F2, 'motore'), os.path.join(F2, '..', 'fase1', 'fnxir')]
import compila  # noqa: E402
import compila_fpga  # noqa: E402
import fnx  # noqa: E402
import isa as ISA  # noqa: E402
from calendario import ErroreCalendario  # noqa: E402
from dividi import ErroreDividi  # noqa: E402

L = 14


def main():
    a = argparse.ArgumentParser()
    a.add_argument('fnx')
    a.add_argument('uscita')
    a.add_argument('--k', default='4,8,16,32,64,128')
    a.add_argument('--K', default='1,2,4,7,14')
    p = a.parse_args()
    f = fnx.leggi_testo(open(p.fnx).read())
    tab = ISA.leggi_tabella()
    W = compila_fpga.prepara(f)
    righe = []
    for k in [int(x) for x in p.k.split(',')]:
        for K in [int(x) for x in p.K.split(',')]:
            Lp = math.ceil(L / K)
            t0 = time.time()
            try:
                _doc, prog, info = compila.compila(W, k=k, L=Lp, tab=tab)
            except (compila.ErroreCompila, ErroreCalendario, ErroreDividi) as e:   # k che non sta: si scrive
                righe.append({'k': k, 'K': K, 'Lp': Lp, 'errore': str(e)[:160]})
                print(f'k {k} K {K}: non sta ({str(e)[:80]})', flush=True)
                continue
            vcpl = info['vcpl']
            riga = {'k': k, 'K': K, 'Lp': Lp, 'vcpl': vcpl, 'secondi': round(time.time() - t0, 1)}
            lavoro = {c: info['istruzioni'][c] - info['nop'].get(c, 0) for c in info['istruzioni']}
            riga['op_core_max'] = max(lavoro.values())          # istruzioni vere (non NOP) del core più carico
            riga['op_tot'] = sum(lavoro.values())
            riga['parole_programma_max'] = max(info['istruzioni'].values())
            riga['registri_max'] = max(info['registri'].values()) if info['registri'] else 0
            righe.append(riga)
            print(f'k {k} K {K} L\' {Lp}: VCPL {vcpl}, op core max {riga.get("op_core_max")}', flush=True)
    ok = [r for r in righe if 'vcpl' in r]
    base = min(r['vcpl'] * r['k'] for r in ok if r['K'] == 1)   # cicli x core del miglior K = 1 (stessi core)
    for r in ok:
        # velocità totale per core = 1 / (VCPL(L') x k); relativa al miglior K = 1 per core
        r['totale_per_core_rel'] = round(base / (r['vcpl'] * r['k']), 3)
        r['un_test_rel_stesso_k'] = None
    for r in ok:
        uno = [x for x in ok if x['k'] == r['k'] and x['K'] == 1]
        if uno:
            r['totale_rel_stesso_k'] = round(uno[0]['vcpl'] / r['vcpl'], 3)
            r['un_test_rel_stesso_k'] = round(uno[0]['vcpl'] / (r['K'] * r['vcpl']), 3)
    json.dump({'fnx': os.path.basename(p.fnx), 'operazioni': len(f.nodi), 'L': L, 'righe': righe},
              open(p.uscita, 'w'), indent=1)
    print(f'scritto {p.uscita}')


if __name__ == '__main__':
    main()
