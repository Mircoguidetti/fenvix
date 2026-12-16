"""Compilatore sui casi della fase 1 (COMPILATORE.md §3): i 28 progetti di `fase1/test/test_memorie.py` e i 7 di
`fase1/test/test_operazioni.py` (senza divisione), compilati con k = 1, 2, 4, 8 e L = 1 e 14, eseguiti nel modello e
uguali all'interprete a ogni ciclo; metà delle compilazioni con gli alberi bilanciati (C5a), a scacchiera su caso e
combinazione (colonna "bil"). Un caso che non sta con un k (registri, programma) si prova con il k dopo; un caso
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
    alberi_tot, con_alberi = 0, 0
    with tempfile.TemporaryDirectory() as d:
        casi = TCF.casi_fase1(d)
        for j, (nome, f) in enumerate(casi):
            alberi = TC.BIL.bilancia(TC.T.LEG.legalizza(f))[1]['alberi']   # quanti ne rifà C5a in questo caso
            alberi_tot += alberi
            con_alberi += alberi > 0
            for i, (k, L) in enumerate(TC.COMBINAZIONI):
                bil = (i + j) % 2 == 1
                try:
                    _W, doc, info = TC.confronta(f, k, L, cicli=a.cicli, ingressi=TCF.casuali(f, j), bil=bil)
                except (TC.COMP.ErroreCompila, TC.COMP.ErroreCalendario, TC.COMP.ErroreDividi) as e:  # non sta
                    righe.append(f'{nome:10s} k={k} L={L:2d}: non sta ({str(e)[:90]})')
                    non_stanno.append((nome, k, L))
                    continue
                uguali += 1
                righe.append(f'{nome:10s} k={k} L={L:2d} bil={int(bil)} (alberi {alberi if bil else 0}): '
                             f'{a.cicli} cicli uguali, VCPL {info["vcpl"]}, '
                             f'parole max {max(info["istruzioni"].values(), default=0)}, invii {info["invii"]}, '
                             f'copie {info["copie"]}, registri max {max(info["registri"].values(), default=0)}')
            if all((nome, k, L) in non_stanno for k, L in TC.COMBINAZIONI):   # si prova con più core
                for k in (16, 32, 64):
                    esiti = {}
                    for L, cicli in ((1, a.cicli), (14, min(a.cicli, 20))):     # ognuna provata da sola
                        try:
                            _W, doc, esiti[L] = TC.confronta(f, k, L, cicli=cicli, ingressi=TCF.casuali(f, j))
                        except (TC.COMP.ErroreCompila, TC.COMP.ErroreCalendario, TC.COMP.ErroreDividi) as e:
                            righe.append(f'{nome:10s} k={k} L={L:2d}: non sta ({str(e)[:90]})')
                            non_stanno.append((nome, k, L))
                    uguali += len(esiti)
                    if esiti:
                        righe.append(f'{nome:10s} k={k}: ' + '; '.join(
                            f'L={L}: {c} cicli uguali, VCPL {esiti[L]["vcpl"]}' for L, c in
                            ((1, a.cicli), (14, min(a.cicli, 20))) if L in esiti) +
                            (' (NOP lunghi spezzati)' if any(e['vcpl'] > TC.COMP.NOP_MAX for e in esiti.values())
                             else ''))
                    if len(esiti) == 2:
                        break
            print('\n'.join(r for r in righe if r.startswith(nome + ' ') or r.startswith(f'{nome:10s}')), flush=True)
    casi_mai = {n for n, _f in casi} - {r.split()[0] for r in righe if 'uguali' in r}  # nessun k: ferma
    if casi_mai:
        raise SystemExit(f'casi che non stanno con nessun k delle prove: {sorted(casi_mai)}')
    print(f'test_compila_fase1: {len(casi)} casi, {uguali} compilazioni uguali all\'interprete, '
          f'{len(non_stanno)} che non stanno in k core: {non_stanno}; C5a: {alberi_tot} alberi in {con_alberi} casi')


if __name__ == '__main__':
    main()
