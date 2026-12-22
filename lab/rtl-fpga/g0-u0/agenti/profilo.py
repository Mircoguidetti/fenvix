"""Conti sui profili di profilo.sh, fatti con due lunghezze (C1 < C2 cicli) per togliere l'avvio di UVM: il costo per
ciclo di una variante è (conteggio con C2 - conteggio con C1) / (C2 - C1). Per UVM 2017 e 2020, lavoro del banco per
ciclo (istruzioni, I refs) e miss della cache simulata (D1 = L1 dati, LL = L2 da 2 MiB) con il chip in Verilator
(rtl-uvm - rtl-base) e dietro il guscio (gus-uvm - gus-base). Se le istruzioni del banco sono le stesse nei due casi,
dietro il guscio il banco non fa lavoro in più: il tempo in più viene dalla memoria.
Rifatto in profilo.awk. Uso: python3 -I profilo.py CARTELLA_C1 C1 CARTELLA_C2 C2
"""
import re
import sys

VARIANTI = ('rtl-base', 'rtl-uvm17', 'rtl-uvm20', 'gus-base', 'gus-uvm17', 'gus-uvm20')


def leggi(f):
    t = open(f).read()

    def num(chiave):
        return int(re.search(chiave + r':\s+([\d,]+)', t).group(1).replace(',', ''))
    return {'ir': num('I refs'), 'd1': num('D1  misses'), 'll': num('LL misses')}


def main():
    d1, c1, d2, c2 = sys.argv[1], int(sys.argv[2]), sys.argv[3], int(sys.argv[4])
    a, b = {v: leggi(f'{d1}/{v}.log') for v in VARIANTI}, {v: leggi(f'{d2}/{v}.log') for v in VARIANTI}
    per = {v: {k: (b[v][k] - a[v][k]) / (c2 - c1) for k in ('ir', 'd1', 'll')} for v in VARIANTI}
    for v in VARIANTI:
        print(f'{v:10s} per ciclo: istruzioni {per[v]["ir"]:.0f}, miss L1d {per[v]["d1"]:.0f}, miss L2 {per[v]["ll"]:.1f}')
    for u in ('uvm17', 'uvm20'):
        for k, nome in (('ir', 'istruzioni'), ('d1', 'miss L1d'), ('ll', 'miss L2')):
            x = per[f'rtl-{u}'][k] - per['rtl-base'][k]
            y = per[f'gus-{u}'][k] - per['gus-base'][k]
            r = f' ({100 * (y - x) / x:+.2f}%)' if k == 'ir' else ''
            print(f'{u} {nome} del banco per ciclo: chip in Verilator {x:.1f}, dietro il guscio {y:.1f}{r}')


if __name__ == '__main__':
    main()
