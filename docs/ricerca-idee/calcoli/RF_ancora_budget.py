#!/usr/bin/env python3
"""Revisione S giro 4 (rilievo G4-M4) - METODO 1, formula chiusa. Uso: python3 -I RF_ancora_budget.py
Cosa vendiamo e a chi: software per provider KVM medi (candidato 1, livelli DRAM+NVMe). Cosa si conta: SOLO i GB
(A) di RAM vendibile in piu' nel VPS medio (p = 0,90, 100 server x 512 GB) nel "caso 2" di S3 sez. 6.2
(rallentamento ammesso fisso), al variare del disco su cui si FISSA il rallentamento (l'"ancora" D0).
Stesso modello di S3_pareggio_D.py: a = 1, S_n = 18,2 us, K = 30% al disco D0; budget B = (S_n + D0) x (-ln 0,7);
al disco D: K' = 1 - exp(-B / (S_n + D)); (A) = 0,90 x 51.200 x K'/(1-K'); a noi 25% di 17,97 euro/GB/anno.
S3 usa D0 = 25 us (nessuna fonte per la scelta). Qui D0 = 25 / 60 / 80 / 90 us."""
import math
SN, P, NC, PREZZO = 18.2, 0.90, 100 * 512, 5.99 / 4 * 12
DS = (6, 25, 60, 80, 120)
print("(A) VPS medio in GB [a noi euro/anno], caso 2, ancora D0 -> righe; disco D del provider -> colonne")
print("D0 \\ D " + "".join(f"{d:>22}" for d in DS))
for d0 in (25, 60, 80, 90):
    b = (SN + d0) * -math.log(0.7)
    cel = []
    for d in DS:
        k = 1 - math.exp(-b / (SN + d))
        a = P * NC * k / (1 - k)
        cel.append(f"{a:9,.0f} [{a * PREZZO * 0.25:9,.0f}]")
    print(f"{d0:6} " + "".join(f"{c:>22}" for c in cel))
