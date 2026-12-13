#!/usr/bin/env python3
"""J5: in una corsa di RL agentico, vale di piu' la RAM risparmiata sulle sandbox o il tempo GPU perso
se il recupero della memoria rallenta i compiti?

Cosa si conta: costo all'ora di una corsa RL (GPU + RAM delle sandbox), risparmio di RAM del recupero,
costo in GPU del rallentamento (il compito dura di piu' -> la corsa dura di piu' a parita' di campioni).
Ipotesi del modello: produzione = rollout concorrenti / latenza (SemiAnalysis, J5006), corsa limitata dalla
generazione (trainer in attesa 30-74%, J5006), quindi +x di latenza = +x di durata della corsa.
Due metodi: (A) per ora di corsa; (B) per singolo rollout. Stesso modello, conti fatti in due modi.
"""
G = 72                      # GPU: trainer 48 + generator 24 (J5006, run Qwen3-235B con sandbox Modal)
ROLL = [256, 360]           # rollout concorrenti = sandbox vive (J5006)
PREZZI_GPU = {"Hyperbolic 3.99": 3.99, "Modal 4.99": 4.99, "AWS p5en 7.91": 7.91, "Google 10.85": 10.85}  # J5011
RAM_H = {"Modal": 0.00000667 * 3600, "Fargate": 0.000001235 * 3600}  # $/GiB-ora (G3046, G2055)
GIB = [2, 4]                # GiB per sandbox (ipotesi; 4 GiB = esempio 2vCPU/4GiB in G2033)
ATTESA = (0.72, 0.81)       # quota di tempo in attesa del modello, sandbox RL (G4001: E 72%, H 81%)
RECUP = (0.6, 0.9)          # quota di RAM recuperata durante l'attesa (ipotesi)
X = {"tipo ScaleOps (Ambar-unaware) SWE": 0.16, "tipo ScaleOps DABStep": 0.13,
     "segnali (Ambar) SWE": 0.055, "segnali (Ambar) DABStep": 0.033, "ideale": 0.0}  # G4001

def metodo_a(r, gib, ram, p, x, s):
    gpu_h = G * p
    ram_h = r * gib * ram
    risparmio = ram_h * s
    perdita = gpu_h * x            # la corsa dura (1+x): x ore GPU in piu' per ogni ora di base
    return gpu_h, ram_h, risparmio, perdita

def metodo_b(r, gib, ram, p, x, s, t_roll=600.0):
    # per rollout: ogni rollout occupa 1/r della corsa per t_roll secondi (latenza di base, valore qualsiasi)
    t = t_roll * (1 + x)
    gpu_per_roll = G * p * (t / 3600) / r
    ram_per_roll = gib * ram * (t / 3600) * (1 - s)
    base = G * p * (t_roll / 3600) / r + gib * ram * (t_roll / 3600)
    nuovo = gpu_per_roll + ram_per_roll
    return (nuovo - base) * r / (t_roll / 3600)    # $/ora-di-base di differenza netta (positivo = costa di piu')

print("Netto all'ora = perdita GPU - risparmio RAM (positivo = il recupero COSTA di piu' di quanto fa risparmiare)\n")
for r in ROLL:
    for gib in GIB:
        for rn, ram in RAM_H.items():
            for pn, p in PREZZI_GPU.items():
                smin, smax = ATTESA[0] * RECUP[0], ATTESA[1] * RECUP[1]
                gpu_h, ram_h, _, _ = metodo_a(r, gib, ram, p, 0, 0)
                riga = f"r={r} {gib}GiB RAM {rn:7s} GPU {pn:15s} | GPU {gpu_h:7.1f} $/h, RAM sandbox {ram_h:6.1f} $/h ({100*ram_h/(gpu_h+ram_h):4.1f}%)"
                print(riga)
                for xn, x in X.items():
                    na = [metodo_a(r, gib, ram, p, x, s)[3] - metodo_a(r, gib, ram, p, x, s)[2] for s in (smax, smin)]
                    nb = [metodo_b(r, gib, ram, p, x, s) for s in (smax, smin)]
                    print(f"    {xn:36s} netto A {na[0]:+7.1f}..{na[1]:+7.1f} $/h   B {nb[0]:+7.1f}..{nb[1]:+7.1f} $/h")
print("\nPareggio: sandbox per GPU servite perche' il risparmio di RAM copra il rallentamento x")
print("r*/G = x*p / (GiB*ram*s*(1)) (metodo A); con s = 0.72*0.6..0.81*0.9")
for xn, x in X.items():
    if x == 0: continue
    for pn, p in [("3.99", 3.99), ("10.85", 10.85)]:
        for rn, ram in RAM_H.items():
            v = [x * p / (4 * ram * s) for s in (0.81 * 0.9, 0.72 * 0.6)]
            print(f"  {xn:36s} GPU {pn:5s} RAM {rn:7s} 4GiB: {v[0]:7.1f}..{v[1]:7.1f} sandbox per GPU")
print("\nControllo di ordine di grandezza (ProRL, J5007): azione 0,42->0,78 s, GPU 78->68%, throughput 0,37->0,29")
print(f"  aumento tempo azione {100*(0.78/0.42-1):.1f}%, calo throughput {100*(1-0.29/0.37):.1f}%")
