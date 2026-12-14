#!/usr/bin/env python3
"""Revisione U2 giro 3 - controllo delle pratiche di drawback all'anno (rilievo M2).
Cosa si conta: dollari di drawback chiesti all'anno secondo il conteggio GAO, confrontati con il chiesto
ufficiale 2018; rapporto tra i due conteggi di pratiche usati dalla scheda.
Dati: GAO "over 35,000" pratiche, "$2 billion", "since ... February 24, 2018" fino al "August 23, 2019"
[U2024:164-165]; chiesto 2018 1.250.507.327 $ [U4022:139]; CBP PRA 2018: 50.836 pratiche [U6015:159].
"""
from datetime import date
giorni = (date(2019, 8, 23) - date(2018, 2, 24)).days
gao_n, gao_usd = 35_000, 2.0e9
chiesto18 = 1_250_507_327
pra = 50_836
usd_anno = gao_usd / giorni * 365
n_anno = gao_n / giorni * 365
print(f"giorni {giorni}; GAO pratiche/anno {n_anno:,.0f}; GAO dollari/anno {usd_anno/1e9:.3f} mld$")
print(f"GAO dollari/anno diviso chiesto 2018: {usd_anno/chiesto18:.2f}")
print(f"PRA 2018 / GAO pratiche/anno: {pra/n_anno:.2f}")
print(f"pratica media: GAO {gao_usd/gao_n:,.0f} $; chiesto 2018 / PRA {chiesto18/pra:,.0f} $")
