#!/usr/bin/env python3
"""Z4 - strumenti per chi sviluppa agenti. Calcoli del tema (14/12/2026).
Cosa si conta: (1) tempi con cui i concorrenti hanno copiato o rifatto il prodotto (filtro 1);
(2) numeri derivati dai ricavi dichiarati; (3) soglia minima del self-hosted di CodeRabbit;
(4) tempi dell'istruttoria ACN. Ogni dato ha la sua fonte accanto. Rifatto in Z4_calcoli.awk.
"""
from datetime import date

def giorni(a, b):
    return (b - a).days

print("== 1. Tempo di copia (filtro 1) ==")
# Daytona: buttato il vecchio prodotto il 1/2/2025, rilancio pubblico 17/4/2025 [G2022 r.57]
d = giorni(date(2025, 2, 1), date(2025, 4, 17))
print(f"Daytona: da zero (1/2/2025) al rilancio (17/4/2025) = {d} giorni = {d/7:.1f} settimane")
# poi 1 M$ di ARR in meno di 50 giorni dal rilancio [G2022 r.57]
print(f"Daytona: rilancio + meno di 50 giorni a 1 M$ ARR = meno di {d+50} giorni da zero")
# OrcaRouter: 10 M$ di run-rate circa 10 settimane dopo il lancio (comunicato del venditore) [Z4005 r.118-120]
print("OrcaRouter: 10 M$ di run-rate in circa 10 settimane = circa 70 giorni (numero del venditore)")
# OpenRouter: venduta 'roughly 40 months after launch' [Z4005 r.121]
print(f"OpenRouter: circa 40 mesi = circa {40*30.44:.0f} giorni prima della vendita")

print("\n== 2. Numeri derivati dai ricavi dichiarati ==")
# OpenRouter: 160 M$ di ricavi annualizzati (stima Sacra, ago 2026), commissione circa 5% [Z4004 r.91, r.132]
spesa = 160e6 / 0.05
print(f"OpenRouter: 160 M$ / 5% = spesa in token che passa dal router = {spesa/1e9:.1f} G$ l'anno (deduzione)")
# CodeRabbit: >100 M$ ARR, >20.000 clienti, >3 milioni di PR a settimana [Z4001 r.24, r.28]
arr, clienti, pr_sett = 100e6, 20000, 3e6
print(f"CodeRabbit: ARR per cliente = {arr/clienti:,.0f} $ l'anno (media indicativa: ARR e clienti sono entrambi 'more than')")
print(f"CodeRabbit: ARR / PR l'anno = {arr/(pr_sett*52):.2f} $ per PR (indicativo: ARR e PR sono entrambi 'more than')")
# Listino: 1 Carrot = 1 $ a revisione [H3001 r.665]; Qodo circa 1,55 $ a revisione [H3041 r.221]
print("Listini: CodeRabbit 1 $ a revisione; Qodo circa 1,55 $ a revisione")
# LangSmith: 12-16 M$ ARR stimati a una valutazione di 1,25 G$ [Z4012 r.50, r.131]
for a in (12e6, 16e6):
    print(f"LangChain: 1,25 G$ / {a/1e6:.0f} M$ = {1.25e9/a:.0f} volte l'ARR stimato")
# E2B: da 8 M$ a 120 M$ in un anno [G2005 r.34]
print(f"E2B: 120 / 8 = {120/8:.0f} volte in un anno")
# LiteLLM: oltre 25 M$ ARR, 6 volte l'anno prima [E046 r.48]
print(f"LiteLLM: 25 M$ / 6 = circa {25/6:.1f} M$ un anno prima")

print("\n== 3. CodeRabbit self-hosted: soglia minima ==")
# self-hosted solo per Enterprise con 500 o più posti [Z4021 r.25]; posti a 24-72 $/mese annuale [H3001 r.679]
for p in (24, 48, 72):
    print(f"500 posti x {p} $/mese x 12 = {500*p*12:,} $ l'anno (prezzo Enterprise vero: a contratto, non pubblico)")

print("\n== 4. ACN: tempi dell'istruttoria per un privato ==")
# 60 giorni per verificare, poi 15 giorni per decidere [Z4019 r.262-270]
print(f"ACN: 60 + 15 = {60+15} giorni dopo la domanda (esclusa la preparazione, non misurata)")
print(f"Confronto: tempo di copia di un router (circa 70 giorni) contro istruttoria ACN ({60+15} giorni): simili")

print("\n== 5. Spesa di una PA italiana (esempio, non media) ==")
# ISTAT, gare ICT 1° semestre 2026 [Z4048]: Dynatrace 924.490,88 EUR; Red Hat 1.647.754,26 EUR
print("ISTAT: Dynatrace OneAgent 924.490,88 EUR (SDAPA), Red Hat 1.647.754,26 EUR (Convenzione), IVA esclusa")
