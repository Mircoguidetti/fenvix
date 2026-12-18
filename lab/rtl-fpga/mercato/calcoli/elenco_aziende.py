#!/usr/bin/env python3
"""Unisce i censimenti: 169 aziende di chip IA (censimento.csv), le aziende in più trovate nella ricerca sugli
emulatori (17 dopo i nomi doppi e Sapeon) (emulatore-*.csv) e le aziende nuove di questo lavoro (dati/censimento-nuovo.csv).
Uso: python3 -I calcoli/elenco_aziende.py > dati/aziende-tutte.csv
Uscita: azienda;origine;paese;cina;segmento;ia (le colonne mancanti nelle fonti vecchie restano 'n')."""
import csv, os, sys
R = os.path.dirname(os.path.abspath(__file__)) + '/../../../..'
VECCHIO = R + '/docs/rtl-fpga/aziende-ai-revisione/dati/'
NUOVO = os.path.dirname(os.path.abspath(__file__)) + '/../dati/censimento-nuovo.csv'

ALIAS = {'sambanova': 'sambanovasystems', 'positron': 'positronai', 'cerebras': 'cerebrassystems',
         'biren': 'birentechnology'}
ESCLUSE = {'sapeon'}  # dentro Rebellions (come in REVISIONE.md)

def norm(n):
    k = ''.join(c for c in n.lower().split('(')[0] if c.isalnum())
    return ALIAS.get(k, k)

righe, visti = [], {}
def aggiungi(nome, origine, paese, cina, segmento, ia):
    k = norm(nome)
    if k in visti or k in ESCLUSE:
        return
    visti[k] = nome
    righe.append([nome, origine, paese, cina, segmento, ia])

for r in csv.DictReader(open(VECCHIO + 'censimento.csv'), delimiter=';'):
    aggiungi(r['azienda'], 'censimento-169', r['paese'], 's' if r['paese'] == 'Cina' else 'n', r['tipo'], 's')
for f in ['emulatore-13.csv', 'emulatore-usa-canada.csv', 'emulatore-resto-del-mondo.csv']:
    for r in csv.DictReader(open(VECCHIO + f), delimiter=';'):
        n = r['azienda']
        if 'big tech' in n:
            continue
        aggiungi(n, 'emulatore-' + f.split('-', 1)[1][:-4], r.get('paese', 'n'), 's' if r.get('paese') == 'Cina' else 'n', 'n', 's')
for r in csv.DictReader(open(NUOVO), delimiter=';'):
    aggiungi(r['azienda'], 'nuovo', r['paese'], r['cina'], r['segmento'], r['ia'])

w = csv.writer(sys.stdout, delimiter=';', lineterminator='\n')
w.writerow(['azienda', 'origine', 'paese', 'cina', 'segmento', 'ia'])
for r in righe:
    w.writerow(r)
