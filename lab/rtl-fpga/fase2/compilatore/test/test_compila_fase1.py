"""Compilatore sui casi della fase 1 (COMPILATORE.md §3): i 27 progetti di `fase1/test/test_memorie.py` e i 7 di
`fase1/test/test_operazioni.py` (senza divisione), compilati con k = 1, 2, 4, 8 e L = 1 e 14, eseguiti nel modello e
uguali all'interprete a ogni ciclo. Un caso che non sta con un k (registri, programma) si prova con il k dopo; un caso
che non sta con nessun k delle prove ferma la prova.

Ha bisogno di CIRCT e Verilator nel PATH come `test_casi_fase1.py`, e del Python del venv (KaHyPar):
`export PATH=/home/claude/strumenti/inst/bin:/home/claude/strumenti/circt/bin:$PATH`
Uso: /home/claude/strumenti/venv/bin/python test/test_compila_fase1.py [--cicli N]   (da compilatore/).
"""
import argparse
import os
import sys
import tempfile

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import test_casi_fase1 as TCF  # noqa: E402
import test_compila as TC  # noqa: E402


def main():
    p = argparse.ArgumentParser()
    p.add_argument('--cicli', type=int, default=100)
    a = p.parse_args()
    righe, non_stanno, uguali = [], [], 0
    with tempfile.TemporaryDirectory() as d:
        casi = TCF.casi_fase1(d)
        for j, (nome, f) in enumerate(casi):
            for k, L in TC.COMBINAZIONI:
                try:
                    _W, doc, info = TC.confronta(f, k, L, cicli=a.cicli, ingressi=TCF.casuali(f, j))
                except (TC.COMP.ErroreCompila, TC.COMP.ErroreCalendario, TC.COMP.ErroreDividi) as e:  # non sta
                    righe.append(f'{nome:10s} k={k} L={L:2d}: non sta ({str(e)[:90]})')
                    non_stanno.append((nome, k, L))
                    continue
                uguali += 1
                righe.append(f'{nome:10s} k={k} L={L:2d}: {a.cicli} cicli uguali, VCPL {info["vcpl"]}, '
                             f'parole max {max(info["istruzioni"].values(), default=0)}, invii {info["invii"]}, '
                             f'copie {info["copie"]}, registri max {max(info["registri"].values(), default=0)}')
            if all((nome, k, L) in non_stanno for k, L in TC.COMBINAZIONI):   # si prova con più core
                for k in (16, 32, 64):
                    try:
                        _W, doc, info = TC.confronta(f, k, 1, cicli=a.cicli, ingressi=TCF.casuali(f, j))
                        _W, doc, info14 = TC.confronta(f, k, 14, cicli=min(a.cicli, 20), ingressi=TCF.casuali(f, j))
                    except (TC.COMP.ErroreCompila, TC.COMP.ErroreCalendario, TC.COMP.ErroreDividi) as e:
                        righe.append(f'{nome:10s} k={k}: non sta ({str(e)[:90]})')
                        non_stanno.append((nome, k, '1 e 14'))
                        continue
                    uguali += 2
                    righe.append(f'{nome:10s} k={k} L= 1: {a.cicli} cicli uguali, VCPL {info["vcpl"]}; L=14: '
                                 f'{min(a.cicli, 20)} cicli uguali, VCPL {info14["vcpl"]} (NOP lunghi spezzati)')
                    break
            print('\n'.join(r for r in righe if r.startswith(nome + ' ') or r.startswith(f'{nome:10s}')), flush=True)
    casi_mai = {n for n, _f in casi} - {r.split()[0] for r in righe if 'uguali' in r}  # nessun k: ferma
    if casi_mai:
        raise SystemExit(f'casi che non stanno con nessun k delle prove: {sorted(casi_mai)}')
    print(f'test_compila_fase1: {len(casi)} casi, {uguali} compilazioni uguali all\'interprete, '
          f'{len(non_stanno)} che non stanno in k core: {non_stanno}')


if __name__ == '__main__':
    main()
