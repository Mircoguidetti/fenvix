#!/usr/bin/env python3
"""Per ogni azienda cerca su GitHub le organizzazioni con quel nome (API pubblica search/users, type:org).
Uso: python3 -I calcoli/github_org.py dati/aziende-tutte.csv > dati/github-org-candidati.csv
Scrive i primi 3 candidati (login) per il controllo a mano dell'abbinamento. Il proxy di questa macchina non lascia
leggere /users/<login> (solo la ricerca), quindi nome e sito dell'organizzazione non si leggono qui."""
import csv, json, sys, time, urllib.parse, urllib.request

def chiama(url):
    for prova in range(5):
        try:
            with urllib.request.urlopen(urllib.request.Request(url, headers={'Accept': 'application/vnd.github+json'}), timeout=30) as r:
                return json.load(r)
        except Exception as e:
            time.sleep(20 * (prova + 1))
    return {}

w = csv.writer(sys.stdout, delimiter=';', lineterminator='\n')
w.writerow(['azienda', 'candidato', 'totale_risultati'])
for r in csv.DictReader(open(sys.argv[1]), delimiter=';'):
    nome = r['azienda'].split('(')[0].strip()
    q = urllib.parse.quote(f'{nome} type:org')
    d = chiama(f'https://api.github.com/search/users?q={q}&per_page=3')
    time.sleep(2.2)
    items = d.get('items', [])
    if not items:
        w.writerow([r['azienda'], '', d.get('total_count', '')])
    for it in items:
        w.writerow([r['azienda'], it['login'], d.get('total_count', '')])
    sys.stdout.flush()
