#!/usr/bin/env python3
"""T1-A - SENSIBILITA' del secondo modo (T1_ritenzione.awk) - giro 3 della revisione, rilievo M1.

COSA SI CONTA: la quota s del tempo-GPU di una sessione di agente che si toglie tenendo la KV in HBM durante le
pause (ritenzione "furba": a ogni pausa il minimo tra tenere e non tenere), quando cambiano le tre cose che il
revisore ha indicato:
  phi = quanto costa davvero la HBM tenuta, rispetto al conto 1:1 di T1_ritenzione.awk
        (1:1 = KV x durata / HBM per la KV: vero solo a GPU piena di KV di altre richieste);
  HBM = HBM libera per la KV (H100 60 GB; B200 180 GB [T2030 riga 192] - 16 GB pesi - 4 GB altro = 160 GB);
  BW  = velocita' di ricarica (4 GB/s rete lenta [T1003]; 35 GB/s VAST [T1001 riga 40];
        57,5 GB/s RAM -> GPU misurata su H100 NVL [RG003 riga 1433, articolo di RD002]).
Pause: 1,1 s e 2,03 s (mediana e 90% delle chiamate a strumenti nelle tracce MORI, riportate da RD002
[RG003 riga 154]) piu' 2-30 s [R7001 riga 309].
Valori di phi: 0,25 e 0,5 (GPU non piena, IPOTESI); 1 (conto 1:1); 1,7 (RD002 misura a GPU satura una pendenza
0,023-0,030 GPU-s/s contro 0,0176 del conto 1:1 [RG003 righe 1417-1426]: 0,030/0,0176 = 1,7).
NON CONTATO: i tempi di attesa in coda e la latenza (TTFT): qui solo tempo-GPU.
FAVOREVOLE AL CUNEO: si suppone che senza ritenzione il motore butti SEMPRE la KV nella pausa; RD002 misura che a
carico basso vLLM non la butta (97-100% tenuta a 1,5 richieste/s [RG003 righe 263, 1295]).

METODO: FORMULA IN FORMA CHIUSA (somme aritmetiche). Il controllo e' T1_ritenzione_sens.awk, che fa lo stesso
modello turno per turno con un ciclo: stesso modello, calcolo diverso (NON e' un modello indipendente).
Il controllo indipendente vero e' esterno: RD002 misura il pareggio HBM/RAM t1 su tre GPU [RG003 righe 1577-1630].
"""
KVT = 125_000            # byte per token, Llama-3.1-8B [T1003 riga 432 + deduzione], come T1_ritenzione.awk
SYS, T = 32_000, 20      # [R7001 righe 328, 349]
PN_OFF = 10_000          # prefill dei token nuovi con offload: IPOTESI media, come T1_ritenzione.awk
DV, OV, VV = (1000, 5000), (300, 1000), (71, 176)          # IPOTESI / [T4007], come T1_ritenzione.awk
W_TUTTE = (1.1, 2.03, 2, 10, 30)
W_R7001 = (2, 10, 30)


def ctx_out(t, D, O):
    """contesto dopo il turno t (prompt + t turni di D in ingresso e O in uscita)"""
    return SYS + t * (D + O)


def quota(caso, P, BW, HBM, phi, D, O, v, w):
    Pn = P if caso == "ricalcolo" else PN_OFF
    comune = SYS / Pn + T * D / Pn
    # decode: somma su t=1..T di (SYS + tD + (t-1)O) x KVT x (O/v) / HBM, in forma chiusa
    comune += KVT * (O / v) / HBM * (T * SYS + D * T * (T + 1) / 2 + O * T * (T - 1) / 2)
    # pause t=1..T-1: somma dei contesti in forma chiusa
    somma_ctx = (T - 1) * SYS + (D + O) * (T - 1) * T / 2
    if caso == "ricalcolo":
        alt = somma_ctx / P
        tieni = phi * KVT * w / HBM * somma_ctx
        furba = min(alt, tieni)            # lineari tutte e due nel contesto: stessa scelta a ogni pausa
    elif caso == "blocca":
        alt = KVT * somma_ctx / BW
        tieni = phi * KVT * w / HBM * somma_ctx
        furba = min(alt, tieni)
    else:  # sovrapposta: alt = kv^2/(2 BW HBM), quadratica: tenere conviene solo se kv > 2 phi w BW
        alt = sum((KVT * ctx_out(t, D, O)) ** 2 / (2 * BW * HBM) for t in range(1, T))
        # tenere costa phi x kv x w / HBM; conviene quando kv > soglia = 2 x phi x w x BW (pareggio in forma chiusa)
        soglia = 2 * phi * w * BW
        furba = 0.0
        for t in range(1, T):
            kv = KVT * ctx_out(t, D, O)
            furba += phi * kv * w / HBM if kv > soglia else kv * kv / (2 * BW * HBM)
    base = comune + alt
    return 1 - (comune + furba) / base


