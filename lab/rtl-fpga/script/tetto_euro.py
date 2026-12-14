"""Tetto UNICO in euro, IVA compresa, per tutto il piano FPGA (fasi 1-6 e piani B).
Prezzi: listino ufficiale AWS (Price List Bulk API, us-east-1, 11/12/2026): m7i.4xlarge 0,8064; f2.6xlarge 1,98;
f2.12xlarge 3,96; f2.48xlarge 15,84; r7i.8xlarge 2,1168; g6.xlarge 0,8048 $/h; EBS gp3 0,08 $/GB-mese; S3 0,023 $/GB-mese.
Regione: SOLO us-east-1 (a Francoforte le stesse ore costano di piu': tetto_francoforte.py).
IPv4 pubblico 0,005 $/h (blog AWS). Dominio .com su Route 53: 16 $ (revisione CEO v2, da rileggere sul listino).
IVA AWS Italia 22% con o senza partita IVA (tabella AWS EMEA). Cambio 1,0820 $/EUR (Banca d'Italia, 11/12/2026).
Ore: tetto = caso peggiore (sintesi doppie, ore FPGA x1,5), piani B = ore in piu' scritte nel piano (riserva).
Ogni macchina accesa: 300 GB gp3 + 1 IPv4 per ogni ora."""
P = {"f2.12": 3.96, "sint": 0.8064, "f2.6": 1.98, "f2.48": 15.84, "r7i": 2.1168, "g6": 0.8048}
ORA_EXTRA = 300 * 0.08 / 730 + 0.005
voci = [  # (gruppo, nome, tipo, ore)
    ("fase 3", "3a: 2 sintesi del circuito di misura x 1,5 h", "sint", 3),
    ("fase 3", "3a: misura su 8 FPGA", "f2.48", 4),
    ("fase 3", "sintesi del core 30 x 12 h", "sint", 360),
    ("fase 3", "prove su 1 FPGA", "f2.6", 90),
    ("fase 4", "sintesi 20 x 16 h", "sint", 320),
    ("fase 4", "SoC grande compilato su r7i.8xlarge", "r7i", 60),
    ("fase 4", "prove su 8 FPGA", "f2.48", 45),
    ("fase 5", "prove su 1 FPGA", "f2.6", 60),
    ("fase 5", "prove su 8 FPGA", "f2.48", 8),
    ("fase 6", "demo e prove", "f2.48", 15),
    ("piani B", "fase 2 B3: prova GPU", "g6", 20),
    ("piani B", "fase 3 B1/B2: 10 sintesi x 12 h", "sint", 120),
    ("piani B", "fase 3 B1/B2: prove", "f2.6", 30),
    ("piani B", "3a B2: misura su f2.12xlarge", "f2.12", 4),
    ("piani B", "fase 3 B3: 5 sintesi x 12 h (istruzioni in HBM)", "sint", 60),
    ("piani B", "fase 4 B1: nuova misura", "f2.48", 15),
    ("piani B", "fase 5 B1: prove", "f2.6", 45),
    ("piani B", "fase 6 B2: prove", "f2.48", 10),
]
fissi = [("fase 6", "dominio .com 1 anno", 16.0), ("tutto", "S3 50 GB x 12 mesi", 50 * 0.023 * 12)]
tot = {}
for g, n, k, h in voci:
    c = h * (P[k] + ORA_EXTRA); tot[g] = tot.get(g, 0) + c
for g, n, c in fissi: tot[g] = tot.get(g, 0) + c
usd = sum(tot.values())
for g, c in tot.items(): print(f"{g:8} {c:9.2f} $")
print(f"totale senza IVA {usd:.2f} $; con IVA 22% {usd*1.22:.2f} $; in euro {usd*1.22/1.0820:.2f} EUR")
