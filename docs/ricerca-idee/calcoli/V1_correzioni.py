#!/usr/bin/env python3
"""V1 - correzioni dopo la revisione esterna giro 1 (14/12/2026). Uso: python3 -I V1_correzioni.py
COSA VENDIAMO E A CHI: agente software che prepara e invia le domande di rimborso IVA estera UE (dir. 2008/9/CE)
per PMI (prima Italia), pagato a percentuale del rimborso incassato.
COSA SI CONTA (tutto dallo studio UE V1006, anno 2016, EU-26 = senza Germania e Regno Unito):
 A) valore delle domande, con 3 strade che la fonte permette, e la contraddizione della sintesi (109,4 M EUR);
 B) la "coda" sotto 1.000 EUR: stima dal NUMERO di domande e tetto massimo;
 C) pareggio dell'agente se paga anche le risposte alle richieste di informazioni (2 dati in contraddizione);
 D) cosa incassa il cliente con agenzie SENZA minimo (5-25%, V1006) e con VAT IT (35% o 50%, pagine del venditore).
IPOTESI marcate IPOTESI.
"""
# ---------- A) valore domande ----------
n_ricevute = 670_157      # V1006 r.4041-4042 (EU-26, 2016)
media_20 = 4_900          # V1006 r.4083 (media di 20 amministrazioni)
media_eu24 = 5_900        # V1006 r.3941-3942
approvato = 4_200e6       # V1006 r.6495-6497 ("over EUR 4,200 million")
quota_appr_valore = 0.936 # V1006 r.6497-6498 ("93.6% of the total value of all claims processed")
n_approvate, n_trattate = 629_000, 669_000   # V1006 r.6416-6417
media_approvata_eu25 = 7_000                  # V1006 r.6536-6537 ("just over EUR 7,000")
sintesi_n, sintesi_val = 695_000, 109.4e6     # V1006 r.758-759 (sintesi)

a1 = n_ricevute * media_20
trattato = approvato / quota_appr_valore
print(f"A1 metodo scheda V1: {n_ricevute:,} x {media_20:,} = {a1/1e9:.2f} mld EUR (media di sole 20 amministrazioni)")
print(f"A1 con media EU-24 {media_eu24:,}: {n_ricevute*media_eu24/1e9:.2f} mld EUR")
print(f"A2 valore TRATTATO dedotto dall'approvato: {approvato/1e9:.1f} / {quota_appr_valore} = {trattato/1e9:.2f} mld EUR")
print(f"A3 approvate x media approvata EU-25: {n_approvate:,} x {media_approvata_eu25:,} = {n_approvate*media_approvata_eu25/1e9:.2f} mld EUR")
print(f"A4 media implicita nel trattato: {trattato/n_trattate:,.0f} EUR per domanda (contro 4.900 della media a 20)")
print(f"A5 sintesi della fonte: {sintesi_val/1e6:.1f} M EUR / {sintesi_n:,} = {sintesi_val/sintesi_n:,.0f} EUR per domanda"
      f" -> {media_20/(sintesi_val/sintesi_n):.0f} volte meno della media 4.900: la sintesi e' incoerente col resto del rapporto")
print(f"A6 rapporto metodo V1 / approvato: {a1/approvato:.0%} (il metodo V1 sta SOTTO il solo approvato)")

# ---------- B) coda < 1.000 EUR ----------
for base_nome, base in (("A1 3,28 mld", a1), ("trattato 4,49 mld", trattato)):
    for quota_n in (0.50, 0.67):          # V1006 r.4270-4272: >1/2 in 15 su 19 paesi, >2/3 in 6 su 19
        for medio in (300, 500):          # IPOTESI: valore medio di una domanda sotto 1.000 EUR
            coda = n_ricevute * quota_n * medio
            print(f"B base {base_nome}: {quota_n:.0%} delle domande x {medio} EUR = {coda/1e6:.0f} M EUR = {coda/base:.1%}")
    tetto = n_ricevute * 0.67 * 1000      # tetto: tutte le domande piccole a 1.000 EUR
    print(f"B tetto (67% x 1.000 EUR) = {tetto/1e6:.0f} M EUR = {tetto/base:.1%} della base {base_nome}")
print("B Slovenia misurata: 57% del numero, 9% del valore (V1006 r.4321-4324); paese MENO concentrato in alto (r.4333-4336)")
for coda in (101e6, 225e6):
    print(f"B commissioni al 20% sulla coda {coda/1e6:.0f} M: {0.2*coda/1e6:.0f} M EUR/anno in tutta l'EU-26 (domande GIA' presentate)")

# ---------- C) pareggio ----------
costo_base = 10                           # IPOTESI (come scheda): costo agente per domanda
for quota_rfi, chi in ((0.09, "fisco: 9% domande interrogate, r.818-819"), (0.70, "imprese: ~70% spesso o quasi sempre, r.828-829")):
    for c_rfi in (10, 40):                # IPOTESI: costo di una risposta
        costo = costo_base + quota_rfi * c_rfi
        print(f"C {chi}: costo {costo:.1f} EUR -> pareggio al 20% da {costo/0.2:.1f} EUR di IVA")

# ---------- D) confronto con agenzie ----------
GBP_EUR = 1.15                            # IPOTESI cambio
offerte = {"agenzia 5% senza minimo (V1006 r.5118)": (0.05, 0), "agenzia 10% senza minimo": (0.10, 0),
           "agenzia 25% senza minimo (V1006 r.5124)": (0.25, 0),
           "VAT IT 35% 'normal rate' (V4001 r.159) + min 200 GBP (V1022 r.56)": (0.35, 200 * GBP_EUR),
           "VAT IT 50% 'standaardtarief' (V1014 r.157) + min 200 GBP": (0.50, 200 * GBP_EUR),
           "noi 20% senza minimo (IPOTESI)": (0.20, 0)}
for iva in (100, 250, 500, 1000, 2400):
    riga = []
    for nome, (p, m) in offerte.items():
        fee = max(p * iva, m) if m else p * iva
        riga.append(f"{max(iva - fee, 0):.0f}")
    print(f"D domanda {iva:>5} EUR, al cliente: " + " | ".join(riga))
print("D colonne: " + " | ".join(offerte))
