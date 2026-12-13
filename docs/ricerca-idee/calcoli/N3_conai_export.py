# N3 - Rimborso/esenzione CONAI sugli imballaggi esportati: valore per un esportatore tipo e pool (ipotesi).
# Cosa si conta: contributo ambientale CONAI (CAC) pagato su imballaggi che poi escono dall'Italia con la merce.
# CAC dal 1/1/2026 [N3061]: carta fascia 1 45 EUR/t; plastica B1.1 219, B2.1 611, A1.1 40; legno 10; acciaio 5; vetro 40.
# Plastica +2,3..+33,3% dal 1/10/2026 [N3030]: NON applicato qui (valori nuovi non letti per fascia).
# Esportatore tipo: tonnellate per materiale e quota export sono IPOTESI (non verificate).
cac = {"carta_f1": 45, "plastica_B1.1": 219, "plastica_B2.1": 611, "plastica_A1.1": 40, "legno": 10, "acciaio": 5}
casi = {
    "piccolo": {"carta_f1": 80, "plastica_B2.1": 10, "legno": 60},
    "medio":   {"carta_f1": 400, "plastica_B1.1": 60, "plastica_B2.1": 40, "legno": 300, "acciaio": 20},
    "grande":  {"carta_f1": 2000, "plastica_B1.1": 300, "plastica_B2.1": 200, "legno": 1500, "acciaio": 100},
}
fee = 0.20  # nostra quota del rimborso (ipotesi)
for nome, t in casi.items():
    tot = sum(q * cac[m] for m, q in t.items())
    for export in (0.4, 0.7):
        rimb = tot * export
        print(f"{nome}: CAC_pagato={tot:.0f} export={export:.1f} rimborsabile={rimb:.0f} nostra_quota={rimb*fee:.0f}")
# Pool nazionale (solo ipotesi): CAC incassato 2025 = 1,216 mld EUR [N3078]
for s in (0.10, 0.20):        # quota del CAC su imballaggi poi esportati (ipotesi)
    for u in (0.3, 0.6):      # quota non richiesta oggi (ipotesi)
        pool = 1216e6 * s * u
        print(f"pool s={s:.2f} u={u:.1f} non_recuperato={pool/1e6:.1f}M nostra_quota20={pool*fee/1e6:.1f}M")
