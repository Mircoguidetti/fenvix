#!/usr/bin/env python3
"""V2 idea 1 - correzioni dopo la revisione esterna giro 1 (14/12/2026). Uso: python3 -I V2_correzioni.py
COSA VENDIAMO E A CHI: software che prepara dati, scenari e dossier per un contratto di gruppo (GTO) o un energy hub,
venduto a hub-regisseur, consulenti e collettivi di aziende nei Paesi Bassi.
COSA SI CONTA:
 1) valore che arriva FIRMANDO IL GTO (minor tariffa sui kW): NON e' valore del nostro software.
    Hub medio dalle fonti (7,9 aziende x ~200 kW) e caso favorevole; hub vecchio della scheda solo per confronto.
 2) valore che DIPENDE dal nostro software: parte tecnica di uno studio (una tantum per hub).
 3) mercato degli studi nel giro di sussidio EHUB, partendo dal fondo di 9,6 M EUR.
IPOTESI marcate IPOTESI.
"""
# ---------- prezzi kW (Liander 2026, MS 136-2000 kW, EUR/kW/mese) [V2028 r.125] ----------
p_contr = 2.29 * 12               # solo kWcontract: scende se il gruppo cede capacita'
p_tutto = (2.29 + 3.57) * 12      # + kWmax: scende solo se scende anche il picco reale del gruppo (R5001 r.495-502)
print(f"0) 1 kW ceduto vale {p_contr:.2f} EUR/anno (solo kWcontract) o {p_tutto:.2f} (con kWmax, se scende il picco)")

# ---------- 1) valore del GTO (non nostro) ----------
aziende = 3800 / 480              # V2042 r.76-77
kw_az = 2800 / 14                 # R5011 r.300 e r.311 (Bergeijk: 14 allacci, 2,8 MW)
casi = [
    ("medio, taglio 10% (Bergeijk: 'met 10 procent ... wel te voeren', R5011 r.311)", aziende * kw_az, 0.10),
    ("medio, taglio 20% (V2010 r.143: resta 80%)", aziende * kw_az, 0.20),
    ("medio, taglio 40% (Hapert 30-40%, R5011 r.302; V2010: resta 60%)", aziende * kw_az, 0.40),
    ("favorevole: 14 allacci x 200 kW (Bergeijk/Pannenweg), taglio 40%", 14 * kw_az, 0.40),
    ("vecchio esempio scheda 10 x 500 kW (NON osservato), taglio 40%", 5000, 0.40),
]
for nome, somma, taglio in casi:
    kw = somma * taglio
    lo, hi = kw * p_contr, kw * p_tutto
    print(f"1) {nome}: somma {somma:,.0f} kW, ceduti {kw:,.0f} kW -> {lo:,.0f}-{hi:,.0f} EUR/anno per l'hub;"
          f" per azienda {lo/(somma/kw_az if somma!=5000 else 10):,.0f}-{hi/(somma/kw_az if somma!=5000 else 10):,.0f}")

# ---------- 2) valore che dipende dal software (una tantum per hub) ----------
# Costo di uno studio dedotto dai limiti del sussidio [V2039 r.89-90; V2040 r.32-33]: nuovo hub 70% (25-42 k),
# ampliamento 40% (25-32 k). CORRETTO giro 2: la scan chiesta insieme si somma solo per il MINIMO, non per il
# massimo (RE001 r.109-112, r.1366-1372): massimo per hub nuovo 42.000 + 8.500 = 50.500 (vedi V2_giro2.py).
nuovo = (25000 / 0.7, 42000 / 0.7)
ampl = (25000 / 0.4, 32000 / 0.4)
print(f"2) costo studio: nuovo hub {nuovo[0]:,.0f}-{nuovo[1]:,.0f} EUR; ampliamento {ampl[0]:,.0f}-{ampl[1]:,.0f} EUR")
quota_brabant = 10000 / 60000     # V4004 r.346-347: di 60.000 EUR, 10.000 per expertise tecnica/digital twin
print(f"2) quota tecnica osservata (Brabant): {quota_brabant:.1%}")
for nome, (a, b) in (("nuovo", nuovo), ("ampliamento", ampl)):
    print(f"2) parte tecnica per hub ({nome}): {a*quota_brabant:,.0f}-{b*quota_brabant:,.0f} EUR (quota Brabant);"
          f" {a*0.1:,.0f}-{b*0.3:,.0f} EUR (IPOTESI 10-30%)")

# ---------- 3) mercato degli studi dal fondo 9,6 M EUR [V2039 r.34; V2040 r.22] ----------
fondo = 9.6e6
scen = {"tutti studi nuovo hub (70%)": (0.7, 25000, 42000), "tutti ampliamenti (40%)": (0.4, 25000, 32000)}
for nome, (quota, smin, smax) in scen.items():
    spesa = fondo / quota
    print(f"3) {nome}: hub {fondo/smax:.0f}-{fondo/smin:.0f}; spesa totale studi {spesa/1e6:.1f} M EUR;"
          f" parte tecnica {spesa*quota_brabant/1e6:.1f} M (Brabant) / {spesa*0.1/1e6:.1f}-{spesa*0.3/1e6:.1f} M (IPOTESI 10-30%)")
scan_n = (fondo / 8500, fondo / 5000)   # solo scan: contributo massimo 5.000-8.500 [V2039 r.77-78]
print(f"3) solo scan: {scan_n[0]:.0f}-{scan_n[1]:.0f} scan finanziabili, piu' delle 480 iniziative [V2042 r.76]: il fondo non si esaurisce con le sole scan")
print("3) CORRETTO giro 2: con scan + studio il massimo e' 42.000 + 8.500 = 50.500 EUR/hub (RE001 r.1366-1372): hub nuovi 190-384, non 229-384")
