#!/usr/bin/env python3
"""W1: conti del tema W1 (costi cloud). Ogni numero ha la fonte accanto.
Cosa si conta: prezzi pubblici per vCPU al mese di chi vende ottimizzazione del runtime/JVM,
prezzo pagato per Spot, e il tetto delle commissioni sugli impegni (Savings Plan) di OVHcloud Public Cloud."""
ORE_MESE = 730  # ore medie in un mese (365*24/12)

print("1) Prezzi per vCPU al mese (listini pubblici)")
granulate = [(8640.0, 1000), (129600.0, 15000), (432000.0, 50000)]  # W1016: $/mese, vCPU max
for prezzo, vcpu in granulate:
    print(f"   Granulate {vcpu} vCPU: {prezzo/vcpu:.2f} $/vCPU/mese")
azul = 0.075 / 2 * ORE_MESE   # W1032: 0,075 $/h su t2.medium (2 vCPU)
pepper = 0.02 * ORE_MESE      # W1036: 0,02 $/vCPU/h
kubex = 1.0                   # V2016: 1 $/vCPU/mese (rightsizing K8s, confronto)
print(f"   Azul Prime: {azul:.2f} $/vCPU/mese; Pepperdata: {pepper:.2f} $/vCPU/mese; Kubex: {kubex:.2f}")

print("2) Prezzo pagato per Spot (NetApp 10-K FY2025, W1008)")
anticipo, max_eventuale, eventuale_iscritto = 70, 49, 20
print(f"   minimo incassato {anticipo} M$, iscritto {anticipo+eventuale_iscritto} M$, massimo {anticipo+max_eventuale} M$")

print("3) Tetto commissioni sugli impegni OVHcloud Public Cloud (tutti i venditori, l'anno)")
ricavi = 255.1  # M EUR, Public Cloud FY2026 (W1034)
basso = dict(calcolo=0.40, stabile=0.50, sconto=0.15, quota=0.20)   # ipotesi Claude + D038 (15%) + G3031
alto = dict(calcolo=0.70, stabile=0.80, sconto=0.30, quota=0.30)    # ipotesi Claude + D038 (30%) + G3028/G3055
for nome, s in (("basso", basso), ("alto", alto)):
    risparmio = ricavi * s["calcolo"] * s["stabile"] * s["sconto"]
    print(f"   {nome}: risparmio {risparmio:.1f} M EUR/anno, commissioni {risparmio*s['quota']:.2f} M EUR/anno")

print("4) Esempio di un cluster Hadoop/Kafka su VM (ipotesi Claude: 100 nodi x 32 vCPU)")
vcpu = 100 * 32
for nome, p in (("Granulate", 8.64), ("Pepperdata", pepper), ("Azul Prime", azul)):
    print(f"   {nome}: {vcpu*p*12/1000:.0f} k$/anno")
