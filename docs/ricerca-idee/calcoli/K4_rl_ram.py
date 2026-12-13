#!/usr/bin/env python3
"""K4: quanto vale, per un laboratorio che fa RL agentico, liberare la RAM delle sandbox in attesa?

Cosa si conta: SOLO la RAM delle sandbox di rollout (CPU node), espressa come quota del costo GPU della corsa,
e il risparmio massimo teorico se la RAM in attesa venisse liberata. Le GPU servono solo come denominatore.
Due metodi indipendenti:
 (A) dal basso, dati di produzione Amazon Sandman [K4024]: quota memoria 3,3-3,7% del costo GPU (calcolata dagli
     autori), memoria usata 1,9% della richiesta, attesa del modello 74-91% della vita della sandbox.
 (B) dall'alto, per GPU-ora: sandbox per GPU (fonti pubbliche) x GiB per sandbox x prezzo GiB-ora / prezzo GPU-ora.
"""
# ---------- Metodo A (Sandman, K4024) ----------
GPU_H_B200 = 160.645 / 8          # $/GPU-ora, p6-b200 on-demand (K4024 App. B)
MEM_SHARE = (0.033, 0.037)        # memoria delle sandbox / costo GPU (K4024)
WAIT = (0.74, 0.91)               # quota di vita della sandbox in attesa del modello (K4024 fig.1c)
USED = 0.019                      # memoria usata / memoria richiesta (K4024, 198 pod)
print("Metodo A (Sandman, B200 a %.2f $/GPU-ora)" % GPU_H_B200)
for s in MEM_SHARE:
    mem_h = s * GPU_H_B200
    # (A1) recupero ideale della RAM durante l'attesa: si libera la quota 'WAIT' della RAM
    a1 = [s * w for w in WAIT]
    # (A2) semplice ridimensionamento della richiesta (gratis, nessun prodotto): richiesta = 4x l'uso medio
    a2 = s * (1 - min(1.0, 4 * USED))
    print(f"  quota mem {s:.1%}: mem {mem_h:.2f} $/GPU-ora | recupero ideale in attesa {a1[0]:.2%}-{a1[1]:.2%} del costo GPU"
          f" | ridimensionare la richiesta a 4x l'uso: {a2:.2%}")
# Per 1 M$ di GPU spesi in RL
for s in MEM_SHARE:
    print(f"  per 1.000.000 $ di GPU: RAM sandbox {s*1e6:,.0f} $, recupero ideale {s*WAIT[0]*1e6:,.0f}-{s*WAIT[1]*1e6:,.0f} $")

# ---------- Metodo B (per GPU-ora, fonti diverse) ----------
SB_PER_GPU = {"SemiAnalysis Qwen235B (256-360/72)": (256/72, 360/72),   # J5006
              "SemiAnalysis Qwen235B PrimeRL (512/256)": (2.0, 2.0),     # J5006, batch 512 su 64+192 GPU
              "NVIDIA NeMo SWE (512/128)": (4.0, 4.0),                    # I1033, 16 nodi x 8 GPU
              "DeepSWE (512/64)": (8.0, 8.0),                             # K4016
              "Sandman (sandbox-ore per GPU-ora)": (3.30, 3.75)}          # K4024
GIB = (4, 8)                      # GiB richiesti per sandbox (Sandman 8 GiB; DSec esempio 4 GiB)
RAM_PRICE = {"Prime 0,0125": 0.0125, "Fargate 0,00445": 0.000001235*3600, "Modal 0,024": 0.00000667*3600}  # K4009, G2055, G3046
GPU_PRICE = {"H200 3,99": 3.99, "B200 20,08": GPU_H_B200}   # J5011, K4024
print("\nMetodo B: RAM sandbox / costo GPU, e recupero ideale (attesa 74-91%)")
lo, hi = 1, 0
for nome, (r0, r1) in SB_PER_GPU.items():
    for g in GIB:
        for rn, rp in RAM_PRICE.items():
            for gn, gp in GPU_PRICE.items():
                q0, q1 = r0*g*rp/gp, r1*g*rp/gp
                lo, hi = min(lo, q0), max(hi, q1)
print(f"  quota RAM/GPU su tutte le combinazioni: {lo:.2%} .. {hi:.2%}")
print(f"  recupero ideale: {lo*WAIT[0]:.2%} .. {hi*WAIT[1]:.2%} del costo GPU")
# caso centrale: 4 sandbox/GPU, 8 GiB, prezzo Prime, B200
c = 4*8*0.0125/GPU_H_B200
print(f"  caso centrale (4 sb/GPU, 8 GiB, 0,0125 $/GiB-h, B200): {c:.2%}; recupero ideale {c*WAIT[0]:.2%}-{c*WAIT[1]:.2%}")
c2 = 4*8*0.0125/3.99
print(f"  stesso caso con H200 a 3,99: {c2:.2%}; recupero ideale {c2*WAIT[0]:.2%}-{c2*WAIT[1]:.2%}")

# ---------- Il nostro incasso (pilot a percentuale) ----------
print("\nIncasso per noi al 20-30% del risparmio, per ogni 10 M$ di GPU RL all'anno (metodo A, ideale):")
for s in MEM_SHARE:
    for w in WAIT:
        r = s*w*10e6
        print(f"  quota {s:.1%}, attesa {w:.0%}: risparmio {r:,.0f} $/anno -> incasso {0.2*r:,.0f}-{0.3*r:,.0f} $/anno")

# ---------- Contro il rallentamento (J5007 ProRL: azioni +86% -> throughput -21,6%) ----------
# Pareggio: quanto rallentamento della corsa (frazione x) cancella il risparmio ideale?
print("\nPareggio: rallentamento della corsa che annulla il risparmio ideale (metodo A) = quota*attesa")
for s in MEM_SHARE:
    print(f"  quota {s:.1%}: pareggio a +{s*WAIT[0]:.2%} .. +{s*WAIT[1]:.2%} di durata della corsa")

# ---------- Metodo B, righe per caso (non solo l'intervallo globale) ----------
print("\nMetodo B per caso: quota RAM/GPU (8 GiB per sandbox)")
for nome, (r0, r1) in SB_PER_GPU.items():
    for rn, rp in RAM_PRICE.items():
        for gn, gp in GPU_PRICE.items():
            print(f"  {nome:42s} RAM {rn:15s} GPU {gn:11s}: {r0*8*rp/gp:6.2%} .. {r1*8*rp/gp:6.2%}")
