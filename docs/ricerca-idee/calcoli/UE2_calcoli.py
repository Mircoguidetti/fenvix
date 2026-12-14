#!/usr/bin/env python3
"""UE2 - calcoli del tema 'conformita' e regole UE/Italia' (giro 15).
Cosa vendiamo e a chi (riga obbligatoria prima dei numeri di mercato):
  software di conformita' NIS2 (misure di base ACN) venduto come SaaS qualificato ACN (QC1)
  alle pubbliche amministrazioni italiane che sono soggetti NIS.
Ogni numero viene da una fonte (ID tra parentesi) o e' marcato IPOTESI.
Uso: python3 -I UE2_calcoli.py UE2_dati/catalogo_acn_saas_csp.tsv
"""
import csv, sys, datetime, collections

# --- 1. Ricavo medio per cliente dei prodotti americani (numeri dichiarati dalle aziende)
vanta_arr, vanta_clienti = 400e6, 20000      # UE2013 (ARR dic 2026, >20.000 clienti)
vanta_arr_apr, vanta_clienti_apr = 300e6, 16000  # UE2012 (apr 2026, 16.000 clienti)
drata_arr, drata_clienti = 100e6, 7000       # UE2050 (feb 2025, >7.000 clienti)
onetrust_arr, onetrust_clienti = 500e6, 14000  # UE2068 (atteso, >14.000 clienti)
print("1) ARR medio per cliente (USD/anno)")
for n, a, c in [("Vanta dic-2026", vanta_arr, vanta_clienti), ("Vanta apr-2026", vanta_arr_apr, vanta_clienti_apr),
                ("Drata feb-2025", drata_arr, drata_clienti), ("OneTrust 2024", onetrust_arr, onetrust_clienti)]:
    print(f"   {n:15s} {a/c:10,.0f}")

# --- 2. Mercato del segmento: PA soggetti NIS (UE2077, Figura 3: limiti inferiori 'oltre')
pa_all3, sogg_all4, nis_tot = 300, 200, 21800
seg = pa_all3 + sogg_all4
print(f"2) Segmento PA/Allegato III+IV: >= {seg} su {nis_tot} soggetti NIS = {seg/nis_tot:.1%}")
prezzo_basso, prezzo_alto = 5000, 40000   # UE2070 (stima di terzi, fascia PMI, EUR/anno)
print(f"   spesa teorica del segmento se tutti comprano: {seg*prezzo_basso:,.0f} - {seg*prezzo_alto:,.0f} EUR/anno")
quota = 0.05  # IPOTESI: 5% del segmento
print(f"   nostra quota IPOTESI {quota:.0%}: {seg*quota:.0f} clienti -> {seg*quota*prezzo_basso:,.0f} - {seg*quota*prezzo_alto:,.0f} EUR/anno")
print(f"   tutti i soggetti NIS (non solo PA) per confronto: {nis_tot*prezzo_basso:,.0f} - {nis_tot*prezzo_alto:,.0f} EUR/anno")

# --- 3. Multe NIS per le PA (art. 38 c.9 lett. c-d, UE2059)
ess_min, ess_max = 25000, 125000
imp_min, imp_max = ess_min*2/3, ess_max*2/3
print(f"3) Multa PA essenziale {ess_min:,}-{ess_max:,} EUR; importante {imp_min:,.0f}-{imp_max:,.0f} EUR")

# --- 4. Costo e tempo per noi della difesa (QC1)
iso_min, iso_max = 1500, 3000   # UE2054 (Amtivo, <10 dipendenti, certificazione iniziale; numero del venditore)
print(f"4) ISO 27001 iniziale (<10 dip.): {iso_min:,}-{iso_max:,} EUR; estensioni 27017/27018 e polizza: NON VERIFICATO")
acn_giorni_min, acn_giorni_max = 30, 60   # UE2033: 30 gg adeguamento, 60 gg qualifica, piu integrazioni (durata non nota)
print(f"   istruttoria ACN: {acn_giorni_min}-{acn_giorni_max} giorni (UE2033)")

# --- 5. Catalogo ACN: schede SaaS di CSP privati (dati raccolti dal catalogo pubblico)
rows = list(csv.DictReader(open(sys.argv[1]), delimiter="\t"))
forn = collections.Counter(r["fornitore"].strip().lower() for r in rows)
liv = collections.Counter(r["livello"] for r in rows)
anni_fine = collections.Counter(r["fine"][-4:] for r in rows)
anni_ini = collections.Counter(r["inizio"][-4:] for r in rows)
print(f"5) schede SaaS CSP raccolte: {len(rows)}; per livello: {dict(sorted(liv.items()))}")
print(f"   fornitori distinti (nome normalizzato minuscolo): {len(forn)}")
print(f"   schede per fornitore: media {len(rows)/len(forn):.2f}; primi 5: {forn.most_common(5)}")
print(f"   anno di inizio validita': {dict(sorted(anni_ini.items()))}")
print(f"   anno di fine validita' (rinnovi): {dict(sorted(anni_fine.items()))}")
grc = [r for r in rows if any(k in (r['servizio']+' '+r['fornitore']).lower() for k in
       ("grc", "nis2", "nis 2", "compliance", "risk", "rischi", "governance", "privacy", "gdpr", "dpo"))]
print(f"   schede con parole GRC/NIS2/compliance/rischi/privacy/GDPR/DPO nel nome: {len(grc)}")
