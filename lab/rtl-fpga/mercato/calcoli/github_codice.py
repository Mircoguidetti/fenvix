#!/usr/bin/env python3
"""Cerca nel codice pubblico delle organizzazioni GitHub abbinate (dati/github-org.csv, scelto a mano) tre parole:
verilator, cocotb, uvm_component (UVM). API pubblica search/code, 10 richieste al minuto.
Uso: python3 -I calcoli/github_codice.py dati/github-org.csv > dati/github-codice.csv
Uscita: azienda;org;parola;risultati;primi dieci file (repo:percorso, "(fork)" se il repo è una copia). Il controllo a mano dei file trovati è in
dati/github-controllo.md."""
import csv, json, sys, time, urllib.parse, urllib.request

PAROLE = ['verilator', 'cocotb', 'uvm_component']

def cerca(q):
    url = 'https://api.github.com/search/code?q=' + urllib.parse.quote(q) + '&per_page=10'
    for prova in range(6):
        try:
            req = urllib.request.Request(url, headers={'Accept': 'application/vnd.github+json'})
            with urllib.request.urlopen(req, timeout=40) as r:
                return json.load(r)
        except urllib.error.HTTPError as e:
            if e.code == 422:   # organizzazione inesistente o senza codice
                return {'total_count': 0, 'items': [], 'errore': '422'}
            time.sleep(30 * (prova + 1))
        except Exception:
            time.sleep(30 * (prova + 1))
    return {'total_count': -1, 'items': [], 'errore': 'fallita'}

w = csv.writer(sys.stdout, delimiter=';', lineterminator='\n')
w.writerow(['azienda', 'org', 'parola', 'risultati', 'file'])
for r in csv.DictReader(open(sys.argv[1]), delimiter=';'):
    if not r['org']:
        continue
    for org in r['org'].split('|'):
        for p in PAROLE:
            d = cerca(f'{p} org:{org}')
            time.sleep(6.5)
            files = ' | '.join(f"{i['repository']['full_name']}{' (fork)' if i['repository'].get('fork') else ''}:{i['path']}"
                              for i in d.get('items', [])[:10])
            w.writerow([r['azienda'], org, p, d.get('total_count', ''), files])
            sys.stdout.flush()
