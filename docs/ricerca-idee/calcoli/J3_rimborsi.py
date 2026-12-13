#!/usr/bin/env python3
"""J3 - rimborsi dei dazi USA. Cosa vendiamo e a chi: un programma che trova i dazi rimborsabili
(drawback, correzioni/protest, residui IEEPA) per importatori USA medi, pagato a percentuale del rimborso.
Si contano solo: dazi pagati dagli importatori USA, rimborsi di dazi, commissioni pagate per ottenerli.
Dati: J3-dati/fy.csv e J3-dati/m.csv (Treasury MTS Tabella 4 via datahub, fonte J3044).
Ipotesi marcate IPOTESI; numeri dei venditori marcati VENDITORE.
"""
import csv, pathlib
D = pathlib.Path(__file__).resolve().parent / "J3-dati"
fy = {int(r["fiscal_year"]): r for r in csv.DictReader(open(D / "fy.csv"))}
m = list(csv.DictReader(open(D / "m.csv")))
B = 1e9
g = lambda r, k: float(r[k]) / B

# 1) Dazi: ritmo attuale (media lorda apr-ott 2026 x 12) contro FY2024
rec = [r for r in m if "2026-04" <= r[next(iter(r))] <= "2026-10"]
col_month = next(iter(m[0]))
rec = [r for r in m if "2026-04" <= r[col_month] <= "2026-10"]
ritmo = sum(g(r, "gross_usd") for r in rec) / len(rec) * 12
fy24 = g(fy[2024], "gross_usd")
fattore = ritmo / fy24
base_ref = sum(g(fy[y], "refunds_usd") for y in range(2014, 2025)) / 11
print(f"Dazi lordi FY2024: {fy24:.1f} mld$; ritmo apr-ott 2026: {ritmo:.1f} mld$/anno; fattore {fattore:.2f}x")
print(f"Rimborsi 'normali' (tutti i tipi) media FY2014-2024: {base_ref:.2f} mld$/anno; FY2026: {g(fy[2026],'refunds_usd'):.1f} mld$")

# 2) Metodo A: quota drawback sui dazi (Pax, VENDITORE: ~4 mld$ su ~100 mld$ = 4%) applicata al ritmo attuale
quota = 4 / 100
dbk_A = ritmo * quota
# IPOTESI: una parte dei dazi nuovi e' Section 232 (non rimborsabile): tolgo 25% come margine prudente
dbk_A_prud = dbk_A * 0.75
# 3) Metodo B: Charter ~1 mld$/anno = 30% del mercato (Pax, VENDITORE) -> mercato drawback, scalato col fattore dazi
dbk_B = 1 / 0.30 * fattore * 0.75
for nome, v in [("A (quota 4% sui dazi)", dbk_A_prud), ("B (Charter 30%)", dbk_B)]:
    print(f"Metodo {nome}: rimborsi drawback/anno ~ {v:.1f} mld$; commissioni al 10%: {v*0.10:.2f}, al 20%: {v*0.20:.2f}, al 30%: {v*0.30:.2f} mld$")

# 4) Cliente tipo (IPOTESI: importatore medio, 2 M$ di dazi/anno, 20% della merce esportata o distrutta)
dazi, quota_exp, fee = 2.0e6, 0.20, 0.20
rimborso = dazi * quota_exp * 0.99
print(f"Cliente tipo: rimborso {rimborso/1e3:.0f} k$/anno; commissione 20% = {rimborso*fee/1e3:.0f} k$/anno")
# secondo modo: Pax (VENDITORE) '3-5% delle vendite' per marchi e-commerce < 50 M$; IPOTESI vendite 20 M$
for p in (0.03, 0.05):
    print(f"  controllo Pax {p:.0%} di 20 M$ vendite: rimborso {20e6*p/1e3:.0f} k$, commissione 20% {20e6*p*fee/1e3:.0f} k$")

# 5) IEEPA: quanto resta (J3001: 134,7 mld$ accettati in CAPE a set 2026; J3006: ~7% = ~11 mld$ liquidati in via definitiva)
resto = 166 - 134.7
print(f"IEEPA non ancora in CAPE a set 2026: ~{resto:.1f} mld$; di cui liquidati in via definitiva ~{166*0.07:.1f} mld$ (via causa/classe)")
