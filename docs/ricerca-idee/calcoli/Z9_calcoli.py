#!/usr/bin/env python3
"""Z9 - calcoli per osservabilita' e sicurezza degli agenti (14/12/2026).
Cosa vendiamo e a chi: valutazione/osservabilita'/controllo degli agenti AI, installati o qualificati
per clienti europei regolati (PA italiana, Stato francese, sanita' tedesca, banche UE).
Ogni numero ha la fonte accanto. Rifatto in modo indipendente in Z9_calcoli.awk.
"""
from datetime import date

def mesi(a, b):
    return (b.year - a.year) * 12 + (b.month - a.month)

print("## 1. ARR di Arize ricavato dalla guida di Dynatrace (deduzione)")
# Z9009 r.205-216: guida ARR FY27 alzata di 34 M$ al punto medio (as reported), +200 bps a cambi costanti;
# r.203: nuovo vento contrario dei cambi di circa 6 M$ in piu' sull'ARR. Z9008 r.28: Arize = circa +200 bps.
delta_guida = 34.0
cambi_extra = 6.0
metodo_a = delta_guida + cambi_extra
print(f"  metodo A (variazione guida + cambi): {delta_guida:.0f} + {cambi_extra:.0f} = {metodo_a:.0f} M$")
# metodo B: 200 bps sulla base FY26. Base FY26 = punto medio guida FY27 / (1 + crescita as reported media)
pm = (2393 + 2413) / 2          # Z9009 r.205-216
cresc = (0.165 + 0.175) / 2     # as reported
base_fy26 = pm / (1 + cresc)
metodo_b = 0.02 * base_fy26
print(f"  metodo B: base FY26 = {pm:.0f}/(1+{cresc:.3f}) = {base_fy26:.0f} M$; 2% = {metodo_b:.1f} M$")
prezzo, cassa = 915.0, 815.0    # Z9008 r.25
for nome, v in (("A", metodo_a), ("B", metodo_b)):
    print(f"  multiplo prezzo/ARR ({nome}): {prezzo/v:.1f}x ; cassa/ARR: {cassa/v:.1f}x")

print("\n## 2. Quanto tempo ai leader per il prodotto che si paga (mesi)")
eventi = [
    ("W&B: fondazione 2017 -> CoreWeave mag 2025 (Z9001 r.412-423)", date(2017,1,1), date(2025,5,1)),
    ("Arize: fondazione 2020 -> chiusura Dynatrace 1/10/2026 (Z9003 r.82; Z9009 r.67)", date(2020,1,1), date(2026,10,1)),
    ("Galileo: fondazione 2021 -> Cisco apr 2026 (Z9001 r.473; Z9018 r.55)", date(2021,1,1), date(2026,4,9)),
    ("LangChain: ott 2022 -> serie C nov 2026 (Z9001 r.437; Z9016 r.33)", date(2022,10,1), date(2026,11,13)),
    ("Langfuse: YC inizio 2023 -> v3 stabile dic 2024 (Z9019 r.7,13)", date(2023,1,1), date(2024,12,9)),
    ("Langfuse: YC inizio 2023 -> v4 sul cloud inizio 2026 (Z9020 r.15)", date(2023,1,1), date(2026,1,1)),
    ("Langfuse: YC inizio 2023 -> acquisto ClickHouse 16/1/2026 (Z9005 r.55)", date(2023,1,1), date(2026,1,16)),
    ("Braintrust: ago 2023 -> serie B feb 2026 (Z9001 r.123)", date(2023,8,1), date(2026,2,1)),
    ("Noma: 2023 -> serie B 31/7/2025 (Z9013 r.40-42)", date(2023,1,1), date(2025,7,31)),
]
vals = []
for n, a, b in eventi:
    m = mesi(a, b); vals.append(m)
    print(f"  {n}: {m} mesi")
vals.sort()
print(f"  minimo {vals[0]}, mediana {vals[len(vals)//2]}, massimo {vals[-1]} mesi")

print("\n## 3. Prezzi a listino (per 1.000 unita')")
dd = 160 / 100_000 * 1000       # Z9001 r.508: 160 $/mese fino a 100K span
lf = 8 / 100_000 * 1000         # Z9026 r.600: 8 $ ogni 100k unita' (fascia 100k-1M)
print(f"  Datadog LLM Obs: {dd:.2f} $ per 1.000 span; Langfuse Cloud: {lf:.2f} $ per 1.000 unita'; rapporto {dd/lf:.0f}x")
print("  (unita' diverse: span contro trace/osservazione/punteggio: confronto solo indicativo)")

print("\n## 4. Multipli di valutazione")
print(f"  LangChain 1,25 G$ / 16 M$ ARR (lug 2025) = {1250/16:.0f}x (Z9016 r.59-64)")
print(f"  Braintrust 150 -> 800 M$ in 16 mesi = {800/150:.1f}x (Z9001 r.580-590)")

print("\n## 5. PA italiana: valore dei progetti IA censiti (deduzione)")
progetti, medio = 120, 3.2      # Z3052 r.39, r.335
print(f"  120 progetti x 3,2 M EUR = {progetti*medio:.0f} M EUR (valore complessivo, 45 enti, non annuo)")
for quota in (0.01, 0.03, 0.05):
    print(f"  ipotesi (NON verificata) quota per valutazione/controllo {quota:.0%}: {progetti*medio*quota:.1f} M EUR")

print("\n## 6. Stato francese, SecNumCloud (Z3050 r.50-52; Z3026 r.258)")
print(f"  55 M EUR di ordini UGAP; sovrapprezzo 20-50% -> parte 'sovranita'' {55*0.2/1.2:.1f}-{55*0.5/1.5:.1f} M EUR")

print("\n## 7. C5:2026 (Z9044 r.198): 168 criteri base, 462 sottocriteri -> ")
print(f"  {462/168:.2f} sottocriteri per criterio; obbligo dal 1/6/2027 = {mesi(date(2026,12,14), date(2027,6,1))} mesi da oggi")
