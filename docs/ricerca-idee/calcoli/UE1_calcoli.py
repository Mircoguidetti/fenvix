# UE1 - calcoli del tema fatture/pagamenti/tasse (giro 15). Ogni dato ha la fonte nel commento.
# Cosa si conta: (1) soldi delle fatture PA pagate in ritardo e interessi di mora che maturano;
# (2) quanto vale per un fornitore tipo e quanto prenderemmo noi; (3) costi di accesso Peppol;
# (4) quota dei ricavi di BILL che viene da commissioni sui pagamenti.

# (1) PA 2024 [UE1038]: 207,2 mld di fatture, 81,5% dell'importo pagato nei termini [UE1038, UE1017]
tot_pa = 207.2e9
quota_puntuale = 0.815
in_ritardo = tot_pa * (1 - quota_puntuale)
tasso = 0.104   # saggio mora 2o semestre 2026 [UE1010]
print(f"(1) importo fatture PA 2024 pagato oltre il termine: {in_ritardo/1e9:.2f} mld EUR")
for giorni in (15, 30, 60):
    mora = in_ritardo * tasso * giorni / 365
    print(f"    mora maturata se il ritardo medio di quelle fatture fosse {giorni} gg (IPOTESI): {mora/1e6:.0f} M EUR/anno")
n_fatt = 30.4e6  # [UE1038]
# IPOTESI: la quota di fatture (in numero) in ritardo uguale alla quota in importo (non verificato)
n_rit = n_fatt * (1 - quota_puntuale)
print(f"    forfait 40 EUR per fattura in ritardo (IPOTESI quota numero = quota importo): {n_rit*40/1e6:.0f} M EUR")

# (2) fornitore tipo (IPOTESI): 2 M EUR/anno fatturati a PA, 18,5% in ritardo, ritardo medio 45 gg,
# fattura media 10.000 EUR; noi 25% del recuperato
fatt = 2e6; quota = 1 - quota_puntuale; gg = 45; fm = 10_000; fee = 0.25
mora_f = fatt * quota * tasso * gg / 365
forf_f = fatt * quota / fm * 40
print(f"(2) fornitore tipo: mora {mora_f:.0f} EUR + forfait {forf_f:.0f} EUR = {mora_f+forf_f:.0f} EUR/anno; a noi 25% = {fee*(mora_f+forf_f):.0f} EUR/anno")

# (3) Peppol, Service Provider solo Access Point, 1-50 addetti [UE1051]
signup, annual, cert = 1050, 1850, 1500
print(f"(3) Peppol AP: primo anno {signup+annual+cert} EUR, anni dopo {annual+cert} EUR")

# (4) BILL FY25 [UE1003]
print(f"(4) BILL: commissioni sulle transazioni / ricavi totali = {1028.7/1462.6*100:.1f}%  ; float = {161.8/1462.6*100:.1f}%")
