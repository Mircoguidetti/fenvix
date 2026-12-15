#!/usr/bin/env python3
"""Costi del piano v4, rifatti da capo (non piu per differenza dal v3).
Cosa si conta: ore di istanza AWS us-east-1 on-demand, in euro con IVA 22%.
Prezzi = MISURATO dal listino Price List API (lab/rtl-fpga/dati/listino-14-12/); f2.12xlarge 3,96 $/h RIPORTATO
(listino 14/12). Cambio 1,0855 RIPORTATO (BCE 10/12/2026). Ore = STIMATO.
Cambi rispetto al v3 (dai rilievi gstack del 15/12):
 - sintesi Vivado a 11 h l'una (centro dell'intervallo 6-16 h del piano) invece di 6 h (fase 3) e 8 h (fase 4);
 - simulazione della CL con il kit AWS: Vivado gratuito (livello BASIC) non ha la VU47P (RIPORTATO, AMD UG973),
   quindi si fa su m7i.4xlarge: 5 h nella 3a, 10 h nella fase 3 (circa 1 h per prova compresa la compilazione
   degli IP della shell, 5 e 10 prove);
 - la misura 3a e la fase 3 sono separate nella tabella (prima erano sommate).
Tetto per fase = caso peggiore: sintesi a 16 h (anche nelle catene), tutte le altre ore x 1,5, piu 10% per disco, IPv4 e S3;
stessa regola anche per le fasi 5 e 6 (ore di FPGA x 1,5, +10%)."""
import csv, os
qui = os.path.dirname(os.path.abspath(__file__))
p = {r["istanza"]: float(r["usd_ora"]) for r in csv.DictReader(open(os.path.join(qui, "..", "dati", "listino-14-12", "prezzi_price_list_api.csv")))}
p["f2.12xlarge"] = 3.96
CAMBIO, IVA = 1.0855, 1.22
eur = lambda usd: usd / CAMBIO * IVA
def fasi(sint_h, fatt):
    return {
      "3a": [("m7i.4xlarge", (2*1.5 + 5)*fatt), ("f2.48xlarge", 4*fatt)],
      "3":  [("m7i.4xlarge", 30*sint_h + 10*fatt), ("f2.6xlarge", 60*fatt)],
      "4":  [("m7i.4xlarge", 20*sint_h), ("f2.48xlarge", 30*fatt), ("r7i.8xlarge", 60*fatt)],
      "5":  [("f2.6xlarge", 40*fatt), ("f2.48xlarge", 5*fatt)],
      "6":  [("f2.48xlarge", 10*fatt)],
    }
cen, peg = fasi(11, 1), fasi(16, 1.5)
print("fase,stimato_eur,tetto_eur")
ts = tt = 0
for k in cen:
    s = eur(sum(p[i]*h for i, h in cen[k]))
    t = eur(sum(p[i]*h for i, h in peg[k])) * 1.10
    ts += s; tt += t
    print(f"{k},{s:.2f},{t:.2f}")
s3 = 15.51                                   # RIPORTATO: S3 12 mesi, piano v3
catene = [("fase1 G r7i.8xlarge 10 h", "r7i.8xlarge", 10),
          ("quota C misura su 1 FPGA f2.6xlarge 4 h", "f2.6xlarge", 4),
          ("quota D f2.12xlarge 4 h", "f2.12xlarge", 4), ("3a F f2.12xlarge 4 h", "f2.12xlarge", 4),
          ("fase3 C 5 sintesi x 16 h", "m7i.4xlarge", 80), ("fase3 D 5 sintesi x 16 h", "m7i.4xlarge", 80),
          ("fase3 E 10 sintesi x 16 h", "m7i.4xlarge", 160), ("fase4 E f2.48xlarge 15 h", "f2.48xlarge", 15),
          ("fase5 D f2.6xlarge 45 h", "f2.6xlarge", 45), ("fase6 C f2.48xlarge 10 h", "f2.48xlarge", 10)]
ris = sum(eur(p[i]*h) for _, i, h in catene)
supporto = eur(29.0)                         # RIPORTATO: Business Support+ minimo 29 $/mese, 1 mese
ris += supporto
print(f"totale_stimato_eur,{ts:.2f}")
print(f"supporto_business_1_mese_eur,{supporto:.2f}")
print(f"riserva_catene_eur,{ris:.2f}")
print(f"tetti_fasi_eur,{tt:.2f}")
print(f"tetto_totale_eur,{tt + s3 + ris:.2f}")
iva = ts - ts / IVA; usd = ts / IVA * CAMBIO
for c in (100, 200, 1200):
    print(f"da_pagare_con_crediti_{c}_usd,{max(0, usd - c) / CAMBIO + iva:.2f}")
