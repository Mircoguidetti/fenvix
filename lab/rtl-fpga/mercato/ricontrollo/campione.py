#!/usr/bin/env python3
"""Campione casuale (seme fisso 20261219) per il ricontrollo delle fonti: 12 aziende C1 fuori dalla Cina, con le loro
prove UVM o simulatore a pagamento; 15 aziende D1 fuori dalla Cina da cercare di nuovo.
Uso (da lab/rtl-fpga/mercato): python3 -I ricontrollo/campione.py"""
import csv, random
g = list(csv.DictReader(open('dati/gruppi-per-azienda.csv'), delimiter=';'))
p = list(csv.DictReader(open('dati/prove.csv'), delimiter=';'))
r = random.Random(20261219)
# campione estratto il 19/12 dalle 81 C1 di allora; FuriosaAI è passata in C1 dopo (giro 6, regola sugli esempi):
# la tolgo per rifare lo stesso campione
c1 = sorted(x['azienda'] for x in g if x['gruppo'] == 'C1' and x['zona'] == 'fuori' and x['azienda'] != 'FuriosaAI')
d1 = sorted(x['azienda'] for x in g if x['gruppo'] == 'D1' and x['zona'] == 'fuori')
print(f'C1 fuori: {len(c1)}; D1 fuori: {len(d1)}')
for a in r.sample(c1, 12):
    fonti = sorted({(y['strumento'], y['fonte']) for y in p if y['azienda'] == a and y['valore'] == '1' and y['strumento'] in ('uvm', 'sim_comm')})
    print('C1;' + a + ';' + ' | '.join(f'{s}:{f}' for s, f in fonti))
for a in r.sample(d1, 15):
    print('D1;' + a)
