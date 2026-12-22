"""A2, passo 5: dalle uscite di a2/misura.py all'ingresso di a2/verdetto.py (docs/rtl-fpga/fase3a/a2/PIANO-A2.md,
sez. 4 passo 5). Per ogni compilazione: t_x `lo` e `hi` del modo PCIM diretto da conto/otto.py --matrice (la corsa
f2.6xlarge del 21/12 e la taratura), VCPL con lo spostamento dal file di misura. Una riga per compilazione:
    CIRCUITO K DIVISIONE ID VCPL TX_LEGGERO_NS TX_PESANTE_NS
Si ferma (uscita 2) se manca una delle 22 compilazioni o se otto.py non dà la riga TX_NS.
Uso: python3 -I righe.py CARTELLA_MISURE > ingresso.txt
"""
import os
import subprocess
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
OTTO = os.path.join(QUI, '..', 'conto', 'otto.py')
CORSA = os.path.join(QUI, '..', 'risultati', 'corsa-21-12.txt')
TARATURA = os.path.join(QUI, '..', 'risultati', 'taratura.txt')
CORSE = [('oggi', 'a', 'a0'), ('oggi', 'a', 'a1'), ('oggi', 'a', 'a2'), ('oggi', 'b', 's2'), ('oggi', 'b', 's3'),
         ('A2', 'a', 'a0'), ('A2', 'a', 'a1'), ('A2', 'a', 'a2'), ('A2', 'b', 's1'), ('A2', 'b', 's2'), ('A2', 'b', 's3')]


def ferma(msg):
    print(f'RIGHE SI FERMA: {msg}', file=sys.stderr)
    sys.exit(2)


def main():
    if len(sys.argv) != 2:
        print(__doc__)
        sys.exit(2)
    print('# CIRCUITO K DIVISIONE ID VCPL TX_LEGGERO_NS TX_PESANTE_NS (a2/righe.py)')
    for k in (80, 96):
        for c, d, i in CORSE:
            f = os.path.join(sys.argv[1], f'{c}-k{k}-{d}-{i}.txt')
            if not os.path.exists(f):
                ferma(f'manca {f}')
            v = {}
            for r in open(f):
                x = r.split()
                if len(x) >= 2:
                    v[x[0]] = x[1:]
            if (v.get('circuito'), v.get('k'), v.get('divisione'), v.get('id')) != ([c], [str(k)], [d], [i]):
                ferma(f'{f}: intestazione diversa dal nome del file')
            if 'ATTENZIONE' in v:
                ferma(f"{f}: {' '.join(v['ATTENZIONE'])}")
            o = subprocess.run([sys.executable, OTTO, CORSA, TARATURA, '--matrice', f], capture_output=True, text=True)
            tx = [r.split()[1:] for r in o.stdout.splitlines() if r.startswith('TX_NS ')]
            if o.returncode != 0 or len(tx) != 1:
                ferma(f'otto.py su {f}: uscita {o.returncode}, righe TX_NS {len(tx)}')
            print(f"{c} {k} {d} {i} {v['vcpl'][0]} {tx[0][0]} {tx[0][1]}")


if __name__ == '__main__':
    main()
