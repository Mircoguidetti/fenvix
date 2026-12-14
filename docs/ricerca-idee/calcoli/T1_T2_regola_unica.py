#!/usr/bin/env python3
"""REGOLA UNICA per le GPU PROPRIE liberate, applicata allo STESSO modo a T1-A, T1-B, T2-A
(giro 3 della revisione T, rilievi M2, B3, B4).

COSA VENDIAMO E A CHI (riga unica per le tre idee): software che fa lo stesso lavoro con meno GPU, a chi ha GPU
PROPRIE gia' pagate; noi prendiamo il 25% del valore verificato.
COSA SI CONTA: dollari l'anno che il cliente non spende grazie alla capacita' liberata k, quando la sua domanda
cresce di g (IPOTESI: g = 0, 20%, 50%; caso base g = 20%, come T2-A).
REGOLA (una sola formula per tutte e tre):
  - capacita' nuova evitata  = min(g, k) x N  (in "GPU di oggi equivalenti"), al prezzo della capacita' che si
    comprerebbe davvero;
  - GPU che restano libere   = N - N x (1+g)/(1+k)  se positivo; valgono al massimo l'energia se si spengono
    (TETTO: consumo al TDP 350-700 W [T5005 riga 376]; il consumo vero di una GPU poco usata e' piu' basso, non
    verificato quanto [rilievo B4]) a 9,52-14,27 c/kWh [T5006];
  - con g = 0 resta solo l'energia (rilievo B3: prima T2-A metteva 0).
PREZZI della capacita' nuova (come T1_valore.py sezione R e T2_calcoli.py):
  - lavoro a token (T1-A, T2-A): ora-H100 al costo per token della B200 = 1,17/6,3 - 1,17/4,2 $ [T2021, T4007]
    ("chi cresce compra B200" e' una [deduzione], rilievo B5: CoWoS "booked through 2027" [T2030]; per questo
    stampo anche il caso "si ricomprano H100" a 1,17 $/h);
  - posti per modelli (T1-B): RTX PRO 6000 0,68 $/h [T2020 riga 57] - H100 1,17 $/h [T2021].
SECONDO MODO: T1_T2_regola_unica.awk (T1-B: simulazione minuto per minuto con N x (1+g) modelli, indipendente;
T1-A e T2-A: percorso mese per mese per 3 anni con crescita composta, stesso modello: controllo).
"""
import math

ORE = 8760
QUOTA = 0.25
E = (350 * ORE / 1000 * 0.0952, 700 * ORE / 1000 * 0.1427)      # $/anno per GPU spenta, TETTO
B200 = (1.17 / 6.3, 1.17 / 4.2)                                  # $ per ora-H100 di capacita' nuova
RAM_GB_USD = 3066.99 / 64                                        # [T4001]


def regola(N, k, g, p_nuova, util=1.0):
    """valore (capacita' nuova evitata, energia delle GPU che restano libere) in $/anno"""
    evitata = min(g, k) * N * ORE * util * p_nuova
    libere = max(0.0, N - N * (1 + g) / (1 + k))
    return evitata, libere


print("energia per GPU spenta (TETTO, TDP): %.0f-%.0f $/anno; ora-H100 al costo B200: %.3f-%.3f $"
      % (E[0], E[1], B200[0], B200[1]))
