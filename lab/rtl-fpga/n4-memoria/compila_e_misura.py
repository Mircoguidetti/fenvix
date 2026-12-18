"""O8 e O5 (N4 di CONTROLLO.md): compila un chip con il compilatore della fase 2 usato da fuori (nessun suo file
cambia) e scrive, core per core, le parole di programma e le parole di memoria dati che il compilatore ci ha messo.

Uscite (testo, una riga per voce, separatore tab):
  PREFISSO.core.tsv     fpga core parole_programma parole_memoria memorie
  PREFISSO.memorie.tsv  fpga core parole(profondità × parole_per_voce) profondità parole_per_voce larghezza nome
  PREFISSO.info.txt     comando, sha256 del FNX-IR, F, k, VCPL, W del documento, tempo
Uso (venv della fase 2, KaHyPar): python -I compila_e_misura.py FILE.fnx --F 8 --k 256 -o PREFISSO
"""
import argparse
import collections
import hashlib
import os
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
COMP = os.path.join(QUI, '..', 'fase2', 'compilatore')
sys.path.insert(0, COMP)
sys.path.insert(0, os.path.join(QUI, '..', 'fase2', 'motore'))
sys.path.insert(0, os.path.join(QUI, '..', 'fase1', 'fnxir'))
import compila_fpga  # noqa: E402
import fnx  # noqa: E402


def main():
    a = argparse.ArgumentParser()
    a.add_argument('fnx')
    a.add_argument('--F', type=int, default=1)
    a.add_argument('--k', type=int, default=None)
    a.add_argument('-o', required=True)
    o = a.parse_args()
    testo = open(o.fnx).read()
    sha = hashlib.sha256(testo.encode()).hexdigest()[:16]
    f = fnx.leggi_testo(testo)
    del testo
    t0 = time.time()
    doc, prog, info = compila_fpga.compila_fpga(f, o.F, k=o.k)
    dt = time.time() - t0
    memc = collections.defaultdict(lambda: [0, 0])
    with open(o.o + '.memorie.tsv', 'w') as out:
        out.write('fpga\tcore\tparole\tprofondita\tparole_per_voce\tlarghezza\tnome\n')
        for nome, m in sorted(doc['memorie'].items()):
            p = m['profondita'] * m['parole_per_voce']
            memc[(m['fpga'], m['core'])][0] += p
            memc[(m['fpga'], m['core'])][1] += 1
            out.write(f"{m['fpga']}\t{m['core']}\t{p}\t{m['profondita']}\t{m['parole_per_voce']}\t{m['w']}\t{nome}\n")
    tutti = sorted(set(prog) | {(c['fpga'], c['core']) for c in doc['core']} | set(memc))
    with open(o.o + '.core.tsv', 'w') as out:
        out.write('fpga\tcore\tparole_programma\tparole_memoria\tmemorie\n')
        for fc in tutti:
            out.write(f"{fc[0]}\t{fc[1]}\t{len(prog.get(fc, []))}\t{memc[fc][0]}\t{memc[fc][1]}\n")
    with open(o.o + '.info.txt', 'w') as out:
        out.write(f"# compila_e_misura.py {o.fnx} --F {o.F} --k {o.k}\n")
        out.write(f"sha256 FNX-IR {sha}; F {doc['F']}; NX x NY {doc['NX']} x {doc['NY']}; VCPL {doc['vcpl']}; "
                  f"W per core (parole) {doc['W']}; core con programma {len(prog)}; memorie {len(doc['memorie'])}; "
                  f"operazioni FNX-IR {len(f.nodi)}; {dt:.0f} s\n")
    print(open(o.o + '.info.txt').read(), end='')
    return 0


if __name__ == '__main__':
    sys.exit(main())
