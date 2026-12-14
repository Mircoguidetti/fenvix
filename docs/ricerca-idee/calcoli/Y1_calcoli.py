#!/usr/bin/env python3
"""Y1 - Blacksmith per GitLab: calcoli del giro Y (14/12/2026).

Cosa vendiamo e a chi: runner CI veloci (microVM per job, cache accanto) su server
noleggiati, a team che usano GitLab CI e oggi pagano minuti GitLab o mantengono runner propri.
Ogni numero fuori da questa riga non e' contato.

Ogni dato ha la fonte accanto (ID r.riga). [ipotesi] = numero scelto da me, non letto.
"""

def mesi(a_anno, a_mese, b_anno, b_mese):
    return (b_anno - a_anno) * 12 + (b_mese - a_mese)

print("== 1. Tempi e squadre (punto 2) ==")
# Blacksmith: fondata gen 2024 [W4016 r.79]; 1 M$ ARR feb 2025 con 4 persone [W4016 r.78];
# 3,5 M$ ARR e 8 persone set 2025 [W4016 r.78]; ~40 dipendenti ott 2026 [W4012 r.55];
# sticky disk (cache persistente) in produzione nov 2024 [Y1026 r.87].
bs = {
    "fondazione -> sticky disk (nov 2024)": mesi(2024, 1, 2024, 11),
    "fondazione -> 1 M$ ARR (feb 2025, 4 persone)": mesi(2024, 1, 2025, 2),
    "fondazione -> 3,5 M$ ARR (set 2025, 8 persone)": mesi(2024, 1, 2025, 9),
    "fondazione -> ~40 dipendenti (ott 2026)": mesi(2024, 1, 2026, 10),
}
for k, v in bs.items():
    print(f"Blacksmith {k}: {v} mesi")
# Depot: lancio pubblico lug 2022; runner GitHub Actions aggiunti entro ago 2024 [Y1008 r.73-74]
print(f"Depot lancio (lug 2022) -> runner GHA (entro ago 2024): {mesi(2022, 7, 2024, 8)} mesi")
# Blacksmith Windows ~3 mesi, Mac <3 settimane con la piattaforma gia' fatta [Y1029 r.52-54]
print("Blacksmith: runner Windows ~3 mesi, Mac <3 settimane (su piattaforma esistente) [Y1029]")

print()
print("== 2. Booking.com, GitLab, runner microVM fatti in casa (punto 3, controprova) ==")
# ~3.000 sviluppatori, 10M+ job/mese, 70 host, 13.440 thread [Y1010 r.32,38]
thread = 13440
ore_mese = 730  # [ipotesi] ore in un mese medio = 8760/12
thread_ore = thread * ore_mese
frozen = 71400  # CPU-ore/mese congelate [Y1010 r.236]
risparmio = 11700  # CPU-ore/mese risparmiate, -17% [Y1010 r.528-542]
print(f"thread-ore disponibili al mese: {thread_ore:,}")
print(f"compute totale implicito prima (11.700/0,17): {risparmio/0.17:,.0f} CPU-ore/mese")
print(f"job al mese per sviluppatore: {10_000_000/3000:,.0f}")

print()
print("== 3. Prezzo per vCPU al mese, a confronto (punto 4: chi c'e' gia') ==")
eur_usd = 1.0820  # cambio BCE 11/12/2026 [W4053 r.15]
gbp_usd = 1.0820 / 0.83505  # BCE: EUR/USD e EUR/GBP [W4053 r.15, r.19]
min_mese = 43200  # 30 giorni x 1440 minuti
# GitLab hosted: 10 $/1.000 min, small 2 vCPU fattore 1 [W4033 r.428, W4034]
gl_vcpu_min = 0.010 / 2
print(f"GitLab hosted, 1 vCPU usata 100% del mese: {gl_vcpu_min*min_mese:,.0f} $")
print(f"GitLab hosted, 1 vCPU usata 10% del mese:  {gl_vcpu_min*min_mese*0.10:,.1f} $")
# RocketRunner small 2 vCPU <= 14,58 $/mese [Y1027 r.94-95]
print(f"RocketRunner small (tetto mensile) per vCPU: {14.58/2:.2f} $")
# Stackhero 32 vCPU 399 GBP/mese [Y1034 r.~228]; 2 vCPU 19 GBP
print(f"Stackhero 32 vCPU per vCPU: {399/32*gbp_usd:.2f} $   (2 vCPU: {19/2*gbp_usd:.2f} $)")
# Hetzner AX102: 259 EUR/mese + 129 attivazione, 16 core / 32 thread [W4042 r.198-210]
ax102 = 259 + 129/24
print(f"Hetzner AX102 per thread (attivazione su 24 mesi): {ax102/32*eur_usd:.2f} $")

print()
print("== 4. Ricavo implicito per cliente Blacksmith e tetto illustrativo GitLab ==")
# 50 M$ ARR lug 2026 = stima Sacra [W4001 r.80]; ~5.000 clienti ad agosto, >10.000 ott [W4012 r.54, W4020 r.50]
for clienti in (5000, 10000):
    print(f"50 M$ / {clienti} clienti = {50e6/clienti:,.0f} $/anno per cliente")
# GitLab: 10.682 clienti con ARR >= 5.000 $ [Y1033 r.89]
gl_clienti = 10682
for quota in (0.01, 0.05, 0.10):  # [ipotesi] quota di clienti GitLab che compra
    for spesa in (5000, 10000):     # [ipotesi] spesa annua come un cliente medio Blacksmith
        print(f"tetto illustrativo: {quota*100:.0f}% di {gl_clienti} x {spesa:,} $ = {gl_clienti*quota*spesa/1e6:,.2f} M$/anno")

print()
print("== 5. Prima versione vendibile: costo server al mese [stima] ==")
# 3 AX102 per i job + 1 AX102 per cache/storage, 1 regione UE [ipotesi]
n = 4
mensile = n * 259
attivazione = n * 129
print(f"{n} AX102: {mensile} EUR/mese + {attivazione} EUR attivazione (IVA esclusa)")
# break-even sul solo server al listino GitLab small (0,005 $/vCPU-min)
vcpu = n * 32 - 32  # [ipotesi] la macchina di storage non vende minuti
ricavo_pieno = vcpu * min_mese * gl_vcpu_min
print(f"vCPU vendibili: {vcpu}; ricavo al 100% d'uso al listino GitLab: {ricavo_pieno:,.0f} $/mese")
print(f"uso per pareggiare il solo server: {mensile*eur_usd/ricavo_pieno*100:.2f}%")

print()
print("== 6. La prova piu' piccola (senza clienti) [stima] ==")
# 1 AX102 a ore per una settimana: 0,415 EUR/ora + 129 attivazione [W4042 r.204-210]
ore = 7 * 24
costo_ax102 = 129 + 0.415 * ore
# alternativa: AX42 0,1586 EUR/ora + 49 attivazione [W4042 r.186-192]
costo_ax42 = 49 + 0.1586 * ore
print(f"1 AX102 per {ore} ore: {costo_ax102:.2f} EUR (IVA esclusa)")
print(f"1 AX42 per {ore} ore: {costo_ax42:.2f} EUR (IVA esclusa)")
print("runner GitLab ospitati: 0 EUR per progetti pubblici (fattore di costo 0.0) [Y1049]")
