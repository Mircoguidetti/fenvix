#!/usr/bin/env python3
"""R3 - valore per cliente dei due candidati 'potenza' (giro 13). Rifatto in R3_kw_gpu.awk.

Candidato A: piu' server GPU (Hopper/A100/AMD) negli stessi kW gia' contrattati in colocation.
  Cliente tipo: 1.000 kW IT contrattati; server HGX H100 da 10,2 kW di targa [R3001 r. sez. 6.1].
  Guadagno di capacita' g: 0,10 (Meta, limite all'80% del TDP, ~10% throughput [R3045]);
  0,19 (Lambda 19 nodi invece di 16, B200 con Nvidia DPS [R3011]); 0,266 (OCP, aritmetica sul
  picco 79% delle tracce di inferenza [R3001 tab.5]).  Su Hopper il guadagno NON e' misurato.
  Modo 1 (kW evitati): 1000*g kW non affittati * prezzo $/kW-mese [R3017: 107-157 Montreal,
  335-480 Singapore; R3019: ~196 Nord America] * 12.
  Modo 2 (margine delle GPU in piu'): server in piu' = floor(1000*(1+g)/10.2) - floor(1000/10.2);
  8 GPU per server; margine/ora = noleggio - (1,69 ammortamento + 0,21 elettricita') [C035];
  noleggio 2,35 (contratto 1 anno, mar 2026 [B032]), 3,00 ("approaching $3" [R3025]),
  3,29 (indice spot H100 dic 2026 [R3021]); utilizzo 0,8 = IPOTESI.
Candidato B: kW "interrompibili" venduti dal colocation sulla potenza affittata e non usata.
  Cliente tipo: colocation con 10.000 kW affittati; usati 60% [R3037: Flexential "60%",
  N. Virginia 1.200 su 2.000 MW]; quota rivendibile del margine f = 0,25/0,375/0,5 (IPOTESI);
  sconto del kW interrompibile d = 0,5 (IPOTESI, nessun prezzo pubblico trovato).
  Modo 1 (ricavo nuovo): 10000*0,4*f * p*(1-d) * 12.
  Modo 2 (costruzione evitata): kW liberati * costo di costruzione 11.500-12.000 $/kW [R3017]
  / vita 25-20-15 anni [R3025: Microsoft porta i data center da 15 a 25 anni].
Quota nostra: 20% (IPOTESI; Hammerhead dichiara "share of the additional value" senza numero [R3028]).
"""
import math

FEE = 0.20

print("=== Candidato A: 1.000 kW IT, server H100 10,2 kW ===")
base = math.floor(1000 / 10.2)
print(f"server di base: {base} ({base*8} GPU)")
scen = [("basso", 0.10, 107, 2.35), ("medio", 0.19, 196, 3.00), ("alto", 0.266, 480, 3.29)]
for nome, g, p, r in scen:
    v1 = 1000 * g * p * 12
    extra = math.floor(1000 * (1 + g) / 10.2) - base
    gpu = extra * 8
    m = r - (1.69 + 0.21)
    v2 = gpu * m * 8760 * 0.8
    print(f"{nome}: g={g} p={p} r={r} | modo1 kW evitati={v1:,.0f} $/anno (nostro 20%={v1*FEE:,.0f})"
          f" | modo2 server+{extra} GPU+{gpu} margine/h={m:.2f} -> {v2:,.0f} $/anno (nostro 20%={v2*FEE:,.0f})")

print("=== Candidato B: colocation 10.000 kW affittati, usati 60% ===")
scenB = [("basso", 0.25, 107, 11500, 25), ("medio", 0.375, 196, 11750, 20), ("alto", 0.5, 480, 12000, 15)]
for nome, f, p, capex, vita in scenB:
    kw = 10000 * 0.4 * f
    v1 = kw * p * (1 - 0.5) * 12
    v2 = kw * capex / vita
    print(f"{nome}: f={f} kW rivenduti={kw:,.0f} p={p} | modo1 ricavo={v1:,.0f} $/anno (nostro 20%={v1*FEE:,.0f})"
          f" | modo2 capex evitato annuo={v2:,.0f} $/anno (nostro 20%={v2*FEE:,.0f})")

print("=== A per GPU di base (confronto con la scheda C-2, 406-608 EUR/GPU/anno di bolletta) ===")
for nome, g, p, r in scen:
    print(f"{nome}: modo1 {1000*g*p*12/784:,.0f} $/GPU/anno")
