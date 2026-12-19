#!/usr/bin/env python3
"""Ricontrollo 19/12/2026: per le C1 fuori dalla Cina senza emulatore né FPGA nominati, quante nominano anche VCS,
Xcelium, Questa o ModelSim, e quanti indirizzi di fonte diversi hanno (tolti quelli "fondi:") (dati/prove.csv). Secondo modo: ricontrollo/c1_dettagli.awk.
Uso (da lab/rtl-fpga/mercato): python3 -I ricontrollo/c1_dettagli.py"""
import csv
g = [r for r in csv.DictReader(open('dati/gruppi-per-azienda.csv'), delimiter=';')
     if r['gruppo'] == 'C1' and r['zona'] == 'fuori' and r['emulatore'] != '1' and r['fpga'] != '1']
nomi = {r['azienda'] for r in g}
fonti = {}
for r in csv.DictReader(open('dati/prove.csv'), delimiter=';'):
    if r['azienda'] in nomi:
        for u in r['fonte'].split(' | '):     # un campo può avere più indirizzi; "fondi:" non è una fonte sugli strumenti
            if not u.strip().startswith('fondi:'):
                fonti.setdefault(r['azienda'], set()).add(u.strip())
sim = sum(r['sim_comm'] == '1' for r in g)
una = sum(len(fonti[a]) == 1 for a in nomi)
print(f'C1 fuori senza emulatore ne FPGA: {len(g)}; con VCS/Xcelium/Questa/ModelSim {sim}; solo UVM {len(g) - sim}')
print(f'con una sola fonte {una}; con piu fonti {len(g) - una} ({", ".join(sorted(a for a in nomi if len(fonti[a]) > 1))})')
senza_emu = sum(r['gruppo'] == 'C1' and r['zona'] == 'fuori' and r['emulatore'] != '1'
                for r in csv.DictReader(open('dati/gruppi-per-azienda.csv'), delimiter=';'))
print(f'C1 fuori senza emulatore nominato (FPGA ammessa): {senza_emu}')
