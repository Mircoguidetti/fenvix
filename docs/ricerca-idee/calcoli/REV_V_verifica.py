#!/usr/bin/env python3
"""Revisione V1-V3 (giro 1): ricalcoli del revisore. Uso: python3 -I REV_V_verifica.py
COSA SI CONTA
V2a) valore annuo in tariffa Liander 2026 dei kW ceduti da un hub REALISTICO (dati delle fonti), contro l'hub
     di esempio di V2 (10 x 500 kW). Due prezzi del kW: solo kWcontract (2,29 EUR/kW/mese) e kWcontract+kWmax
     come V2 (70,32 EUR/kW/anno) [V2028 r.123-127].
V2b) mercato studi EHUB nel giro di sussidio 2026-27, vincolato dal budget 9,6 M EUR [V2039 r.34, r.77-90].
V1a) valore delle domande IVA estera: metodo V1 contro valore APPROVATO dato dal rapporto [V1006 r.6509-6516, 6824].
V1b) valore della "coda" < 1.000 EUR stimato dal NUMERO di domande (non dall'esempio Slovenia).
V1c) pareggio dell'agente se si conta anche il costo delle richieste di informazioni (70% delle imprese le riceve
     "spesso o quasi sempre" [V1006 r.828]).
Le IPOTESI del revisore sono scritte IPOTESI.
"""
# ---------- V2a ----------
aziende_per_iniz = 3800 / 480            # V2042 r.76-77
kw_medio = 2800 / 14                      # R5011 r.300, r.311 (Bergeijk: 2,8 MW, 14 allacci)
somma = aziende_per_iniz * kw_medio
p_contr = 2.29 * 12                       # V2028
p_v2 = (2.29 + 3.57) * 12
print(f"V2a hub realistico: {aziende_per_iniz:.1f} aziende x {kw_medio:.0f} kW = {somma:.0f} kW")
for cut in (0.2, 0.4):                    # V2010 r.143 (60-80% resta); R5011 r.302 (Hapert 30-40% ceduto)
    kw = somma * cut
    print(f"    ceduto {cut:.0%}: {kw:.0f} kW; solo kWcontract {kw*p_contr:,.0f} EUR/anno; metodo V2 {kw*p_v2:,.0f} EUR/anno")
v2_lo, v2_hi = 1000 * p_v2, 2000 * p_v2
real_lo, real_hi = somma * 0.2 * p_contr, somma * 0.4 * p_v2
print(f"    V2 calcolo C: {v2_lo:,.0f}-{v2_hi:,.0f}; rapporto V2/realistico: {v2_lo/real_hi:.1f}x - {v2_hi/real_lo:.1f}x")
berg = 2800
for cut in (0.30, 0.34):                  # R5011 r.303: richiesta Enexis a Bergeijk
    print(f"    Bergeijk 2.800 kW, richiesta Enexis {cut:.0%}: {berg*cut:.0f} kW = {berg*cut*p_contr:,.0f} EUR/anno (solo kWcontract)")
# ---------- V2b ----------
budget = 9.6e6
for sub, costo in ((5000 + 25000, 5000 + 25000 / 0.7), (8500 + 42000, 8500 + 42000 / 0.7)):
    n = budget / sub
    print(f"V2b sussidio/hub {sub:,.0f} EUR, costo/hub {costo:,.0f}: {n:.0f} hub, spesa totale studi {n*costo/1e6:.1f} M EUR")
for quota_sw in (0.1, 0.3):               # IPOTESI: quota software nel costo di uno studio
    print(f"    quota software {quota_sw:.0%} (IPOTESI): {13.0*quota_sw:.1f} M EUR una tantum nel giro 2026-27")
# ---------- V1a ----------
a1 = 670_157 * 4_900
a1_eu24 = 670_157 * 5_900                 # media EU-24 2016 [V1006 r.3941-3942]
approvato = 4.2e9                         # valore approvato EU-26 2016 [V1006 r.6824]
print(f"V1a metodo V1: {a1/1e9:.2f} mld; con media EU-24 5.900: {a1_eu24/1e9:.2f} mld; approvato dal rapporto: {approvato/1e9:.1f} mld")
print(f"    il metodo V1 e' {1-a1/approvato:.0%} sotto il solo APPROVATO (il presentato e' >= approvato)")
# ---------- V1b ----------
for quota_n in (0.5, 0.67):               # V1006 r.4270-4272: >1/2 in 15 su 19, >2/3 in 6 su 19
    for medio in (300, 500):              # IPOTESI: valore medio di una domanda < 1.000 EUR
        coda = 670_157 * quota_n * medio
        print(f"V1b coda: {quota_n:.0%} delle domande x {medio} EUR = {coda/1e6:.0f} M EUR ({coda/a1:.1%} di A1); fee 20% = {0.2*coda/1e6:.0f} M EUR/anno")
print(f"    V1 (Slovenia 9-10%): {0.10*a1/1e6:.0f} M EUR; la fonte dice che la Slovenia e' il caso MENO concentrato (r.4333-4336)")
# ---------- V1c ----------
for c_rfi in (10, 40):                    # IPOTESI: costo di una risposta a richiesta di informazioni
    costo = 10 + 0.7 * c_rfi
    print(f"V1c costo/domanda 10 + 0,7 x {c_rfi} = {costo:.0f} EUR -> pareggio al 20% da {costo/0.2:.0f} EUR di IVA")
# Le amministrazioni dicono che solo il 9% delle domande riceve richieste (V1006 r.820): fonti in contraddizione.
for c_rfi in (10, 40):
    costo = 10 + 0.09 * c_rfi
    print(f"V1c (quota richieste 9%, dato fisco) costo {costo:.1f} EUR -> pareggio da {costo/0.2:.0f} EUR")
