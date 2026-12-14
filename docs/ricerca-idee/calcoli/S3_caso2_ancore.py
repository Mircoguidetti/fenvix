#!/usr/bin/env python3
"""S3 (giro 5, risposta ai rilievi G4-M3 e G4-M4) - METODO 1. Uso: python3 -I S3_caso2_ancore.py (dalla cartella
calcoli; uscita S3_caso2_ancore.out). Metodo 2 indipendente: S3_caso2_ancore.awk.

Cosa vendiamo e a chi: software per provider KVM medi (candidato 1: livelli DRAM + NVMe; pool come modulo).
Cosa si conta: SOLO GB di RAM vendibile in piu' (100 server x 512 GB) e il loro valore a listino (tetto, 17,97
euro/GB/anno, a noi 25%). Nessun altro numero di mercato.

PARTE 1 (G4-M3): rapporto (A) / pool con X = 10,9 us nel caso 2 (rallentamento fisso), per OGNI scenario VPS,
  letto dalla tabella 3 di S3_pareggio_D.out (metodo 1 del giro 4). Il metodo 2 legge S3_pareggio_D_awk.out.
PARTE 2 (G4-M4): (A) nel VPS medio (p = 0,90) con lo stesso modello di S3_pareggio_D.py e RF_ancora_budget.py
  (a = 1, S_n = 18,2 us, K = 30% al disco "ancora" D0; B = (S_n + D0) x (-ln 0,7); K'(D) = 1 - exp(-B/(S_n + D))):
  - caso 1: K = 30% per ogni D (memoria "idle" definita dal tempo [S1021 r.61-63; RL002 r.217-232]);
  - caso 2, ancora D0 = 25 us (S3 v4) e D0 = 80 us (NVMe comune [R3007 r.169]);
  - caso 2 con tetto K' <= 35% (IPOTESI: non si sposta piu' della quota fredda massima del memo, 25-35%).
PARTE 3 (G4-M4, controllo con una fonte): TMO di Meta fissa il rallentamento (PSI some 0,1% [RL001 r.501-503])
  e con dischi SSD (p99 da 470 us a 9,3 ms nella flotta [RL001 r.302-304]) risparmia 10-19% della memoria
  residente in alcune applicazioni [RL001 r.659-662]. Qui: la D massima per cui il modello da' K' >= 10%.
PARTE 4 (G4-M4): (A) VPS medio se K e' quello MISURATO da Meta a rallentamento fisso (quota della memoria residente
  spostata, per applicazione): SSD 10-19% [RL001 r.659-662], Web su SSD circa 4% [RL001 r.733-735], memoria
  compressa (p90 4 KB circa 40 us [RL001 r.306-307]) 7-12% [RL001 r.656-657]. Container Meta, non VM: INDICATIVO.
"""
import math, re

SN, P, NC, PREZZO = 18.2, 0.90, 100 * 512, 5.99 / 4 * 12
LN07 = -math.log(0.7)


def kp(d0, d):
    return 1 - math.exp(-(SN + d0) * LN07 / (SN + d))


def gb(k):
    return P * NC * k / (1 - k)


print("PARTE 1 (G4-M3): caso 2, rapporto (A) / pool con X = 10,9 us, dalla tabella 3 di S3_pareggio_D.out")
txt = open("S3_pareggio_D.out").read().split("TABELLA 3")[1]
d = None
rap = {}
for riga in txt.splitlines():
    m = re.match(r"\s+D=\s*(\d+) us", riga)
    if m:
        d = int(m.group(1))
        continue
    m = re.match(r"\s+(VPS[^(]*\([^)]*\))\s+\(A\)=\s*(\d+) \|.*X=10\.9:\s+(\d+)", riga)
    if m and d is not None:
        a, pool = int(m.group(2)), int(m.group(3))
        r = a / pool if pool else float("inf")
        rap[(m.group(1).strip(), d)] = r
        print(f"  D={d:3}  {m.group(1).strip():36s} (A)={a:6}  pool={pool:5}  (A)/pool = {r:6.1f}")
for lab, ds in (("D 25-80", (25, 80)), ("D = 120", (120,))):
    v = [r for (s, dd), r in rap.items() if dd in ds]
    print(f"  caso 2, VPS, {lab}: da {min(v):.1f} a {max(v):.1f} volte")
print()
print("PARTE 2 (G4-M4): (A) VPS medio in GB [a noi euro/anno], al variare del disco del provider D")
DS = (6, 25, 60, 80, 120)
print(f"{'lettura':44s}" + "".join(f"{'D=' + str(x):>22s}" for x in DS))
righe = [("caso 1 (K = 30% per ogni D)", lambda x: 0.30),
         ("caso 2, ancora D0 = 25", lambda x: kp(25, x)),
         ("caso 2, ancora D0 = 80", lambda x: kp(80, x)),
         ("caso 2, ancora D0 = 25, tetto K' 35%", lambda x: min(kp(25, x), 0.35)),
         ("caso 2, ancora D0 = 80, tetto K' 35%", lambda x: min(kp(80, x), 0.35))]
for nome, f in righe:
    cel = []
    for x in DS:
        k = f(x)
        a = gb(k)
        cel.append(f"{a:7,.0f} [{a * PREZZO * 0.25:8,.0f}]")
    print(f"{nome:44s}" + "".join(f"{c:>22s}" for c in cel))
print("K' (quota spostata su NVMe) nelle stesse righe:")
for nome, f in righe:
    print(f"{nome:44s}" + "".join(f"{100 * f(x):21.1f}%" for x in DS))
print()
print("PARTE 3: D massima (us) per cui il modello caso 2 da' K' >= 10% (TMO: 10-19% con SSD da p99 470 us - 9,3 ms)")
for d0 in (25, 80):
    dmax = (SN + d0) * LN07 / -math.log(0.9) - SN
    print(f"  ancora D0 = {d0}: K' >= 10% solo se D <= {dmax:.0f} us; K'(D = 470) = {100 * kp(d0, 470):.1f}%;"
          f" K'(D = 9300) = {100 * kp(d0, 9300):.2f}%")
print()
print("PARTE 4: (A) VPS medio con K misurato da Meta (TMO) a rallentamento fisso, GB [a noi euro/anno]")
for k, lab in ((0.04, "Web su SSD"), (0.07, "zswap, minimo"), (0.10, "SSD, minimo"), (0.12, "zswap, massimo"),
               (0.19, "SSD, massimo"), (0.30, "riferimento S3, K = 30%")):
    a = gb(k)
    print(f"  K = {100 * k:4.0f}% ({lab:24s}): {a:7,.0f} GB [{a * PREZZO * 0.25:7,.0f}]")
