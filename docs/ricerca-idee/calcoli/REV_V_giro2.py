#!/usr/bin/env python3
"""Revisione V giro 2 - ricalcoli del revisore. Uso: python3 -I REV_V_giro2.py
Cosa si conta (V2 idea 1: software per scan/studi EHUB, venduto a collettivi di aziende nei Paesi Bassi;
V3 idea D: pratica rimborso CONAI export per PMI italiane):
 1) tetto per hub nuovo con scan+studio: art. 4.16.3 lid 2 (RE001 r.108-111): la scan conta solo per il MINIMO
 2) mercato delle scan (costi 'hoofdzakelijk' rekentools, RE001 r.746-751) se il fondo va per il 40% in scan
 3) contributo CONAI medio con i valori in vigore dal 1/10/2026 (V4005 r.97, r.103) contro quelli usati
"""
fondo = 9.6e6
for nome, tetto in (("tetto 42.000 (scheda)", 42000), ("tetto 42.000 + scan 8.500 (RE001)", 50500)):
    print(f"1) {nome}: hub nuovi finanziabili al massimo importo = {fondo/tetto:.0f}")
for quota_scan in (0.10, 0.15):           # IPOTESI: quota del fondo che va in scan
    for contributo in (5000, 8500):
        n = fondo * quota_scan / contributo
        print(f"2) {quota_scan:.0%} del fondo in scan da {contributo}: {n:.0f} scan, {fondo*quota_scan/1e6:.2f} M EUR di contributi")
vecchi = {"vetro": 40, "carta": 45, "B12": 228, "B22": 724}
nuovi = {"vetro": 40, "carta": 45, "B12": 304, "B22": 856}
MIX = {"vino": {"vetro": .85, "carta": .13, "B22": .02}, "secco": {"carta": .70, "B22": .30},
       "PET": {"B12": .75, "carta": .20, "B22": .05}}
for k, m in MIX.items():
    a = sum(vecchi[x] * q for x, q in m.items()); b = sum(nuovi[x] * q for x, q in m.items())
    print(f"3) {k}: CAC medio {a:.0f} -> {b:.0f} EUR/t ({b/a-1:+.0%})")
