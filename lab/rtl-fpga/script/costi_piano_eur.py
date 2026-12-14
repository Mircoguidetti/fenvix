#!/usr/bin/env python3
"""Costo AWS per fase in euro con IVA 22%, dal listino ufficiale (Price List API, us-east-1, on-demand Linux).
Cosa si conta: solo ore di istanza (sintesi Vivado su m7i.4xlarge, prove su f2.6xlarge / f2.48xlarge).
Non si contano: disco EBS, S3, traffico (piccoli, coperti dal margine del tetto).
Ore = STIMATO (stime del piano). Prezzi = MISURATO dal file del listino. Cambio = RIPORTATO (Banca d'Italia/BCE 10/12/2026).
Fase 3 comprende il passo 3a (2 sintesi brevi da 1,5 h + 4 h di f2.48xlarge). Fase 4 comprende 60 h di r7i.8xlarge
per compilare il SoC grande. Tetti bloccati: sotto, dal caso peggiore del piano v2, senza la prova GPU tolta."""
import csv, math, os, sys
qui = os.path.dirname(os.path.abspath(__file__))
f = os.path.join(qui, "..", "dati", "listino-14-12", "prezzi_price_list_api.csv")
p = {r["istanza"]: float(r["usd_ora"]) for r in csv.DictReader(open(f))}
CAMBIO = 1.0855   # dollari per 1 euro
IVA = 1.22
fasi = {
  "1": [],
  "2": [],
  "3": [("m7i.4xlarge", 30*6 + 2*1.5), ("f2.6xlarge", 60), ("f2.48xlarge", 4)],
  "4": [("m7i.4xlarge", 20*8), ("f2.48xlarge", 30), ("r7i.8xlarge", 60)],
  "5": [("f2.6xlarge", 40), ("f2.48xlarge", 5)],
  "6": [("f2.48xlarge", 10)],
}
tot_usd = tot_eur = 0
print("fase,usd_stimato,eur_iva_stimato")
for k, v in fasi.items():
  usd = sum(p[i]*h for i, h in v)
  eur = usd / CAMBIO * IVA
  tot_usd += usd; tot_eur += eur
  print(f"{k},{usd:.2f},{eur:.2f}")
print(f"totale,{tot_usd:.2f},{tot_eur:.2f}")

# Tetti bloccati per fase: caso peggiore del piano v2 (commit 0c58f84, tetto_euro.py: ore massime, disco gp3, IPv4, S3),
# in dollari senza IVA, convertiti qui con lo stesso cambio e IVA.
tetti_v2 = {"3 (con 3a)": 551.59, "4": 1113.95, "5": 248.10, "6": 254.17, "S3 12 mesi": 13.80}
print("\nfase,tetto_usd_senza_iva,tetto_eur_iva")
t = 0
for k, v in tetti_v2.items():
  e = v / CAMBIO * IVA; t += e
  print(f"{k},{v:.2f},{e:.2f}")
print(f"totale,{sum(tetti_v2.values()):.2f},{t:.2f}")

# Riserva per le catene di alternative: somma voce per voce, solo ore di istanza (stesso metodo dei costi stimati).
catene = [("fase1 E r7i.8xlarge 10 h", "r7i.8xlarge", 10), ("3a F f2.12xlarge 4 h", "f2.12xlarge", 4),
          ("fase3 B 5 sintesi x 12 h", "m7i.4xlarge", 60), ("fase3 C 5 sintesi x 12 h", "m7i.4xlarge", 60),
          ("fase3 D 10 sintesi x 12 h", "m7i.4xlarge", 120), ("fase4 E f2.48xlarge 15 h", "f2.48xlarge", 15),
          ("fase5 D f2.6xlarge 45 h", "f2.6xlarge", 45), ("fase6 C f2.48xlarge 10 h", "f2.48xlarge", 10)]
p.setdefault("f2.12xlarge", 3.96)  # RIPORTATO: listino 14/12 (prezzi_aws_14-12.txt), non nel file della Price List API
print("\nvoce_riserva,usd,eur_iva")
ris = 0
for n, i, h in catene:
  e = p[i]*h / CAMBIO * IVA; ris += e
  print(f"{n},{p[i]*h:.2f},{e:.2f}")
print(f"riserva,,{ris:.2f}")
print(f"tetto totale con riserva,,{t + ris:.2f}")
