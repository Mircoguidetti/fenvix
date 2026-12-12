"""Tetto di mercato, versione 2 (dopo la revisione esterna del 12/12/2026).

Cosa vendiamo e a chi: vedi tetto_mercato.py. Cambi rispetto alla versione 1:
- Daytona (~100 M$ di run rate, nov 2026 [terzi: arr.club "Source Reported"]) entra nello scenario centrale.
- M1b: valore misurato come RAM rivenduta a prezzo di listino (piattaforma che ha i server pieni),
  non come costo dei server risparmiato.
- M2 corretto: la v1 dava a E2B piu' ricavi di quelli dichiarati (33 M avvii x 10 min x 2 vCPU a listino
  = ~235 M$ contro 120 M$). Ora la vita media si ricava dai ricavi: e' una verifica di coerenza, non un
  metodo del tutto indipendente.
- Soglia della prova 1: quanta "parte liberabile in piu'" serve per arrivare a 10 M$ l'anno.
- Segmento B (flotte RL dei laboratori), stima a parte da DeepSeek DSec.
"""
ATT, FEE = 0.72, 0.175          # attesa (Ambar) e commissione (Cast AI)
L_CENTR = 0.40                  # parte liberabile in piu' (da misurare: prova 1)
R = 520e6                       # Modal 300 + E2B 120 + Daytona 100 [vendor/terzi]

# M1a: costo server risparmiato
m1a_unit = R * 0.55 * 0.75 * ATT * FEE          # incasso per 1.0 di parte liberabile
# M1b: RAM rivenduta a listino; quota RAM sul ricavo 25% / 40% / 77% (Vercel)
m1b = {q: R * q * ATT * L_CENTR * FEE for q in (0.25, 0.40, 0.77)}

# M2 corretto: E2B 120 M$ a listino con taglia base 2 vCPU + 0,5 GiB [docs]
prezzo_ora = 2 * 0.0504 + 0.5 * 0.0162           # $/ora di sandbox base
ore_sandbox = 120e6 / prezzo_ora                 # ore di sandbox all'anno coerenti con i ricavi
vita_min = ore_sandbox / (33e6 * 365) * 60       # vita media implicita con 33 M avvii/giorno
gibh = ore_sandbox * 0.5
m2_costo = gibh * ATT * L_CENTR * 0.0078 * (R / 120e6) * FEE
m2_listino = gibh * ATT * L_CENTR * 0.0162 * (R / 120e6) * FEE

# Segmento B: DeepSeek 380k sandbox concorrenti [paper DSec], 1 GiB ciascuna [stima]
ds_gibh = 380e3 * 1.0 * 8760
ds_incasso = ds_gibh * ATT * L_CENTR * 0.0078 * FEE

print(f"M1a costo server, centrale (L=0,40): {m1a_unit*L_CENTR/1e6:.2f} M$/anno")
print(f"M1a: parte liberabile che serve per 10 M$: {10e6/m1a_unit:.0%}")
for q, v in m1b.items():
    print(f"M1b listino, quota RAM {q:.0%}: {v/1e6:.2f} M$/anno; L per 10 M$: {10e6/(v/L_CENTR):.0%}")
print(f"M2 corretto: vita media implicita {vita_min:.1f} min, GiB-ore {gibh/1e9:.2f} mld")
print(f"M2 corretto: incasso {m2_costo/1e6:.2f} M$ (costo server) / {m2_listino/1e6:.2f} M$ (listino)")
print(f"Segmento B, solo DeepSeek: GiB-ore {ds_gibh/1e9:.2f} mld, incasso {ds_incasso/1e6:.2f} M$/anno")
