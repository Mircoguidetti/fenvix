#!/usr/bin/env python3
"""Tema V2 - colli fisici (allaccio alla rete elettrica).
Cosa vendiamo e a chi: software che dimensiona e documenta allacci flessibili / di gruppo (GTO, energy hub,
diritti di trasporto alternativi) per aziende e parchi d'impresa in coda per la rete, prima nei Paesi Bassi.
Cosa si conta:
 A) valore annuo di 1 kW di capacita contrattuale non comprata (tariffe Liander 2026) [V2028]
 B) risparmio annuo di un sito che passa a diritto 'volledig variabel' (~ -50% tariffa) [V2029]
 C) kW liberati da un GTO con limite collettivo 60-80% della somma individuale [V2010] (hub di esempio = IPOTESI)
 D) Germania: BKZ una tantum su 1 MW e riduzione 70% per allaccio flessibile (Bayernwerk) [V2013]
 E) mercato NL studi hub: ~480 iniziative [V2042] x costo scan+studio [V2039]; controllo con budget 9,6 M EUR [V2040]
 F) dimensione del collo USA per controller depositi (caso C della scheda) [V2016, V2002]
Uso: python3 -I V2_capacita_evitata.py
"""
# A) Liander 2026, EUR/kW/mese: (kW contract, kW max mese) [V2028 righe 123-127]
LIANDER = {"MS/LS 50-136 kW": (3.74, 3.57), "MS 136-2000 kW": (2.29, 3.57), "TS/MS >2000 kW": (3.99, 6.24)}
print("A) valore annuo di 1 kW non contrattato e non usato al picco (EUR/kW/anno)")
val = {}
for k, (c, m) in LIANDER.items():
    val[k] = (c + m) * 12
    print(f"   {k}: ({c}+{m})*12 = {val[k]:.2f}")

# B) sito MS da 1000 kW che passa a diritto completamente variabile (-50% circa) [V2029 r.160-161]
kw = 1000
risp_b = val["MS 136-2000 kW"] * kw * 0.5
print(f"B) sito {kw} kW, -50% sulla parte in kW: {risp_b:,.0f} EUR/anno  [deduzione: -50% applicato alle sole voci kW]")

# C) GTO: limite collettivo = 60-80% della somma individuale [V2010 r.143]. Hub IPOTETICO: 10 aziende x 500 kW
somma = 10 * 500
for f in (0.6, 0.8):
    lib = somma * (1 - f)
    print(f"C) hub ipotetico 5000 kW, limite {int(f*100)}%: kW liberati {lib:.0f}; "
          f"valore a tariffa MS {lib*val['MS 136-2000 kW']:,.0f} EUR/anno")

# D) Germania BKZ 2026, EUR/kW: solo i valori NUOVI 2026 citati (WEMAG 108, WWN 125, UeM 136, Pirmasens 154) [V2013 r.36-39]
BKZ = [108, 125, 136, 154]
for b in (min(BKZ), max(BKZ)):
    tot = b * 1000
    print(f"D) 1 MW con BKZ {b} EUR/kW: {tot:,.0f} EUR una tantum; con -70% (flessibile) risparmio {tot*0.7:,.0f} EUR")

# E) mercato studi energy hub NL
N_INIZ = 480                      # [V2042 r.76]
SCAN = (5000, 8500)               # contributo fisso scan [V2039 r.77-78]
STUDIO = (25000/0.7, 42000/0.7)   # costo studio nuovo hub dedotto da 70% con min 25k / max 42k [V2039 r.89]
lo = N_INIZ * (SCAN[0] + STUDIO[0]); hi = N_INIZ * (SCAN[1] + STUDIO[1])
print(f"E) costo studio per hub {SCAN[0]+STUDIO[0]:,.0f}-{SCAN[1]+STUDIO[1]:,.0f} EUR; 480 iniziative: {lo/1e6:.1f}-{hi/1e6:.1f} M EUR una tantum")
sub_lo = SCAN[0] + 25000; sub_hi = SCAN[1] + 42000
print(f"   controllo: budget 9,6 M EUR [V2040] / sussidio per hub {sub_lo:,}-{sub_hi:,} = {9.6e6/sub_hi:.0f}-{9.6e6/sub_lo:.0f} hub finanziabili")
# F) USA
print(f"F) PG&E FlexConnect 100 MW al 2031 [V2016] / 3,6 MW per deposito [V2002] = {100/3.6:.0f} depositi; "
      f"ComEd 240 MW / 3,6 = {240/3.6:.0f}")
