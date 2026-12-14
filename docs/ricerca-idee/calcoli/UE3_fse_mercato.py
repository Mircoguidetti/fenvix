#!/usr/bin/env python3
"""UE3 - calcoli sul candidato "FSE 2.0 per strutture private" (giro 15).
Cosa si conta: (A) quanti ambulatori e laboratori privati accreditati ci sono (OASI 2024, tab. 4.7, dati 2022),
in tutta Italia e nelle tre regioni dove il FSE pesa sull'accreditamento (Lazio, Puglia, Campania) [fonte UE3045, UE3038];
(B) quanto vale un adeguamento FSE per struttura, dai contributi PNRR assegnati in ATS Brescia [fonte UE3071]
(importi lordi IVA 22%: li riporto al netto); (C) un ordine di grandezza del lavoro di adeguamento una tantum
= strutture x costo (DEDUZIONE, non un dato). Non conta: strutture solo autorizzate (numero non trovato),
studi di liberi professionisti (non obbligati, UE3061), ospedali/case di cura."""

# (A) OASI 2024 tabella 4.7: totale ambulatori e laboratori 2022, quota privati accreditati 2022
oasi = {"Italia": (9085, 0.59), "Lazio": (776, 0.72), "Campania": (1471, 0.83), "Puglia": (776, 0.55)}
priv = {k: round(n * q) for k, (n, q) in oasi.items()}
tre = priv["Lazio"] + priv["Campania"] + priv["Puglia"]
print("A) ambulatori+laboratori privati accreditati (2022, arrotondati):")
for k, v in priv.items():
    print(f"   {k}: {v}")
print(f"   Lazio+Campania+Puglia: {tre}")

# (B) contributi ATS Brescia (DDG 211/2026), importi massimi lordi
contributi = {"Poliambulanza": 18300, "Synlab": 24400, "Richiedei": 12200, "Fatebenefratelli": 4880,
              "Static": 9760, "Raphael (decaduto)": 9760, "Villa Gemma": 9760}
netti = {k: v / 1.22 for k, v in contributi.items()}
vals = sorted(netti.values())
media = sum(vals) / len(vals)
mediana = vals[len(vals) // 2]
print("B) contributo per struttura al netto IVA (euro):")
for k, v in netti.items():
    print(f"   {k}: {v:,.0f}")
print(f"   min {vals[0]:,.0f}  mediana {mediana:,.0f}  media {media:,.0f}  max {vals[-1]:,.0f}")
print(f"   somma lorda 7 enti {sum(contributi.values()):,} (decreto: 89.060)")

# (C) ordine di grandezza una tantum [DEDUZIONE]: strutture x costo min..max
for nome, n in (("Italia", priv["Italia"]), ("Lazio+Campania+Puglia", tre)):
    print(f"C) {nome}: {n} x {vals[0]:,.0f}..{vals[-1]:,.0f} = {n*vals[0]/1e6:.1f}..{n*vals[-1]/1e6:.1f} M euro una tantum")

# (D) fondi pubblici dichiarati per lo stesso scopo
fondi = {"Lombardia DGR XII/3731/2024": 5_000_000, "Toscana bando 2026": 5_172_287.27}
print("D) fondi PNRR regionali per adeguare i software delle strutture private:", {k: f"{v:,.0f}" for k, v in fondi.items()},
      f"totale {sum(fondi.values()):,.0f}")
print("   Lombardia: impegnati con decreto 18931/2025:", "1,175,916", f"= {1175916.18/5e6:.1%} dello stanziato")

# (E) prova di prezzo canone: gestionali con FSE (hackceleration UE3056) BeebeeDoc 45 euro/mese IVA incl.
print(f"E) BeebeeDoc 1 account 45 euro/mese = {45*12} euro/anno IVA incl.; ArzaMed STUDIO 99 euro/mese = {99*12} euro/anno")
