#!/usr/bin/env python3
"""Ricontrollo del 19/12/2026, terzo modo per i gruppi A-D di MERCATO.md §3.
Scritto da zero a partire dalle regole scritte in MERCATO.md §2-§3 e nell'intestazione di prove.py, non dal codice di
gruppi.py e gruppi.awk; parte dai file grezzi delle fonti, non da dati/prove.csv. NON indipendente: la tabella ALTRI dei
nomi scritti in un altro modo è la stessa scelta della tabella ALIAS di prove.py (presa da lì; revisione gstack giro 1).
Uso (da lab/rtl-fpga/mercato): python3 -I ricontrollo/terzo_modo.py [--senza-sponsor] [--per-azienda FILE]
Controlla anche che ogni "1" degli annunci nuovi e di GitHub abbia la parola dello strumento nella citazione."""
import csv, os, re, sys
QUI = os.path.dirname(os.path.abspath(__file__))
M = QUI + '/../dati/'
V = QUI + '/../../../../docs/rtl-fpga/aziende-ai-revisione/dati/'
T = ['verilator', 'cocotb', 'uvm', 'sim_comm', 'emulatore', 'fpga']
senza_sponsor = '--senza-sponsor' in sys.argv

def chiave(s):
    s = s.lower().split('(')[0]
    return re.sub(r'[^a-z0-9]', '', s)

aziende = list(csv.DictReader(open(M + 'aziende-tutte.csv'), delimiter=';'))
per_chiave = {}
for a in aziende:
    k = chiave(a['azienda'])
    assert k not in per_chiave, f'chiave doppia {k}'
    per_chiave[k] = a['azienda']
# nomi delle fonti scritti in un altro modo: stessa scelta di ALIAS in prove.py (Sapeon dentro Rebellions, REVISIONE.md)
ALTRI = {'sambanova': 'sambanovasystems', 'positron': 'positronai', 'cerebras': 'cerebrassystems',
         'googletpu': 'google', 'metamtiainfra': 'meta', 'microsoftmaiaaisie': 'microsoft',
         'awsannapurna': 'amazonaws', 'openaichip': 'openai', 'teslaaihardware': 'tesla', 'sapeon': 'rebellions'}

def trova(n):
    k = chiave(n)
    k = ALTRI.get(k, k)
    if k not in per_chiave:
        sys.exit(f'nome non trovato: {n!r}')
    return per_chiave[k]

val = {a['azienda']: {t: 'n' for t in T} for a in aziende}
def metti(az, t, v):
    if v not in ('0', '1'):
        return
    if val[az][t] != '1':
        val[az][t] = v if (v == '1' or val[az][t] == 'n') else val[az][t]

# 1) lavoro del 17/12
righe_vecchie = 0
for f in sorted(os.listdir(V)):
    if not f.startswith('emulatore-'):
        continue
    for r in csv.DictReader(open(V + f), delimiter=';'):
        cl = r['emulatore(P/A/F/N/X)'].strip()
        if cl == 'X':
            continue
        righe_vecchie += 1
        az = trova(r['azienda'])
        testo = ' '.join([r['quale_emulatore'], r['citazione']])
        if cl in ('P', 'A'):
            metti(az, 'emulatore', '1')
            metti(az, 'fpga', '1' if re.search(r'HAPS|Protium|FPGA', testo, re.I) else '0')
        elif cl == 'F':
            metti(az, 'emulatore', '0'); metti(az, 'fpga', '1')
        elif cl == 'N':
            metti(az, 'emulatore', '0'); metti(az, 'fpga', '0')
        else:
            sys.exit(f'classe sconosciuta {cl!r} in {f}')
        metti(az, 'verilator', '1' if r['verilator'].strip() == '1' else '0')
        metti(az, 'cocotb', '1' if r['cocotb'].strip() == '1' else '0')
        u = r['uvm'].strip().lower()
        metti(az, 'uvm', '1' if u in ('1', 'si', 'desiderabile', 'preferito') else '0')
        metti(az, 'sim_comm', '1' if re.search(r'VCS|Xcelium|Questa|ModelSim', r['simulatori_nominati'], re.I) else '0')

# 2) fonti nuove (annunci, altre fonti, GitHub)
PAROLE = {'verilator': r'verilator', 'cocotb': r'cocotb', 'uvm': r'uvm', 'sim_comm': r'vcs|xcelium|questa|modelsim',
          'emulatore': r'emulat|palladium|zebu|veloce', 'fpga': r'fpga|haps|protium'}
incoerenti = []
for f in ['strumenti-annunci-nuovi.csv', 'strumenti-altre-fonti.csv', 'github-esito.csv']:
    for r in csv.DictReader(open(M + f), delimiter=';'):
        if senza_sponsor and 'contributors.html' in r['fonte']:
            continue
        az = trova(r['azienda'])
        # una citazione con ';' senza virgolette finisce nei campi in più (chiave None): li riattacco (review giro 1)
        citazione = ';'.join([r['citazione'] or ''] + (r.get(None) or []))
        for t in T:
            metti(az, t, r[t].strip())
            if f != 'strumenti-altre-fonti.csv' and r[t].strip() == '1' and not re.search(PAROLE[t], citazione, re.I):
                incoerenti.append((f, r['azienda'], t))

def gruppo(v):
    if all(x == 'n' for x in v.values()):
        return 'D1'
    if v['verilator'] == '1':
        return 'B' if '1' in (v['emulatore'], v['fpga']) else 'A'
    if '1' in (v['uvm'], v['sim_comm']):
        return 'C1'
    if '1' in (v['emulatore'], v['fpga'], v['cocotb']):
        return 'C2'
    return 'D2'

G = ['A', 'B', 'C1', 'C2', 'D1', 'D2']
conto = {z: {g: 0 for g in G} for z in ('fuori', 'cina')}
uscita = []
for a in aziende:
    g = gruppo(val[a['azienda']])
    z = 'cina' if a['cina'] == 's' else 'fuori'
    conto[z][g] += 1
    uscita.append((a['azienda'], z, g))
print(f'righe del 17/12 con classe diversa da X: {righe_vecchie}')
print('gruppo;fuori;cina;totale')
for g in G:
    print(f'{g};{conto["fuori"][g]};{conto["cina"][g]};{conto["fuori"][g] + conto["cina"][g]}')
print(f'totale;{sum(conto["fuori"].values())};{sum(conto["cina"].values())};{len(aziende)}')
for g in ('A', 'B'):
    print(g + ': ' + ', '.join(n for n, z, gg in uscita if gg == g))
sp = {}
for a in aziende:
    v = val[a['azienda']]
    if gruppo(v) == 'C1':
        k = ('cina' if a['cina'] == 's' else 'fuori', 'con_emulatore_o_fpga' if '1' in (v['emulatore'], v['fpga']) else 'senza_emulatore_ne_fpga')
        sp[k] = sp.get(k, 0) + 1
print('C1 per emulatore: ' + '; '.join(f'{z} {e} {n}' for (z, e), n in sorted(sp.items())))
print(f'"1" senza la parola nella citazione: {len(incoerenti)}')
for x in incoerenti:
    print('  ' + ';'.join(x))
if '--per-azienda' in sys.argv:
    with open(sys.argv[sys.argv.index('--per-azienda') + 1], 'w') as fo:
        for n, z, g in uscita:
            fo.write(f'{n};{z};{g}\n')