def intervallo(caso, P, BW, HBM, phi, pause):
    vals = [quota(caso, P, BW, HBM, phi, D, O, v, w) for D in DV for O in OV for v in VV for w in pause]
    return min(vals), max(vals)


print("== 1) Pausa di pareggio contro la ricarica (oltre questa durata tenere la KV in HBM costa di piu') ==")
print("   ricarica che BLOCCA la GPU: t = HBM / (phi x BW)")
for HBM, gpu in ((60e9, "H100, 60 GB"), (160e9, "B200, 160 GB")):
    for BW in (4e9, 35e9, 57.5e9):
        riga = "  ".join(f"phi={phi:<4}: {HBM / (phi * BW):6.1f} s" for phi in (0.25, 0.5, 1, 1.7))
        print(f"  {gpu:13s} BW={BW/1e9:4.1f} GB/s | {riga}")
print("   ricarica SOVRAPPOSTA al calcolo, contesto 100.000 token (12,5 GB): t = kv / (2 x phi x BW)")
for BW in (4e9, 35e9, 57.5e9):
    riga = "  ".join(f"phi={phi:<4}: {100_000 * KVT / (2 * phi * BW):6.2f} s" for phi in (0.25, 0.5, 1, 1.7))
    print(f"  (non dipende dalla HBM) BW={BW/1e9:4.1f} GB/s | {riga}")
print("   contro il RICALCOLO: t = HBM / (phi x P x KVT)")
for HBM, gpu in ((60e9, "H100, 60 GB"), (160e9, "B200, 160 GB")):
    for P in (5000, 20000):
        riga = "  ".join(f"phi={phi:<4}: {HBM / (phi * P * KVT):6.1f} s" for phi in (0.25, 0.5, 1, 1.7))
        print(f"  {gpu:13s} P={P:5d} tok/s | {riga}")
print("   pause degli agenti: 1,1 s mediana e 2,03 s al 90% (MORI, in RD002 [RG003 riga 154]); 2-30 s [R7001 riga 309]")
print()
print("== 2) Controllo esterno: pareggio HBM/RAM t1 MISURATO da RD002 (Llama-3.1-70B, TP4, ricarica sovrapposta) ==")
for nome, a1, b2, t1_scritto in (("H100 NVL", 0.0176, 0.02, 1.13), ("A100 SXM", 0.0232, 0.02, 0.86)):
    print(f"  {nome}: alpha1 = {a1} GPU-s/s, beta2 = {b2} GPU-s -> t1 = beta2/alpha1 = {b2/a1:.2f} s (scritto: {t1_scritto} s)")
print("  L40S: t1 scritto 0,17 s [RG003 riga 1625 e seguenti]")
print(f"  H100 NVL con la pendenza misurata a GPU satura (0,023-0,030): t1 = {0.02/0.030:.2f}-{0.02/0.023:.2f} s")
print(f"  H100 NVL caricando TUTTO il trasferimento su 4 GPU (0,19 GPU-s [RG003 riga 1447]): t1 = {0.19/0.0176:.1f} s"
      " (tetto prudentissimo: 2,75 GB trasferiti contro 0,98 GB contati nella HBM)")
print("  RD002 ne conclude: t1 ~ 1 s 'is short enough that we offload at suspension' [RG003 righe 672-678].")
print()
print("== 3) Quota s di tempo-GPU tolta dalla ritenzione furba (min - max su D, O, v e pausa) ==")
print("   colonne: pause 1,1-30 s (tutte) | pause 2-30 s (R7001, come T1_ritenzione.awk)")
CASI = [("ricalcolo", 5000, 0, "senza offload, P=5000"), ("ricalcolo", 20000, 0, "senza offload, P=20000")]
for BW in (4e9, 35e9, 57.5e9):
    CASI.append(("blocca", 0, BW, f"offload, ricarica blocca, BW={BW/1e9:.1f}"))
for BW in (4e9, 35e9, 57.5e9):
    CASI.append(("sovrapposta", 0, BW, f"offload, ricarica sovrapposta, BW={BW/1e9:.1f}"))
for HBM, gpu in ((60e9, "H100 (60 GB per la KV)"), (160e9, "B200 (160 GB per la KV)")):
    for phi in (0.25, 0.5, 1, 1.7):
        print(f"  -- {gpu}, phi = {phi}")
        for caso, P, BW, nome in CASI:
            a = intervallo(caso, P, BW, HBM, phi, W_TUTTE)
            b = intervallo(caso, P, BW, HBM, phi, W_R7001)
            print(f"     {nome:42s} s = {100*a[0]:5.1f}% - {100*a[1]:5.1f}% | {100*b[0]:5.1f}% - {100*b[1]:5.1f}%")
print()
print("Lettura: phi=1, H100, BW=35, pause 2-30 s deve ridare T1_ritenzione.out (0,0% - 0,0% blocca; sovrapposta 0,0%).")
