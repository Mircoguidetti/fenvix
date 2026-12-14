#!/usr/bin/env python3
"""T1: quanto costa al GB la DDR4 server usata (eBay, tutte le inserzioni "Used" da 32 GB in su, estratte da T1_estrai.py) contro la DDR5 nuova
(Hostinger: 64 GB DDR5 "more than 3.000 EUR", fonte K2062 r.102), e prezzo massimo di una scheda CXL da 8 RDIMM
da 64 GB (512 GB) perché DDR4 usata + scheda costi al GB quanto la DDR5.
Cambio 1 EUR = 1,0855 USD: riferimento BCE del 10/12/2026, fonti/tre-idee-14-12/C10-cambi-bdi-20261210.txt r.194-195.
Uso: python3 -I T1_ddr4_cxl.py T1_ddr4_cxl.dati
"""
import statistics, sys
righe = [l.split() for l in open(sys.argv[1]) if l.strip() and not l.startswith("#")]
pg = sorted(float(p) / float(c) for c, p, _ in righe)
print(f"inserzioni: {len(pg)}")
print(f"DDR4 usata USD/GB: min {pg[0]:.2f} mediana {statistics.median(pg):.2f} max {pg[-1]:.2f}")
ddr5_eur = 3000 / 64
print(f"DDR5 nuova EUR/GB (limite basso): {ddr5_eur:.2f}")
for cambio in (1.0855,):
    d5 = ddr5_eur * cambio
    for nome, d4 in (("min", pg[0]), ("mediana", statistics.median(pg)), ("max", pg[-1])):
        print(f"cambio {cambio:.4f}: DDR5 {d5:.2f} USD/GB; DDR4 {nome} {d4:.2f}; rapporto {d5/d4:.1f}x; "
              f"scheda pareggio 512 GB: {512*(d5-d4):.0f} USD")
