#!/usr/bin/env python3
"""Divide le aziende dell'elenco unico nei gruppi del compito (punto 3) e li conta, fuori e dentro la Cina.
Uso: python3 -I calcoli/gruppi.py [--senza-sponsor] [--per-azienda FILE]
Legge dati/aziende-tutte.csv e dati/prove.csv. Per ogni azienda e strumento: 1 se almeno una fonte lo nomina,
0 se almeno una fonte è stata letta e nessuna lo nomina, n se non c'è nessuna fonte.
Gruppi (definizioni decise da Claude, da rivedere):
  A  Verilator nominato, nessun emulatore né prototipo FPGA nominato
  B  Verilator nominato, e anche un emulatore o un prototipo FPGA
  C1 Verilator non nominato; nominato UVM o un simulatore a pagamento (VCS, Xcelium, Questa, ModelSim)
     (UVM da solo vuol dire quasi sempre un simulatore a pagamento: STIMATO, non nominato)
  C2 Verilator non nominato; nominato solo un emulatore, un prototipo FPGA o cocotb: il simulatore non è detto
  D1 nessuna fonte sugli strumenti
  D2 fonte letta, nessuno di questi strumenti nominato
--senza-sponsor: non conta le prove che vengono solo dalla pagina degli sponsor di Verilator (per vedere quanto pesano)."""
import csv, os, sys
from collections import Counter, defaultdict
QUI = os.path.dirname(os.path.abspath(__file__))
DATI = QUI + '/../dati/'
STRUMENTI = ['verilator', 'cocotb', 'uvm', 'sim_comm', 'emulatore', 'fpga']
senza_sponsor = '--senza-sponsor' in sys.argv

aziende = list(csv.DictReader(open(DATI + 'aziende-tutte.csv'), delimiter=';'))
val = defaultdict(dict)
for r in csv.DictReader(open(DATI + 'prove.csv'), delimiter=';'):
    if senza_sponsor and r['tipo_fonte'] == 'sponsor':
        continue
    vecchio = val[r['azienda']].get(r['strumento'], 'n')
    if r['valore'] == '1' or vecchio == 'n':
        val[r['azienda']][r['strumento']] = r['valore'] if vecchio != '1' else '1'

def gruppo(v):
    g = lambda s: v.get(s, 'n')
    if all(g(s) == 'n' for s in STRUMENTI):
        return 'D1'
    emu = g('emulatore') == '1' or g('fpga') == '1'
    if g('verilator') == '1':
        return 'B' if emu else 'A'
    if g('uvm') == '1' or g('sim_comm') == '1':
        return 'C1'
    if emu or g('cocotb') == '1':
        return 'C2'
    return 'D2'

conta = Counter()
uscita = []
for a in aziende:
    v = val.get(a['azienda'], {})
    g = gruppo(v)
    zona = 'Cina' if a['cina'] == 's' else 'fuori'
    conta[(g, zona)] += 1
    uscita.append([a['azienda'], a['paese'], zona, a['ia']] + [v.get(s, 'n') for s in STRUMENTI] + [g])

if '--per-azienda' in sys.argv:
    with open(sys.argv[sys.argv.index('--per-azienda') + 1], 'w') as h:
        w = csv.writer(h, delimiter=';', lineterminator='\n')
        w.writerow(['azienda', 'paese', 'zona', 'ia'] + STRUMENTI + ['gruppo'])
        w.writerows(uscita)

tot = Counter()
print('gruppo;fuori_cina;cina;totale')
for g in ['A', 'B', 'C1', 'C2', 'D1', 'D2']:
    f, c = conta[(g, 'fuori')], conta[(g, 'Cina')]
    tot['fuori'] += f; tot['Cina'] += c
    print(f'{g};{f};{c};{f + c}')
print(f"totale;{tot['fuori']};{tot['Cina']};{tot['fuori'] + tot['Cina']}")
for zona in ['fuori', 'Cina']:
    d = conta[('D1', zona)] + conta[('D2', zona)]
    print(f'peso_D_{zona};{d}/{tot[zona]};{100 * d / tot[zona]:.1f}%')
dt = sum(conta[(g, z)] for g in ['D1', 'D2'] for z in ['fuori', 'Cina'])
print(f"peso_D_totale;{dt}/{tot['fuori'] + tot['Cina']};{100 * dt / (tot['fuori'] + tot['Cina']):.1f}%")
print('strumento;nominato_fuori;nominato_cina;con_fonte_fuori;con_fonte_cina')
for i, s in enumerate(STRUMENTI):
    nom = Counter(r[2] for r in uscita if r[4 + i] == '1')
    let = Counter(r[2] for r in uscita if r[4 + i] != 'n')
    print(f"{s};{nom['fuori']};{nom['Cina']};{let['fuori']};{let['Cina']}")
for g in ['A', 'B']:
    print(f'gruppo {g}: ' + ', '.join(r[0] for r in uscita if r[-1] == g))
