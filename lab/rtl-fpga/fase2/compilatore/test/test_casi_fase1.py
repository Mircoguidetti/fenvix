"""Legalizzazione sui casi della fase 1 (LEGALIZZAZIONE.md §3): i progetti di `fase1/test/test_memorie.py` (27 casi)
e di `fase1/test/test_operazioni.py` (senza divisione e resto, DL2), convertiti con il convertitore della fase 1,
legalizzati, messi in fila ed eseguiti nel modello di riferimento, confrontati con l'interprete a ogni ciclo.

Ha bisogno di CIRCT (firtool, circt-verilog, circt-opt) e di Verilator (controlli del convertitore) nel PATH, come
la fase 1: `export PATH=/home/claude/strumenti/inst/bin:/home/claude/strumenti/circt/bin:$PATH`.
Uso: python3 test/test_casi_fase1.py [--cicli N]   (dalla cartella compilatore/).
"""
import argparse
import json
import os
import random
import re
import sys
import tempfile

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
sys.path.insert(0, os.path.join(QUI, '..', '..', '..', 'fase1', 'test'))
sys.path.insert(0, os.path.join(QUI, '..', '..', '..', 'fase1', 'banco'))
import test_legalizza as T  # noqa: E402  (mette fase1/fnxir nel percorso)
import converti  # noqa: E402
import in_fila  # noqa: E402
import test_memorie as TM  # noqa: E402
import test_operazioni as TO  # noqa: E402


SALTATI_ATTESI = ['F_LARGO']      # registro da 20.000 bit: 2.500 parole fra stato e next, più di 2.048 registri


def casuali(f, seme):
    r = random.Random(seme)

    def ing(k):
        v = {}
        for _i, n, w in f.ingressi:
            v[n] = r.choice([0, 1, (1 << w) - 1, 1 << (w - 1)]) if r.random() < 0.3 else r.getrandbits(w)
        return v
    return ing


def casi_fase1(d):
    """(nome, FNX-IR) dei casi della fase 1, convertiti nella cartella d (usata anche da test_compila_fase1.py)."""
    casi = []
    for nome, (testo, anno) in TM.FIRRTL.items():
        f_fir = os.path.join(d, nome + '.fir')
        open(f_fir, 'w').write(testo)
        f_anno = None
        if anno:
            f_anno = os.path.join(d, nome + '.anno.json')
            json.dump(anno, open(f_anno, 'w'))
        mlir, _ = converti.mlir_da_firrtl(f_fir, f_anno)
        casi.append((nome, 'firrtl', mlir))
    for nome, testo in TM.VERILOG.items():
        f_v = os.path.join(d, nome + '.v')
        open(f_v, 'w').write(testo)
        mlir, _ = converti.mlir_da_verilog([f_v], nome)
        casi.append((nome, 'verilog', mlir))
    for w in TO.LARGHEZZE:
        testo = '\n'.join(r for r in TO.verilog(w).split('\n') if not re.search(r'o_(divu|modu|divs|mods)\b', r))
        f_v = os.path.join(d, f't{w}.v')
        open(f_v, 'w').write(testo + '\n')
        mlir, _ = converti.mlir_da_verilog([f_v], f't{w}')
        casi.append((f't{w}', 'verilog', mlir))
    return [(nome, converti.converti_testo(mlir, strada)[0]) for nome, strada, mlir in casi]


def main():
    p = argparse.ArgumentParser()
    p.add_argument('--cicli', type=int, default=300)
    a = p.parse_args()
    esito, saltati = [], []
    with tempfile.TemporaryDirectory() as d:
        casi = casi_fase1(d)
        for k, (nome, f) in enumerate(casi):
            try:
                W = T.confronta(f, cicli=a.cicli, ingressi=casuali(f, k))
            except in_fila.ErroreInFila as e:   # non sta in un core: lo prova M-GEN con più core
                if 'più di 2.048 registri' not in str(e):
                    raise
                saltati.append(nome)
                esito.append(f'{nome:10s}: SALTATO, non sta nell\'ordinatore in fila ({e})')
                print(esito[-1], flush=True)
                continue
            esito.append(f'{nome:10s}: {a.cicli} cicli uguali, {len(f.nodi)} operazioni, {len(W.istr)} istruzioni, '
                         f'{len(f.regs)} registri, {len(f.mems)} memorie')
            print(esito[-1], flush=True)
    if saltati != SALTATI_ATTESI:
        raise SystemExit(f'saltati {saltati}, attesi {SALTATI_ATTESI}')
    print(f'test_casi_fase1: {len(casi) - len(saltati)} casi uguali all\'interprete, {len(saltati)} saltati: {saltati}')


if __name__ == '__main__':
    main()
