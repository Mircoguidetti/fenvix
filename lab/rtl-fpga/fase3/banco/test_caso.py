"""Prove a caso del core RTL contro il modello v2 (fase 3, P4; PROGETTO-fase3.md §3).

Per ogni L (6, 8, 14): programmi validi e densi da `genera.py` su tori diversi (da 1 a 64 core, anche 2 FPGA con gli
XSEND fra loro; memorie da 64 a 32.768 parole; un core solo con VCPL 4.000 per i programmi lunghi), ognuno per
`--vcycle` Vcycle con ingressi a caso, confronto ciclo per ciclo e stato intero a ogni Vcycle (anche con la porta
dell'host). Si continua finché ogni voce della copertura è almeno 1.000 per quel L, e ogni voce dei campi larghi
almeno la sua soglia (genera.Copertura.LARGHE).

Uso: python test_caso.py [--L 6 8 14] [--seme 1] [--vcycle 3] [--massimo 600]
"""
import argparse
import os
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import genera  # noqa: E402
import rtl  # noqa: E402

# NX, NY, F, W (None: quello di --W), VCPL (None: a caso, da 4 L a 6 L + 120)
TORI = [(1, 1, 1, None, None), (2, 1, 1, None, None), (1, 3, 1, None, None), (3, 2, 1, None, None),
        (2, 2, 2, None, None), (4, 4, 1, None, None), (3, 3, 1, None, None), (4, 2, 1, None, None),
        (1, 2, 2, None, None),
        (2, 2, 1, 32768, None),        # base e indirizzi su tutti i 15 bit
        (8, 8, 1, 64, None),           # 64 core: core d'arrivo su 6 bit
        (1, 1, 1, 32768, 4000)]        # programmi di più di 2.048 parole, NOP lunghi, caselle oltre 4.096


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--L', type=int, nargs='+', default=[6, 8, 14])
    a.add_argument('--seme', type=int, default=1)
    a.add_argument('--vcycle', type=int, default=3)
    a.add_argument('--massimo', type=int, default=600, help='programmi al più per ogni L')
    a.add_argument('--W', type=int, default=64)
    a = a.parse_args()
    esito = 0
    for L in a.L:
        cop = genera.Copertura()
        t0 = time.time()
        n = vc = 0
        tori = set()
        while cop.mancano() and n < a.massimo:
            NX, NY, F, W, V = TORI[n % len(TORI)]
            g = genera.Generatore(a.seme * 100000 + L * 1000 + n, NX, NY, L, W=W or a.W, F=F, vcpl=V)
            p = g.programma()
            m = rtl.Macchina(p)
            for k in range(a.vcycle):
                m.scrivi_ingressi(g.valori_ingressi())
                try:
                    m.vcycle()
                except rtl.DifferenzaRTL as e:
                    print(f'L {L} programma {n} (NX {NX} NY {NY} F {F}, seme {a.seme * 100000 + L * 1000 + n}) '
                          f'Vcycle {k}: DIFFERENZA: {e}', flush=True)
                    return 1
                vc += 1
            cop.update(g.ultima)
            tori.add((NX, NY, F, W or a.W, V))
            n += 1
        manca = cop.mancano()
        print(f'L {L}: {n} programmi, {vc} Vcycle confrontati, tori {sorted(tori)}, {time.time() - t0:.0f} s; '
              f'copertura (soglia {cop.SOGLIA}): ' + ', '.join(f'{v} {cop[v]}' for v in cop.VOCI) +
              '; campi larghi: ' + ', '.join(f'{v} {cop[v]} (soglia {s})' for v, s in cop.LARGHE.items()) +
              '; LST: ' + ', '.join(f'{v} {cop[v]}' for v in ('LST che scrive', 'LST che non scrive',
                                                               'LST con predicato qualsiasi')), flush=True)
        if manca:
            print(f'L {L}: SOTTO SOGLIA: {manca}', flush=True)
            esito = 1
    print('test_caso: ' + ('tutto uguale e copertura sopra soglia' if esito == 0 else 'NON PASSATO'))
    return esito


if __name__ == '__main__':
    sys.exit(main())
