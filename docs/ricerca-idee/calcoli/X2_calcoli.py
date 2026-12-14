#!/usr/bin/env python3
"""X2 (GPU e materiali): conti sui numeri letti nelle fonti. Ogni riga dice cosa si conta e da dove viene.
Rifatto in modo indipendente in X2_calcoli.awk."""

# 1) SF Compute: due contratti B300 da 122,5 M$ ciascuno, 36 mesi [X2001]
contr = 2 * 122.5          # M$, valore di contratto (non ricavo a bilancio)
mesi = 36
print(f"SFC valore contratti totale M$: {contr:.1f}")
print(f"SFC valore contratti per anno M$: {contr/mesi*12:.2f}")

# 2) Rivendita: cliente che compra 100.000 $ ne recupera 25.000 [X2001]; commissione ~10% per transazione [B025]
spesa = 100_000
recupero = 0.25 * spesa
fee = 0.10
print(f"Rivendita: recupero cliente $: {recupero:.0f}")
print(f"Rivendita: incasso piattaforma su 100k di spesa $: {recupero*fee:.0f} ({recupero*fee/spesa*100:.1f}% della spesa)")

# 3) Runpod ARR: 120 M$ (gen 2026) [X2070] -> 325 M$ (ott 2026) [X2069]
print(f"Runpod crescita ARR gen->ott 2026 (volte): {325/120:.2f}")

# 4) Scimplify: run rate 200 M$, USA 60 M$, valutazione 250 M$ post [X2061, X2062]
print(f"Scimplify quota USA: {60/200*100:.0f}%")
print(f"Scimplify valutazione / run rate: {250/200:.2f}")

# 5) GPU in UE: 1.000 ore H100 su AWS eu-central-1 = 12.300 $; spot neocloud 1,30 $/h [X2072]
aws = 12_300 / 1_000
spot = 1.30
print(f"H100 AWS Francoforte $/h: {aws:.2f}; rapporto con spot neocloud: {aws/spot:.2f}x")

# 6) USD.AI: finanziamento fino all'80% del costo, minimo ~5 M$ di prestito [X2031]
ltv = 0.80
min_loan = 5.0
print(f"USD.AI: costo minimo del cluster per un prestito da 5 M$ (M$): {min_loan/ltv:.2f}; capitale proprio minimo (M$): {min_loan/ltv*(1-ltv):.2f}")

# 7) Broker di trasformatori: +12-15% sul costo di fabbrica [X2022]
for m in (0.12, 0.15):
    print(f"Broker trasformatori: su 1 M$ di fabbrica il broker incassa $ {1_000_000*m:.0f}")

# 8) Epoka: patrimonio 144.454 migliaia di DKK a ~6,5 DKK/$ [X2012]
print(f"Epoka patrimonio M$: {144_454/6.5/1000:.1f}")
