#!/usr/bin/env python3
"""K3 - conti sui numeri letti nelle fonti (ogni conto in due modi).
Cosa si conta: rapporti di crescita citati nelle pagine K3xxx, per controllare che le frasi
"N volte" delle fonti siano coerenti con i numeri assoluti che le stesse fonti danno.
Nessun numero inventato: ogni ingresso ha la sua fonte. Le ipotesi sono marcate IPOTESI.
"""
from fractions import Fraction as F

dati = {
    # nome: (nuovo, vecchio, fonte)
    "Palo Alto: vulnerabilita' trovate in un mese (maggio 2026) vs mese tipico": (75, 5, "K3021"),
    "Mozilla: bug Firefox corretti ad aprile 2026 vs media mensile 2025": (423, 21.5, "K3021"),
    "Mozilla: aprile vs marzo 2026": (423, 76, "K3021"),
    "Bank of America: persone sulle patch (3000 interne + 1000 contractor) vs 3000": (4000, 3000, "K3054/K3055"),
    "CVE pubblicati: 2026 (fino a nov) vs 2025 intero": (100000, 48000, "K3038 (Bressers) / K3035 (Cogent, 'more than 48,000')"),
    "MotherDuck: query agenti vs umani (mese)": (29, 1, "K3024"),
    "MotherDuck: righe lette mediana umano vs agente": (200000, 7000, "K3024"),
    "MotherDuck: pausa tra query umano vs agente (s)": (60, 4, "K3024"),
    "Revefi: dashboard Cortex prima settimana produzione vs test ($/settimana)": (4000, 200, "K3030"),
    "BCG (via PYMNTS): costo migrazione crittografica affrettata vs ordinata (mld $)": (25, 12, "K3060"),
    "Tunguz: affitto GPU B200 set 2026 vs set 2025 ($/ora)": (8.08, 4.40, "K3016"),
    "Atomico: investimenti Europa 2026 vs 2025 (mld $)": (81, 50, "K3002"),
}

print(f"{'conto':80s} {'modo1 (div)':>12s} {'modo2 (frazione)':>16s} fonte")
for nome, (a, b, fonte) in dati.items():
    m1 = a / b
    m2 = float(F(str(a)) / F(str(b)))
    assert abs(m1 - m2) < 1e-9
    print(f"{nome:80s} {m1:12.2f} {m2:16.2f} {fonte}")

# Controllo frase "about four times" (K3023): NVD ottobre 2026 ~17.500 -> ottobre 2025 implicito
nvd_ott26 = 17500
print("\nNVD ottobre 2025 implicito da 'about four times' (K3023):", nvd_ott26 / 4, "| modo2:", nvd_ott26 * F(1, 4))
# Microsoft: 'more than 1,200 ... nearly 20 times' (K3038) -> stesso mese 2025 implicito
print("Microsoft nov 2025 implicito da 1200/20 (K3038):", 1200 / 20, "| modo2:", float(F(1200) * F(1, 20)))
# Quota contractor sul totale BofA
print("BofA quota contractor sul totale:", round(1000 / 4000 * 100, 1), "% | modo2:", float(F(1000, 4000)) * 100, "%")
# Differenza BCG
print("BCG: costo evitabile con migrazione ordinata (mld $):", 25 - 12, "| modo2:", sum([25, -12]))
