#!/usr/bin/env python3
"""K5 (13/12/2026): mercato e valore del backport/manutenzione del kernel dei BSP per il CRA.

Cosa vendiamo e a chi: ai produttori UE di dispositivi con Linux embedded su kernel del fornitore
del chip (BSP), le correzioni delle CVE del kernel portate (backport/rebase) nel LORO albero,
compilate e provate nella loro CI, con il record VEX; l'ingegnere del cliente rivede e firma.

Ogni numero e' marcato: F = fatto letto [fonte], V = numero del venditore, H = ipotesi mia.
Due modi indipendenti: (A) dal basso, ore di lavoro; (B) dall'alto, prezzi che il mercato paga gia'.
"""

# ---------- Quante aziende (comune ai due modi) ----------
ICT_MANIF_UE_2019 = 22773          # F [I5037] imprese manifattura ICT UE-27, 2019
QUOTA_MICRO = 0.82 * 0.9713        # F [I5037] 97,13% PMI, di cui 82% micro (<10 addetti)
ICT_MANIF_IT_2019 = 3303           # F [I5037 tab. 22] imprese ICT-SC Italia 2019
MACCHINE_UTENSILI_UE = 1500        # F [K5020] imprese CECIMO (UE+UK+EFTA+TR)
QUOTA_CON_LINUX = (0.30, 0.60)     # H: quota di queste aziende con un prodotto Linux embedded proprio
#   (JetBrains: 58% degli sviluppatori embedded usa Linux [I5042] -> persone, non aziende: per questo H)
BSP_PER_AZIENDA = (1, 3)           # H: rami kernel/BSP distinti mantenuti per azienda

def aziende(totale):
    non_micro = totale * (1 - QUOTA_MICRO)
    return non_micro

ue = aziende(ICT_MANIF_UE_2019) + MACCHINE_UTENSILI_UE * 0.5   # H: meta' dei costruttori di macchine utensili ha Linux proprio
it = aziende(ICT_MANIF_IT_2019)                                 # H: stessa quota micro della media UE
print(f"Aziende manifattura ICT UE >=10 addetti (stima): {aziende(ICT_MANIF_UE_2019):,.0f}")
print(f"  + meta' costruttori macchine utensili: totale base UE {ue:,.0f}")
print(f"Aziende ICT Italia >=10 addetti (stima, stessa quota micro UE): {it:,.0f}")

bsp_ue = (ue * QUOTA_CON_LINUX[0] * BSP_PER_AZIENDA[0], ue * QUOTA_CON_LINUX[1] * BSP_PER_AZIENDA[1])
bsp_it = (it * QUOTA_CON_LINUX[0] * BSP_PER_AZIENDA[0], it * QUOTA_CON_LINUX[1] * BSP_PER_AZIENDA[1])
print(f"BSP/kernel da mantenere UE: {bsp_ue[0]:,.0f} - {bsp_ue[1]:,.0f}; Italia: {bsp_it[0]:,.0f} - {bsp_it[1]:,.0f}")

# ---------- Modo A: dal basso (ore) ----------
CVE_KERNEL_ANNO = (4600, 5840)     # F: 2.308 nel 1o sem. 2026 [F032] x2; ~16/giorno [I5007] x365
QUOTA_APPLICABILE = (0.10, 0.30)   # F: CIP 10% residuo [I5051]; AWS ~30% [I5007]
QUOTA_DA_PORTARE_A_MANO = (0.10, 0.40)  # H: delle applicabili, quelle che NON arrivano gia' con il punto LTS
#   o con il rilascio del fornitore (kernel del fornitore in ritardo di settimane-mesi [K5041]; rami a fine
#   vita: 5.10 aveva 1.709 CVE non corrette il 16/9/2026 [I5007])
ORE_PER_BACKPORT = (2, 8)          # H: nessuna misura pubblica trovata (cercato: AWS, Timesys, PortGPT)
ORE_REBASE_ANNO = (80, 400)        # H: rebase delle patch del fornitore (NXP 4.14: ~6.659 patch [K5047]) 1-4 volte/anno
ORE_TEST_ANNO = (40, 200)          # H: validazione su hardware per 1-4 rilasci/anno
COSTO_ORA = (60, 100)              # H: costo pieno ingegnere embedded UE (media UE tutta l'economia 34,9 EUR/h [I5072])

