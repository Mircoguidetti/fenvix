#!/usr/bin/env python3
"""V1 idea 1 - correzioni dopo la revisione esterna giro 2 (14/12/2026). Uso: python3 -I V1_giro2.py
COSA VENDIAMO E A CHI: agente software che prepara e invia le domande di rimborso IVA estera UE (dir. 2008/9/CE)
per PMI (prima Italia), pagato a percentuale del rimborso incassato.
COSA SI CONTA:
 E) i TRE livelli di valore delle domande che la fonte V1006 permette (G2-V1-3), anno 2016;
 F) da quale importo il MINIMO VAT IT (200 GBP, condizioni generali V1022 r.56) pesa piu' della percentuale, con le
    tre percentuali pubblicate da VAT IT su pagine diverse (G2-V1-1): 30% (esempio, Booking.com for Business, RK004
    r.166), 35% (operatori aerei USA, V4001 r.160), 50% (associazione di Singapore, V1014 r.162).
IPOTESI marcate IPOTESI.
"""
# ---------- E) tre livelli ----------
agenti_val, agenti_quota = 71.7e6, 0.023     # V1006 r.7447-7448 (3 agenzie, 71,7 M); r.4888-4889 (2,3% del valore EU-28)
agenti_n, agenti_quota_n = 30_000, 0.044     # V1006 r.7447; r.4889 (4,4% del numero EU-28)
livelli = {
    "sintesi (V1006 r.758-759)": 109.4e6,
    "agenti 71,7 M / 2,3% (EU-28, V1006 r.4888-4889, r.7447)": agenti_val / agenti_quota,
    "670.157 x 4.900 (media di 20 amministrazioni, V1006 r.4041, r.4083)": 670_157 * 4_900,
    "approvato 4,2 / 0,936 (EU-26, V1006 r.6494-6496)": 4.2e9 / 0.936,
    "per esito 629.000 x 7.000 + 40.000 x 7.700 (conteggi EU-26, medie EU-25, V1006 r.6416, r.6530-6543)": 629_000 * 7_000 + 40_000 * 7_700,
}
for k, v in livelli.items():
    print(f"E {k}: {v/1e9:.2f} mld EUR")
print(f"E controllo sul numero: 30.000 domande / 4,4% = {agenti_n/agenti_quota_n:,.0f} domande EU-28 (contro 670.157 EU-26)")

# ---------- F) peso del minimo ----------
GBP_EUR = 1.15                               # IPOTESI cambio
minimo = 200 * GBP_EUR
for p in (0.30, 0.35, 0.50):
    print(f"F VAT IT {p:.0%}: il minimo di {minimo:.0f} EUR pesa piu' della percentuale sotto {minimo/p:,.0f} EUR di IVA;"
          f" su 250 EUR al cliente restano {max(250-max(p*250, minimo),0):.0f}; su 500: {500-max(p*500, minimo):.0f}")
