#!/usr/bin/env python3
"""Estrae da fonti/cxl-ddr4-14-12/ebay_ddr4_rdimm.txt le inserzioni con prezzo "Used" e taglio >= 32 GB.
Il nome del modulo è la riga che segue "NRank N"; il taglio è il primo "NN GB", "NNgb" o "NNG" nel nome.
Esclusa la r.93 (Samsung M393A4K40CB2): il nome non scrive il taglio.
Uso: python3 -I T1_estrai.py ../fonti/cxl-ddr4-14-12/ebay_ddr4_rdimm.txt > T1_ddr4_cxl.dati
"""
import re, sys
righe = open(sys.argv[1]).read().split("\n")
print("# capacita_GB prezzo_usato_USD riga_prezzo (generato da T1_estrai.py; riga del nome subito dopo 'NRank N')")
nome, cap = None, None
for i, l in enumerate(righe, 1):
    if re.fullmatch(r"\d+Rank \d+", l.strip()):
        nome = righe[i] if i < len(righe) else ""
        m = re.search(r"(\d+)\s*GB?\b", nome, re.I)
        cap = int(m.group(1)) if m else None
        continue
    m = re.match(r"\$([\d,.]+) Used", l)
    if m and cap and cap >= 32:
        print(cap, m.group(1).replace(",", ""), f"r{i}")
