"""Mediane e intervalli dei rapporti con Verilator in un file di misura.sh (righe "corsa ...").
Uso: python3 -I mediane.py FILE   (stampa righe che cominciano con "#")"""
import re
import statistics
import sys

serie = {}
for riga in open(sys.argv[1]):
    if not riga.startswith('corsa'):
        continue
    serie.setdefault('verilator', []).append(float(re.search(r'verilator (\d+)', riga).group(1)))
    for corsie, parte in zip(('8', '16'), riga.split('|')[1:]):
        for tipo in ('tile', 'strette'):
            serie.setdefault(f'{tipo} {corsie} corsie', []).append(float(re.search(tipo + r' \d+ \(([\d.]+)\)', parte).group(1)))
for nome, v in serie.items():
    print(f'# {nome}: {len(v)} corse, da {min(v):.3f} a {max(v):.3f}, mediana {statistics.median(v):.3f}'
          + (' (cicli/s)' if nome == 'verilator' else ' (rapporto con Verilator)'))
