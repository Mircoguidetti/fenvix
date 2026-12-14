#!/usr/bin/env python3
"""Estrae le schede SaaS di fornitori privati (CSP) dal Catalogo cloud ACN scaricato a pagine.
Uso: python3 -I UE2_estrai_catalogo.py <cartella_pagine_html> <uscita.tsv>
Conta: schede SaaS qualificate di CSP privati (filtro erogazione=CSP, categoria=SaaS), con livello,
fornitore, data inizio e fine validita'. Nessuna stima: solo cio' che c'e' nel catalogo pubblico.
"""
import pathlib, re, sys
from bs4 import BeautifulSoup
src, out = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
rows = {}
pat = re.compile(r'CSP SaaS (.*?) Livello di qualificazione (\d) ID Scheda: (\S+) Fornitore: (.*?) Data inizio validità: (\d\d/\d\d/\d{4}) Data fine validità: (\d\d/\d\d/\d{4})')
for f in sorted(src.glob('p*.html'), key=lambda p: int(p.stem[1:])):
    t = BeautifulSoup(f.read_bytes(), 'html.parser').get_text(' ')
    t = re.sub(r'\s+', ' ', t)
    i = t.find('Risultati trovati'); j = t.find('Prima pagina', i)
    for m in pat.finditer(t[i:j]):
        nome, liv, sid, forn, ini, fin = m.groups()
        rows[sid] = (sid, liv, forn.strip(), nome.strip(), ini, fin)
with out.open('w') as fh:
    fh.write('id\tlivello\tfornitore\tservizio\tinizio\tfine\n')
    for r in sorted(rows.values()):
        fh.write('\t'.join(r) + '\n')
print('schede uniche:', len(rows))
