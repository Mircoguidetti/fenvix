#!/usr/bin/env python3
"""Y1 - conti sui numeri pubblici di MEXT (tutti numeri del venditore).
Cosa si conta:
 A) prezzo MEXT 3,99 $/GB/anno [RV002, Y1018] in $/GB-mese;
 B) prezzo implicito nella slide SDC25 [Y1014]: "MEXT Revenue Approximate" / memoria totale, in $/GB-mese e $/GB-anno;
 C) deployment interno AMD [Y1016]: 601 k$ contro 3,3 M$ per 58 TB -> risparmio % e $/GB;
 D) white paper Azure [Y1003]: 0,6029 / 0,4314 jobs/ora -> aumento %.
Metodo 1: formule dirette.
"""
A = 3.99
print(f"A) 3.99 $/GB/anno = {A/12:.4f} $/GB-mese")
rows = [(256, 160), (512, 325), (1024, 650), (4096, 2600)]  # GB, $/mese [Y1014]
for gb, rev in rows:
    m = rev / gb
    print(f"B) {gb} GB: {rev} $/mese -> {m:.4f} $/GB-mese = {m*12:.2f} $/GB-anno (sulla memoria totale)")
cost, alt, tb = 601_000, 3_300_000, 58
gb = tb * 1000
print(f"C) risparmio = {1 - cost/alt:.4f}; MEXT {cost/gb:.2f} $/GB; DRAM equivalente {alt/gb:.2f} $/GB (TB decimali)")
print(f"D) aumento throughput = {0.6029/0.4314 - 1:.4f}")
