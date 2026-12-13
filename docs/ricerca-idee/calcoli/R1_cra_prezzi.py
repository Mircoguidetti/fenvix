#!/usr/bin/env python3
"""R1 (giro 13): quanto vale per un produttore tenere UN ramo BSP del fornitore allineato alle stable
(e fare i backport quando il ramo stable finisce), e quanto ci resta con tre modelli di prezzo.

Cosa vendiamo e a chi: ai produttori europei con Linux embedded sul kernel del fornitore del chip
(NXP i.MX, ST, TI, Rockchip), il merge continuo delle stable sul loro ramo BSP e poi i backport,
provati nella loro CI e firmati da un loro ingegnere. Ogni numero fuori da questa riga non conta.

Fonti (fonti/<ID>.txt):
- R1064 cambio BCE 11/12/2026: 1 EUR = 1,0820 USD.
- M4044 NXP/Timesys 2020: fai-da-te 90 k$ (1 scheda), 150 k$ (3), 215 k$ (5)/anno; servizio 75 k$ per 3 schede.
- R1065 CIP, quote 2026: Silver 5.000 $ (<1000 dipendenti), Gold 100.000 $, Platinum 200.000 $; in più LF Silver 5.000 $.
- R1032 freelancermap DACH 9/2026: mediana 90 EUR/ora netti; M4069 SIGMA 112,5 EUR/ora (512 ore) - 395 EUR/ora (4 ore);
  R1004 Canonical 2.400 $/giorno.
- R1_cra_stable.out: 46 (6.6) e 61 (6.12) release stable in 12 mesi.
- O3 (calcolo O3_cve_rami): 22-115 CVE l'anno per configurazione senza correzione stable (dopo il filtro).
Ipotesi (NON da fonti, segnate H): ore per merge, ore per backport, ore di revisione del cliente, quota nostra.
"""
FX = 1.0820  # USD per EUR [R1064]
usd = lambda x: x / FX

# --- Modo B (dall'alto: prezzi che il mercato paga oggi per ramo/scheda e per anno) ---
B = {
    "Timesys servizio, per scheda (3 schede, 2 rilasci/anno) [M4044]": usd(75000 / 3),
    "fai-da-te, 3 schede, per scheda [M4044]": usd(150000 / 3),
    "fai-da-te, 1 scheda [M4044]": usd(90000),
    "CIP Silver + LF Silver, azienda <100 dip. (kernel CIP, SENZA patch NXP) [R1065]": usd(5000 + 5000),
}
print("== Modo B: prezzi di mercato, EUR per ramo (scheda) per anno ==")
for k, v in B.items():
    print(f"  {v:10,.0f}  {k}")

# --- Modo A (dal basso: ore x tariffa), con ipotesi H ---
rates = {"freelance DACH mediana [R1032]": 90.0, "SIGMA 512 ore [M4069]": 112.5, "Canonical 2400$/8h [R1004]": usd(2400) / 8}
scen = {
    # nome: (merge/anno, ore per merge H, backport/anno, ore per backport H)
    "basso: merge mensile, 4 h; 22 backport x 4 h": (12, 4, 22, 4),
    "medio: merge mensile, 8 h; 50 backport x 8 h": (12, 8, 50, 8),
    "alto: ogni release 6.12 (61), 16 h; 115 backport x 16 h": (61, 16, 115, 16),
}
print("\n== Modo A: ore x tariffa, EUR per ramo per anno (ore = ipotesi H) ==")
A = {}
for s, (m, hm, b, hb) in scen.items():
    ore = m * hm + b * hb
    for r, t in rates.items():
        A[(s, r)] = ore * t
        print(f"  {ore:5d} ore  {ore*t:10,.0f}  {s} | {r}")
print("  (prima della fine del ramo stable, i backport sono quasi zero: 6.6 finisce a 12/2027 [O3005])")

# --- Modelli di prezzo ---
print("\n== Modelli di prezzo (deduzione; il prezzo lo decide Mirko) ==")
alt = usd(75000 / 3)          # alternativa comprata piu' bassa con patch NXP: Timesys per scheda
diy = usd(150000 / 3)         # fai-da-te per scheda con 3 schede
review_h = (12 * 1, 61 * 2)   # H: ore di revisione del cliente per anno (1 h a merge mensile, 2 h a release)
rate = 90.0
quota = 0.30                  # H: nostra quota del valore verificato
print(f"  M1 per ramo, canone fisso al 50% del prezzo Timesys: {0.5*alt:,.0f} EUR/ramo/anno")
for nome, base in (("Timesys", alt), ("fai-da-te 3 schede", diy)):
    for rh in review_h:
        valore = base - rh * rate
        print(f"  M3 30% del valore verificato, base {nome}: valore {valore:,.0f} -> a noi {quota*valore:,.0f} EUR/ramo/anno (revisione {rh} h)")
for disp in (500, 2000, 10000):
    print(f"  M2 per dispositivo: per pareggiare M3 su base Timesys ({quota*(alt-12*rate):,.0f} EUR) servono "
          f"{quota*(alt-12*rate)/disp:,.2f} EUR/dispositivo/anno con {disp} dispositivi in campo")
print(f"  Riferimento per dispositivo: Torizon 'as low as' 0,30 $/mese = {usd(0.30*12):.2f} EUR/anno [R1013]")

# --- Pilot fisso ---
print("\n== Pilot fisso (deduzione) ==")
for arretrato, ore in ((72, 40), (139, 120)):  # H: ore nostre di agenti+revisione per recuperare l'arretrato
    print(f"  arretrato {arretrato} release: lavoro equivalente {ore} h x 90 = {ore*90:,.0f} EUR; "
          f"un trimestre di Timesys = {alt/4:,.0f} EUR")

# --- Libreria condivisa: stesso ramo NXP per N clienti ---
print("\n== Ricavo per ramo con N clienti sullo stesso ramo (M3, base Timesys, 12 h revisione) ==")
per = quota * (alt - 12 * rate)
for n in (1, 5, 20):
    print(f"  N={n:2d}: {n*per:10,.0f} EUR/anno")