def modo_a(lo):
    i = 0 if lo else 1
    cve = CVE_KERNEL_ANNO[i] * QUOTA_APPLICABILE[i] * QUOTA_DA_PORTARE_A_MANO[i]
    ore = cve * ORE_PER_BACKPORT[i] + ORE_REBASE_ANNO[i] + ORE_TEST_ANNO[i]
    return cve, ore, ore * COSTO_ORA[i]

for lo in (True, False):
    cve, ore, eur = modo_a(lo)
    print(f"Modo A {'basso' if lo else 'alto'}: {cve:,.0f} backport/anno, {ore:,.0f} ore, {eur:,.0f} EUR per BSP/anno")

# ---------- Modo B: dall'alto (prezzi pagati oggi) ----------
CIP_SCHEDA_ANNO_USD = 20000        # F [K5058] scheda di riferimento CIP, $/anno (solo kernel CIP, senza patch del fornitore)
EXEIN_ANNO_USD = 50000             # F [I5068] Analyzer, $/anno (scanner, non corregge)
CANONICAL_SMARTSTART_USD = 25000   # F [I5045]
JUNIOR_ENG_EUR = (55000, 80000)    # H: costo pieno ingegnere junior UE (fonte salari bloccata, K5073)
LYNX_FRAZIONE = 0.5                # V [K5051] "less than 1/2 the cost of a junior engineer" per il servizio BSP
lynx = (JUNIOR_ENG_EUR[0] * LYNX_FRAZIONE, JUNIOR_ENG_EUR[1] * LYNX_FRAZIONE)
print(f"Modo B: prezzo servizio BSP tipo Lynx/Timesys ~ {lynx[0]:,.0f}-{lynx[1]:,.0f} EUR/anno per BSP (V+H); "
      f"CIP scheda {CIP_SCHEDA_ANNO_USD:,} $; Exein {EXEIN_ANNO_USD:,} $; Canonical SmartStart {CANONICAL_SMARTSTART_USD:,} $")
prezzo_b = (20000 * 0.92, lynx[1])  # banda: da scheda CIP (USD->EUR H 0,92) al servizio gestito
print(f"Modo B banda per BSP/anno: {prezzo_b[0]:,.0f} - {prezzo_b[1]:,.0f} EUR")

# ---------- Mercato servibile (tetto) ----------
for nome, bsp in (("UE", bsp_ue), ("Italia", bsp_it)):
    lo = bsp[0] * prezzo_b[0]
    hi = bsp[1] * prezzo_b[1]
    print(f"Tetto mercato {nome} (BSP x prezzo modo B): {lo/1e6:,.1f} - {hi/1e6:,.1f} M EUR/anno")

# ---------- Il nostro costo (risparmio possibile) ----------
SUCCESSO_AI = (0.50, 0.80)         # F [I5007] Microsoft: agenti di backport 50% -> 80% con ciclo build+test
#                                   F [K5037] PortGPT: 9/18 patch accettate su Linux 6.1
ORE_REVISIONE_PER_PATCH = (0.25, 1.0)  # H: da misurare nella prova
for lo in (True, False):
    i = 0 if lo else 1
    cve, ore, eur = modo_a(lo)
    j = 1 - i  # caso prudente: successo basso con volume alto e viceversa
    ore_ai = cve * (SUCCESSO_AI[i] * ORE_REVISIONE_PER_PATCH[i] + (1 - SUCCESSO_AI[i]) * ORE_PER_BACKPORT[i]) \
        + ORE_REBASE_ANNO[i] * 0.5 + ORE_TEST_ANNO[i]
    print(f"Con agenti ({'basso' if lo else 'alto'}): ore cliente {ore_ai:,.0f} invece di {ore:,.0f} "
          f"-> risparmio {(ore-ore_ai)/ore:.0%} ({(ore-ore_ai)*COSTO_ORA[i]:,.0f} EUR/BSP/anno)")
