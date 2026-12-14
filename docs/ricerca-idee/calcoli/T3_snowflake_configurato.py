#!/usr/bin/env python3
"""T3 idea 1 RIFATTA per un cliente GIA' CONFIGURATO (rilievo A3 della revisione).

COSA SI CONTA
- Quanto risparmia in un anno un cliente Snowflake che ha gia' fatto tutto quello che si fa con la configurazione
  (AUTO_SUSPEND 60 s, X-Small, result cache acceso), se le query delle dashboard passano su DuckDB.
  Per la regola severa conta solo il risparmio che resta DOPO la configurazione.
- Metodo B' (dal basso, FORMULA): scenari di uso delle dashboard -> secondi fatturati da Snowflake.
  Il secondo modo indipendente e' T3_snowflake_configurato.awk (SIMULAZIONE secondo per secondo).
- Metodo A' (dall'alto): come Metodo A di T3_snowflake_bi.py ma togliendo prima il 20-40% che la
  configurazione toglie da sola [T3025 riga 45, venditore MotherDuck].

FONTI (docs/ricerca-idee/fonti/)
- T3027: minimo fatturato 60 s a ogni ripresa del warehouse, poi al secondo.
- T3025 righe 47, 52, 105-121: AUTO_SUSPEND 60 s; result cache; esempio dashboard: 10 query per refresh,
  4 s per query, 12 refresh/ora, 8 h x 22 giorni; X-Small = 1 credito/h; 3 $/credito; MotherDuck 0,25 $/CU-h.
- T4002: il result cache e' ACCESO di default (USE_CACHED_RESULT) e serve solo query IDENTICHE su dati NON
  cambiati (anche il riordino delle micro-partizioni lo invalida): e' gia' dentro la bolletta di oggi.
- T3036 riga 129: macchina DuckDB 8 vCPU a 0,75 $/h (IPOTESI del blogger, non un listino).
- R2005 righe 237, 385, 745: interactive warehouse: minimo fatturato 1 ora a ogni ripresa, AUTO_SUSPEND minimo
  1 ora, query oltre 5 s rimandate a un warehouse normale. Prezzo NON verificato (R2006 bloccata): non calcolato.
IPOTESI NOSTRE: frequenza di caricamento dei dati; arrivi delle query degli utenti esterni (Poisson);
costo della sincronizzazione verso DuckDB = 0 (non misurato: il risparmio vero e' PIU' BASSO).

AGGIUNTE DEL GIRO 2 DELLA REVISIONE (rilievo M3)
- (a) Motore DuckDB pagato AL SECONDO, come nell'esempio della fonte: 0,25 $/CU-ora, 1-4 CU [T3025 righe
  113-119, venditore MotherDuck], oltre alla macchina sempre accesa (ipotesi del blogger [T3036]). La scelta del
  motore decide l'esito: lo stampo con tutti e due.
- (b) Result cache NON garantito: "Meeting all these conditions does not guarantee that Snowflake reuses the query
  results" [T4002]. rho = quota dei refresh su dati invariati che Snowflake serve davvero dal result cache:
  1,0 (ipotesi favorevole a Snowflake, quella di prima), 0,5, 0,0. IPOTESI: nessuna fonte da' rho.
- (c) Metodo A' con il costo del motore: con motore al secondo il "risparmio per query 80-95%" e' gia' netto
  (T3025 riga 119: "over 95%" con fatturazione al secondo); con macchina sempre accesa va tolto il suo costo
  (6.480 $/anno). Clienti per 1 M$: MINIMO necessario, sotto ipotesi (sincronizzazione non contata).
"""
import math

FEE = 0.25
PREZZI = (2.0, 3.0)                     # $/credito
VM = 0.75                               # $/h [T3036, ipotesi altrui]

MD = 0.25                               # $/CU-ora, motore al secondo [T3025 riga 118]
CU = (1, 4)                             # [T3025 righe 118-119]

def interna(L_min, R_min=5, nq=10, t=4, ore=176, rho=1.0):
    """Dashboard interna: refresh ogni R minuti in orario d'ufficio; dati caricati ogni L minuti.
    Un refresh costa solo se i dati sono cambiati dall'ultimo (altrimenti result cache [T4002])."""
    giorni = ore / 8                      # 8 ore al giorno [T3025]
    per_giorno = 8 * 60 / R_min
    calcolati = min(per_giorno, max(1.0, 8 * 60 / L_min))   # almeno 1 al giorno (dati nuovi dalla notte)
    calcolati = calcolati + (1 - rho) * (per_giorno - calcolati)   # (giro 2) cache non garantito
    # (correzione trovata dal confronto con la simulazione awk: prima usavo min(1, R/L) su tutte le ore,
    #  che per i dati caricati 1 volta al giorno dava 0,2 crediti invece di 0,6)
    E = nq * t                          # secondi di esecuzione per refresh (query in fila)
    gap = R_min * 60
    fatt = max(60, E + 60) if gap >= E + 60 else gap   # esecuzione + 60 s di AUTO_SUSPEND, minimo 60 s
    sec = giorni * calcolati * fatt
    return sec / 3600                    # crediti al mese (X-Small = 1 credito/h)

def esterna(lam_min, t=4, ore=720):
    """Dashboard date ai clienti, 24/7, query con filtri diversi (niente result cache), arrivi Poisson.
    Frazione di tempo fatturata = 1 - exp(-lambda*(t+60)) (il warehouse resta acceso se la prossima query
    arriva entro t+60 s); se il carico supera 1 warehouse si paga almeno il carico (cluster in piu')."""
    lam = lam_min / 60
    frac = max(1 - math.exp(-lam * (t + 60)), lam * t)
    return ore * frac

