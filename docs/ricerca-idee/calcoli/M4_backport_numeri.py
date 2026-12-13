#!/usr/bin/env python3
"""M4 (giro 8): numeri nuovi del tema 'correzioni del kernel per il CRA'.
Ogni dato in ingresso ha la fonte (ID in docs/ricerca-idee/fonti/). Modo 1 (Python).
Rifatto in modo indipendente in M4_backport_numeri.awk."""

# --- 1. Prezzi della manutenzione BSP (NXP/Timesys, webinar 2020, numeri del venditore) [M4044]
fai_da_te = {1: 90_000, 3: 150_000, 5: 215_000}   # $/anno, "Do it yourself"
servizio_3_schede = 75_000                          # $/anno, "Timesys: $75,000 for 3 boards"
print("1) NXP/Timesys [M4044]")
for n, c in fai_da_te.items():
    print(f"   fai-da-te {n} schede: {c:,} $/anno = {c/n:,.0f} $/scheda")
print(f"   servizio 3 schede: {servizio_3_schede:,} $/anno = {servizio_3_schede/3:,.0f} $/scheda")
print(f"   servizio / fai-da-te (3 schede) = {servizio_3_schede/fai_da_te[3]:.0%}")
print(f"   differenza (3 schede) = {fai_da_te[3]-servizio_3_schede:,} $/anno")

# --- 2. Tariffe orarie pubbliche (SIGMA Chemnitz [M4069]; Canonical [M4047])
sigma = {4: 1580, 8: 2360, 16: 3600, 32: 6080, 64: 10240, 128: 17280, 256: 30720, 512: 57600}
print("2) SIGMA Chemnitz, pacchetti Yocto/kernel [M4069] (EUR)")
for h, p in sigma.items():
    print(f"   {h:>3} ore: {p:>6,} EUR = {p/h:6.1f} EUR/ora")
canonical_giorno = 2400
print(f"   Canonical consulenza [M4047]: {canonical_giorno} $/giorno = {canonical_giorno/8:.0f} $/ora (giornata di 8 ore, ipotesi)")

# --- 3. Studi sui backport fatti da LLM
print("3) Studi")
# PortGPT [M4005]
print(f"   PortGPT, dataset proprio 146 casi: 91/146 = {91/146:.1%} (GPT-4o); 92/146 = {92/146:.1%} (GPT-5)")
print(f"   PortGPT, mainline->6.1 casi difficili: 9/18 = {9/18:.0%} accettati; regressioni su patch applicabili: 2/18 = {2/18:.1%}")
print(f"   PortGPT, LTS->Ubuntu: 10/16 = {10/16:.1%}")
print(f"   PortGPT costo medio 0,19 $/patch, 166,58 s/patch [M4005 tab. V]")
# MigGPT [M4006]
esperti = [14.15, 10.89, 12.51]; media = sum(esperti)/len(esperti)
for nome, g in (("GPT-4-turbo", 0.25), ("DeepSeek-V3", 0.27)):
    print(f"   MigGPT {nome}: {g} giorni vs media esperti {media:.2f} giorni = {g/media:.2%}")
print(f"   MigGPT media 'human match' migrazione: 74,07% (dichiarato) [M4006 tab. 3]")
# Kroah-Hartman [M4037]
print(f"   Kroah-Hartman: 60 patch, 'two-thirds right' = {60*2/3:.0f} giuste, {60/3:.0f} sbagliate [M4037]")
# Snyk [M4055]
for nome, v in (("agente dedicato", 90.2), ("Claude Code + dati Snyk", 77.5), ("Claude Code da solo", 59.6)):
    print(f"   Snyk 307 compiti: {nome} {v}% = {round(307*v/100)} compiti")

# --- 4. Costo API di un anno di backport per una configurazione [deduzione]
cve_anno = (460, 1750)      # CVE del kernel da guardare per configurazione (calcolo I5) [I5]
quota_backport = (0.1, 0.5) # ipotesi: quota che chiede una patch (resto: non applicabile o gia' presente)
costo_patch = (0.19, 1.90)  # PortGPT 0,19 $ [M4005]; x10 per ciclo compila-e-prova piu' lungo (ipotesi)
lo = cve_anno[0]*quota_backport[0]*costo_patch[0]
hi = cve_anno[1]*quota_backport[1]*costo_patch[1]
print(f"4) Costo modello per configurazione/anno: {lo:,.0f} - {hi:,.0f} $ (ipotesi dichiarate)")
print(f"   confronto col servizio Timesys per scheda ({servizio_3_schede/3:,.0f} $): {lo/(servizio_3_schede/3):.2%} - {hi/(servizio_3_schede/3):.1%}")
