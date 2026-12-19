#!/usr/bin/env python3
"""Ricontrollo 19/12/2026: quante aziende D1 erano state cercate su GitHub (dati/github-org*.csv), e quante di queste
avevano risultati non zero poi scartati a mano (dati/github-codice*.csv, controllo in dati/github-controllo.md).
Uso (da lab/rtl-fpga/mercato): python3 -I ricontrollo/conta_d1_github.py"""
import csv
g = {r['azienda']: r for r in csv.DictReader(open('dati/gruppi-per-azienda.csv'), delimiter=';')}
cercate, con_risultati = set(), set()
for f in ('dati/github-org.csv', 'dati/github-org-2.csv'):
    cercate |= {r['azienda'] for r in csv.DictReader(open(f), delimiter=';')}
for f in ('dati/github-codice.csv', 'dati/github-codice-2.csv'):
    for r in csv.DictReader(open(f), delimiter=';'):
        if r['risultati'] not in ('0', ''):
            con_risultati.add(r['azienda'])
d1 = {a for a, r in g.items() if r['gruppo'] == 'D1'}
print(f'D1 cercate su GitHub: {len(d1 & cercate)}; di queste con risultati non zero, scartati a mano: '
      f'{len(d1 & cercate & con_risultati)} ({", ".join(sorted(d1 & cercate & con_risultati))})')