print("METODO B' (dal basso, cliente gia' configurato), $ al mese e $ l'anno a noi")
print("Scenario | crediti/mese | Snowflake $/mese (2-3 $) | DuckDB VM $/mese | risparmio $/anno | a noi 25%")
righe = []
for L, nome in ((5, "interna, dati ogni 5 min"), (60, "interna, dati ogni ora"), (1440, "interna, dati 1 volta al giorno")):
    cr = interna(L)
    righe.append((nome, cr, 176))
for lam in (0.2, 1, 5, 20):
    righe.append((f"esterna 24/7, {lam} query/min", esterna(lam), 720))
for nome, cr, ore in righe:
    vm = VM * ore
    s_lo = max(cr * PREZZI[0] - vm, 0) * 12
    s_hi = max(cr * PREZZI[1] - vm, 0) * 12
    print(f"  {nome:34s} | {cr:7.1f} | {cr*PREZZI[0]:7.0f}-{cr*PREZZI[1]:7.0f} | {vm:6.0f} | {s_lo:7.0f}-{s_hi:7.0f} | {s_lo*FEE:6.0f}-{s_hi*FEE:6.0f}")
print("  (per cliente con 1-4 dashboard di questo tipo moltiplicare per il numero; sincronizzazione non contata)")

def duck_al_secondo(lavoro_s, cu):
    return lavoro_s / 3600 * cu * MD     # $ al mese

print("\n(giro 2) METODO B' con motore DuckDB AL SECONDO [T3025:113-119] e result cache non garantito [T4002]")
print("Scenario | rho | crediti/mese | Snowflake $/mese (2-3 $) | DuckDB al secondo $/mese (1-4 CU) | risparmio $/anno | a noi 25%")
lav_int = 22 * 96 * 40                   # secondi di esecuzione al mese: tutte le query vanno su DuckDB (84.480 s [T3025:116])
for L, nome in ((5, "interna, dati ogni 5 min"), (60, "interna, dati ogni ora"), (1440, "interna, dati 1 volta al giorno")):
    for rho in ((1.0,) if L == 5 else (1.0, 0.5, 0.0)):
        cr = interna(L, rho=rho)
        d_lo, d_hi = duck_al_secondo(lav_int, CU[0]), duck_al_secondo(lav_int, CU[1])
        s_lo = max(cr * PREZZI[0] - d_hi, 0) * 12
        s_hi = max(cr * PREZZI[1] - d_lo, 0) * 12
        print(f"  {nome:34s} | {rho:3.1f} | {cr:6.1f} | {cr*PREZZI[0]:5.0f}-{cr*PREZZI[1]:5.0f} | {d_lo:6.2f}-{d_hi:6.2f} | {s_lo:6.0f}-{s_hi:6.0f} | {s_lo*FEE:5.0f}-{s_hi*FEE:5.0f}")
for lam in (0.2, 1, 5, 20):
    cr = esterna(lam)
    lav = lam / 60 * 720 * 3600 * 4
    d_lo, d_hi = duck_al_secondo(lav, CU[0]), duck_al_secondo(lav, CU[1])
    s_lo = max(cr * PREZZI[0] - d_hi, 0) * 12
    s_hi = max(cr * PREZZI[1] - d_lo, 0) * 12
    print(f"  {'esterna 24/7, ' + str(lam) + ' query/min':34s} | --- | {cr:6.1f} | {cr*PREZZI[0]:5.0f}-{cr*PREZZI[1]:5.0f} | {d_lo:6.2f}-{d_hi:6.2f} | {s_lo:6.0f}-{s_hi:6.0f} | {s_lo*FEE:5.0f}-{s_hi*FEE:5.0f}")
print("  (motore al secondo = prezzo di MotherDuck, venditore e concorrente; sincronizzazione non contata: TETTO)")

print("\nMETODO A' (dall'alto): spesa x (1 - c) x quota BI x instradabile x risparmio per query x 25%")
print("  c = parte che la configurazione toglie da sola, 20-40% [T3025:45, venditore]; il result cache non si")
print("  toglie di nuovo perche' e' acceso di default ed e' gia' nella bolletta [T4002].")
for spesa in (100_000, 300_000):
    lo = spesa * (1 - 0.40) * 0.30 * 0.54 * 0.80 * FEE
    hi = spesa * (1 - 0.20) * 0.50 * 0.85 * 0.95 * FEE
    print(f"  spesa {spesa}: a noi {lo:.0f}-{hi:.0f} $/anno (prima, senza togliere c: "
          f"{spesa*0.30*0.54*0.80*FEE:.0f}-{spesa*0.50*0.85*0.95*FEE:.0f})")
    print(f"    clienti per 1 M$/anno: {1e6/hi:.0f}-{1e6/lo:.0f} (MINIMO necessario, motore al secondo; ipotesi)")
    lo_vm = max(spesa * (1 - 0.40) * 0.30 * 0.54 * 0.80 - 6480, 0) * FEE
    hi_vm = max(spesa * (1 - 0.20) * 0.50 * 0.85 * 0.95 - 6480, 0) * FEE
    n_vm = f"{1e6/hi_vm:.0f}-{(1e6/lo_vm if lo_vm > 0 else float('inf')):.0f}"
    print(f"    (giro 2) con macchina DuckDB sempre accesa, 6.480 $/anno tolti: a noi {lo_vm:.0f}-{hi_vm:.0f} $/anno; clienti per 1 M$: {n_vm}")
