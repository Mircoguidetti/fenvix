#!/usr/bin/env python3
"""U1 - risposta alla revisione giro 2 (G2-1, G2-2, G2-3, G2-4, G2-5, G2-6, G2-14).

COSA VENDIAMO E A CHI (una riga): software di coordinamento (c-EMS) per gruppi GTO olandesi, lo compra il
groepsgemachtigde; si conta SOLO il valore che dipende dal coordinamento (kW tolti OLTRE la diversita'
naturale). Ogni numero fuori da questa riga non si conta.

COSA SI CONTA, punto per punto:
1) "La crescita vale X volte la bolletta": valore di 1 kW di crescita / 70,32 EUR/kW/anno (Liander MS,
   kWcontract 2,29 + kWmax 3,57 al mese [U1022 r.124-125]). Prezzi di 1 kW:
   - gestori, KV Flex Slimme Apparaten (piccoli apparecchi), 2/4/6 ore: 60/90/120 EUR/kW/anno [U5007 r.29, r.36-41];
   - batteria "equivalente" (NUOVO): il metodo B toglie il picco con una batteria virtuale di potenza
     bp = phi x picco naturale e 2 ore; una batteria vera di uguale potenza e durata libera gli stessi kW.
     Costo per kW liberato = (bp / kW liberati) x 2 kWh x prezzo x (1/10 + 2,5%) [vita e O&M U5006 r.2439-2440];
     prezzi 312,5-500 EUR/kWh [U5006 r.2439] e 420 EUR/kWh (batterie dietro il contatore 500 kW-5 MW,
     RVO/HaskoningDHV [RI006 r.1157]). Rapporti bp/kW liberati dal file U1_gto_fee_sim.csv (mediane).
   - batteria FlexPlus 8 kWh per kW [U5008 r.29]: 312,5-500 (sussidio 40%: 187,5) = TETTO LORDO
     (meta' batteria resta all'azienda e c'e' un canone garantito [U5008 r.27-30]).
2) Fee tariffaria in funzione di phi (quota di carico spostabile 2 ore, ipotesi): metodo A (formula
   S x r x phi x 70,32, r = 0,856 misurato da B) e metodo B (simulazione, csv). Hub 7,9 x 200 kW.
   Un EMS senza previsione ottiene in media il 62-67% del taglio di B [REV_U1_giro2_previsione.out]:
   B e' un massimo; il caso basso = B x 0,62.
3) Fee crescita con la batteria equivalente; base 500 hub (obiettivo 2030 [U1028 r.80]) e 250 hub
   ("ruim de helft" punta al GTO [U1028 r.77]).
4) "10-45 volte" (G2-14): 10,8/1,06 e 28/0,60.
"""
import csv
import os

QUI = os.path.dirname(os.path.abspath(__file__))
KW = (2.29 + 3.57) * 12
ANN = 0.1 + 0.025
FEE = 0.25
S = 7.9 * 200
CAUSALE = (0.62, 0.67)   # media EMS senza previsione, phi 10% e 5% [REV_U1_giro2_previsione.out]

righe = {}
with open(os.path.join(QUI, "U1_gto_fee_sim.csv")) as f:
    for r in csv.DictReader(f):
        if r["caso"] == "2016 N=8":
            righe[float(r["phi"])] = r

print("1) valore di 1 kW di crescita diviso bolletta per kW (70,32 EUR/kW/anno)")
for nome, v in (("KV Flex 2 ore", 60.0), ("KV Flex 4 ore", 90.0), ("KV Flex 6 ore", 120.0),
                ("FlexPlus con 40% sussidio (tetto)", 8 * 312.5 * 0.6 * ANN),
                ("FlexPlus 312,5 EUR/kWh (tetto)", 8 * 312.5 * ANN), ("FlexPlus 500 EUR/kWh (tetto)", 8 * 500 * ANN)):
    print(f"   {nome:36s} {v:6.1f} EUR/kW/anno = {v / KW:4.2f} x bolletta")
equiv = {}
for phi, r in sorted(righe.items()):
    rn, lib = float(r["rapporto_nat_annuo"]), float(r["kw_liberati_frac"])
    kwh_per_kw = 2 * phi * rn / lib
    vals = [kwh_per_kw * p * ANN for p in (312.5, 420.0, 500.0)]
    equiv[phi] = vals
    print(f"   batteria equivalente phi {phi:.0%}: {kwh_per_kw:.2f} kWh per kW liberato -> "
          f"{vals[0]:.0f} / {vals[1]:.0f} / {vals[2]:.0f} EUR/kW/anno (312,5 / 420 / 500 EUR/kWh) = "
          f"{vals[0] / KW:.2f}-{vals[2] / KW:.2f} x bolletta")

print("\n2) fee tariffaria per hub 7,9 x 200 kW in funzione di phi (r = 0,856)")
for phi in (0.03, 0.05, 0.10, 0.15, 0.20):
    a = S * 0.856 * phi * KW
    riga = f"   phi {phi:4.0%}: A formula {a:7,.0f} EUR/hub -> fee x500 {FEE * a * 500 / 1e6:4.2f} M"
    if phi in righe:
        b = S * float(righe[phi]["coord_eur_kw"])
        riga += (f" | B simulazione {b:7,.0f} -> fee x500 {FEE * b * 500 / 1e6:4.2f} M (x250 {FEE * b * 250 / 1e6:4.2f})"
                 f" | EMS senza previsione x{CAUSALE[0]}: x500 {FEE * b * 500 * CAUSALE[0] / 1e6:4.2f} M,"
                 f" x250 {FEE * b * 250 * CAUSALE[0] / 1e6:4.2f} M | B/A {b / a:.2f}")
    print(riga)

print("\n3) fee crescita (kW liberati x batteria equivalente), hub 7,9 x 200 kW")
for phi, r in sorted(righe.items()):
    kw = S * float(r["kw_liberati_frac"])
    lo, hi = kw * equiv[phi][0], kw * equiv[phi][2]
    print(f"   phi {phi:.0%}: {kw:5.1f} kW liberati -> {lo:7,.0f}-{hi:7,.0f} EUR/hub/anno; fee x500 "
          f"{FEE * lo * 500 / 1e6:4.2f}-{FEE * hi * 500 / 1e6:4.2f} M; x250 {FEE * lo * 250 / 1e6:4.2f}-"
          f"{FEE * hi * 250 / 1e6:4.2f} M; EMS senza previsione x0,62 (x250, basso) {FEE * lo * 250 * 0.62 / 1e6:4.2f} M")

print(f"\n4) vecchi 10,8-28 M contro base tariffaria 0,60-1,06 M: {10.8 / 1.06:.1f}-{28 / 0.60:.1f} volte")
