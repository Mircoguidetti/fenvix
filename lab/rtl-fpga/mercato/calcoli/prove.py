#!/usr/bin/env python3
"""Mette tutte le prove sugli strumenti in un solo formato lungo: una riga = un'azienda, uno strumento, un valore, una fonte.
Uso: python3 -I calcoli/prove.py > dati/prove.csv
Fonti lette:
  - docs/rtl-fpga/aziende-ai-revisione/dati/emulatore-*.csv (lavoro del 17/12: 98 righe, di cui 92 aziende cercate negli annunci; classi P/A/F/N/X)
  - dati/strumenti-annunci-nuovi.csv (annunci letti in questo lavoro)
  - dati/strumenti-altre-fonti.csv (sponsor di Verilator: tipo 'sponsor'; comunicati e annunci sugli emulatori: 'altra-fonte')
  - dati/github-esito.csv (codice pubblico su GitHub, controllato a mano; solo i "sì")
Valori: 1 = nominato dalla fonte; 0 = fonte letta, strumento non nominato; n = nessuna fonte.
Regole per i file vecchi (decise da Claude, da rivedere):
  classe P o A -> emulatore 1 (e fpga 1 se la riga nomina HAPS, Protium o FPGA, giri 3 e 4); F -> fpga 1,
  emulatore 0; N -> emulatore 0, fpga 0; X -> tutto n (ricerca non fatta).
  verilator/cocotb/uvm 'n' -> 0 se la classe non è X (la fonte è stata letta e non li nomina).
  uvm: '1', 'si', 'desiderabile', 'preferito' -> 1; 'non richiesto' -> 0.
  sim_comm = 1 se simulatori_nominati contiene VCS, Xcelium, Questa o ModelSim.
Il programma si ferma se un nome di una fonte non è nell'elenco unico (dati/aziende-tutte.csv)."""
import csv, os, sys
QUI = os.path.dirname(os.path.abspath(__file__))
DATI = QUI + '/../dati/'
VECCHIO = QUI + '/../../../../docs/rtl-fpga/aziende-ai-revisione/dati/'
STRUMENTI = ['verilator', 'cocotb', 'uvm', 'sim_comm', 'emulatore', 'fpga']

ALIAS = {'sambanova': 'sambanovasystems', 'positron': 'positronai', 'cerebras': 'cerebrassystems',
         'biren': 'birentechnology', 'googletpu': 'google', 'metamtiainfra': 'meta',
         'microsoftmaiaaisie': 'microsoft', 'awsannapurna': 'amazonaws', 'openaichip': 'openai',
         'teslaaihardware': 'tesla'}

def norm(n):
    k = ''.join(c for c in n.lower().split('(')[0] if c.isalnum())
    return ALIAS.get(k, k)

elenco = {norm(r['azienda']): r['azienda'] for r in csv.DictReader(open(DATI + 'aziende-tutte.csv'), delimiter=';')}

def nome(n, fonte):
    k = norm(n)
    if k == 'sapeon':          # contata dentro Rebellions (REVISIONE.md)
        return None
    if k not in elenco:
        sys.exit(f'ERRORE: "{n}" ({fonte}) non è nell\'elenco unico')
    return elenco[k]

righe = []
def prova(az, strumento, valore, tipo, fonte, data):
    if valore in ('0', '1'):
        righe.append([az, strumento, valore, tipo, fonte, data])

for f in ['emulatore-13.csv', 'emulatore-usa-canada.csv', 'emulatore-resto-del-mondo.csv']:
    for r in csv.DictReader(open(VECCHIO + f), delimiter=';'):
        az = nome(r['azienda'], f)
        if az is None:
            continue
        cl = r['emulatore(P/A/F/N/X)'].strip()
        if cl == 'X':
            continue
        proto = any(x in (r['quale_emulatore'] + ' ' + r['citazione']).lower() for x in ('haps', 'protium', 'fpga'))
        v = {'emulatore': '1' if cl in 'PA' else '0', 'fpga': '1' if cl == 'F' or (cl in 'PA' and proto) else '0'}
        for s in ['verilator', 'cocotb']:
            v[s] = '1' if r[s].strip() == '1' else '0'
        u = r['uvm'].strip().lower()
        v['uvm'] = '1' if u in ('1', 'si', 'desiderabile', 'preferito') else '0'
        sim = r['simulatori_nominati'].lower()
        v['sim_comm'] = '1' if any(x in sim for x in ['vcs', 'xcelium', 'questa', 'modelsim']) else '0'
        if 'verilator' in sim:
            v['verilator'] = '1'
        for s in STRUMENTI:
            prova(az, s, v[s], 'revisione-17-12:' + f, r['fonte_url'], r['data_fonte'])

for f, tipo in [('strumenti-annunci-nuovi.csv', 'annuncio'), ('strumenti-altre-fonti.csv', 'sponsor'),
                ('github-esito.csv', 'github')]:
    if not os.path.exists(DATI + f):
        sys.exit(f'ERRORE: manca dati/{f}')
    for r in csv.DictReader(open(DATI + f), delimiter=';'):
        az = nome(r['azienda'], f)
        t = tipo
        if tipo == 'sponsor' and 'contributors' not in r['fonte']:
            t = 'altra-fonte'      # comunicati e annunci messi in strumenti-altre-fonti.csv
        for s in STRUMENTI:
            prova(az, s, r[s].strip(), t, r['fonte'], r['data'])

w = csv.writer(sys.stdout, delimiter=';', lineterminator='\n')
w.writerow(['azienda', 'strumento', 'valore', 'tipo_fonte', 'fonte', 'data'])
for r in righe:
    w.writerow(r)
