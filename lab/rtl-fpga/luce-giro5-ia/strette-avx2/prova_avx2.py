"""Chip finti contro l'interprete con le conversioni AVX2 di genera_avx2.py: usa `strette/prova_strette.py` da fuori
(stessi chip, stessi controlli: ogni ciclo tutte le uscite e tutti i registri di tutte le corsie), con il generatore
AVX2 al posto di `genera_strette.genera` e `-mno-avx512f -DSTRETTE_RICHIEDI_AVX2` (AVX-512 spento, ramo AVX2 obbligato).
Uso: python3 -I prova_avx2.py SEME_DA SEME_A [--tile N ...] [--pezzo P ...] [--b 4|8] [--larghe] [--testo FILE]
(--testo: blocco AVX2 preso da un file, per i mutanti). Scrive in /tmp/prova_avx2/. Esce con 1 se un caso è DIVERSO.
"""
import argparse
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [QUI, os.path.join(QUI, '..', 'strette')]
import genera_avx2 as GA  # noqa: E402
import prova_strette as PS  # noqa: E402

OPZIONI = ['-mno-avx512f', '-DSTRETTE_RICHIEDI_AVX2']


def main():
    a = argparse.ArgumentParser()
    a.add_argument('da', type=int)
    a.add_argument('a', type=int)
    a.add_argument('--tile', type=int, nargs='+', default=[1, 2, 3, 16])
    a.add_argument('--pezzo', type=int, nargs='+', default=[7, 1000])
    a.add_argument('--cicli', type=int, default=10)
    a.add_argument('--corsie', type=int, default=16)
    a.add_argument('--b', type=int, default=4)
    a.add_argument('--larghe', action='store_true')
    a.add_argument('--testo')
    a.add_argument('--cartella', default='/tmp/prova_avx2')
    x = a.parse_args()
    if x.testo:
        GA.AVX2 = open(x.testo).read()
    assert PS.GS is GA.GS
    PS.GS.genera = GA.genera
    if x.larghe:
        PS.attiva_larghe()
    male = 0
    for s in range(x.da, x.a):
        for t in x.tile:
            for p in x.pezzo:
                d = f'{x.cartella}/s{s}_t{t}_p{p}_b{x.b}'
                diversi, n, info = PS.prova(s, t, p, x.cicli, x.corsie, x.b, cartella=d, opzioni=OPZIONI)
                male += bool(diversi)
                print(f'seme {s} tile {t} pezzo {p} B = {x.b}: {n} valori controllati, {len(diversi)} diversi -> '
                      f'{"UGUALI" if not diversi else "DIVERSI"} (byte per corsia {info["byte_per_corsia"]}, registri con R '
                      f'{info["registri_con_R"]})' + (f' primo {diversi[0]}' if diversi else ''), flush=True)
    print('ESITO', 'TUTTI UGUALI' if not male else f'{male} DIVERSI')
    sys.exit(1 if male else 0)


if __name__ == '__main__':
    main()