print()
print("== T1-A: una H100 propria (in un parco: le 'GPU libere' sono quote di GPU), quota s del tempo-GPU tolta ==")
print("   k = s/(1-s) (stesso lavoro in (1-s) del tempo); util = 1 (GPU piena: e' l'ipotesi del conto 1:1)")
for s in (0.10, 0.25, 0.50):
    k = s / (1 - s)
    for g in (0.0, 0.20, 0.50):
        ev_lo, lib = regola(1, k, g, B200[0])
        ev_hi, _ = regola(1, k, g, B200[1])
        ev_h100, _ = regola(1, k, g, 1.17)
        lo, hi = ev_lo + lib * E[0], ev_hi + lib * E[1]
        print(f"  s={s:.0%} k={k:5.1%} g={g:.0%}: capacita' evitata {ev_lo:5.0f}-{ev_hi:5.0f} $ (a noi {ev_lo*QUOTA:4.0f}-{ev_hi*QUOTA:4.0f});"
              f" + libere {lib:.2f} GPU x energia (tetto) = {lo:5.0f}-{hi:5.0f} $/anno, a noi {lo*QUOTA:4.0f}-{hi*QUOTA:4.0f}"
              f" | se si ricomprano H100: {ev_h100 + lib*E[0]:5.0f}-{ev_h100 + lib*E[1]:5.0f}, a noi {(ev_h100 + lib*E[0])*QUOTA:4.0f}-{(ev_h100 + lib*E[1])*QUOTA:4.0f}")
print("   (tetto di prima, T1_valore.py: crescita >= s, cioe' tutta la capacita' liberata comprata nuova)")
print()
print("== T1-B: 10 modelli 8B, uno per GPU; con il nostro software servono ceil(M x u / 0,60) GPU per M modelli ==")
print("   la domanda che cresce sono modelli NUOVI: M = 10 x (1+g); senza di noi ogni modello nuovo = una GPU nuova")
N = 10
for u in (0.05, 0.20, 0.50):
    for g in (0.0, 0.20, 0.50):
        M = round(N * (1 + g))
        servono = max(1, math.ceil(M * u / 0.60))
        nuove_senza = M - N                       # GPU nuove senza di noi
        nuove_con = max(0, servono - N)           # GPU nuove con noi
        evitate = nuove_senza - nuove_con         # = min(g, k) x N in GPU
        libere = max(0, N - servono)
        ram = M * 16 * RAM_GB_USD / 3             # RAM per parcheggiare M modelli, 3 anni [T4001]
        c_lo, c_hi = evitate * 0.68 * ORE - ram, evitate * 1.17 * ORE - ram
        lo, hi = c_lo + libere * E[0], c_hi + libere * E[1]
        print(f"  u={u:.0%} g={g:.0%}: modelli {M:2d}, GPU con noi {servono:2d}, evitate {evitate}, libere {libere},"
              f" RAM {ram:5.0f} $ | solo capacita' {c_lo:7.0f} - {c_hi:7.0f} (a noi {c_lo*QUOTA:6.0f} - {c_hi*QUOTA:6.0f})"
              f" | con energia (tetto) {lo:7.0f} - {hi:7.0f}, a noi {lo*QUOTA:6.0f} - {hi*QUOTA:6.0f}")
print("   (la formula ceil sovrastima le GPU liberate a uso basso: la simulazione con raffiche e' nell'awk)")
print()
print("== T2-A: 128 H100 proprie, il parco misto da' k di capacita' in piu' (util 80% come T2_calcoli.py) ==")
for k in (0.10, 0.25, 0.64):
    for g in (0.0, 0.20, 0.50):
        ev_lo, lib = regola(128, k, g, B200[0], 0.80)
        ev_hi, _ = regola(128, k, g, B200[1], 0.80)
        ev_h, _ = regola(128, k, g, 1.17, 0.80)
        libi = math.floor(lib)                    # GPU intere che si possono spegnere
        lo, hi = ev_lo + libi * E[0], ev_hi + libi * E[1]
        print(f"  k={k:.0%} g={g:.0%}: capacita' evitata {ev_lo:7.0f}-{ev_hi:7.0f} $ (a noi {ev_lo*QUOTA:6.0f}-{ev_hi*QUOTA:6.0f});"
              f" + {libi:3d} H100 spente x energia (tetto) = {lo:7.0f}-{hi:7.0f} $/anno, a noi {lo*QUOTA:6.0f}-{hi*QUOTA:6.0f}"
              f" | si ricomprano H100: {ev_h + libi*E[0]:7.0f}-{ev_h + libi*E[1]:7.0f}")
