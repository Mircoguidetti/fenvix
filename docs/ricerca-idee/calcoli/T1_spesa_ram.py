#!/usr/bin/env python3
"""T1: ordine di grandezza della spesa in RAM delle sandbox di agenti di due clienti GKE nominati.

Cosa vendiamo e a chi: un componente che libera la RAM delle sandbox degli agenti mentre aspettano,
ad aziende che fanno girare quelle sandbox sul proprio Kubernetes (qui: GKE).
Cosa si conta: solo la RAM delle sandbox (non CPU, non GPU, non modelli), a prezzo di listino.

Prezzo RAM per GiB-ora, forchetta:
 - basso: differenza tra una VM "E" (8 vCPU, 64 GiB) e una "D" (8 vCPU, 32 GiB) di Azure, East US,
   Linux, a consumo (API pubblica prices.azure.com, file T1032-*.json): stessa CPU, 32 GiB in piu';
   si prende il piu' basso tra Intel e AMD;
 - alto: GKE Autopilot, "Pod Memory Price (GiB)" a consumo, Iowa: 0,0049225 $/GiB-ora (T1030 r.186-187).
   Autopilot fa pagare la memoria richiesta dal pod; sui nodi GKE Standard la RAM costa meno
   [non verificato: il listino delle VM Google, T1029, non ha prezzi nel testo].

Ipotesi (non verificate, segnate):
 - GiB per sandbox: 2-4 (Kata su AKS: 2 GiB fissi con template, fonte T1019; 4 e' ipotesi);
 - Mistral: picchi di 30.000 sandbox su un cluster (fonte J5004); media annua tra il 10% e il 100% del picco;
 - Lovable: 200.000 progetti nuovi al giorno (fonte T1011); ore di sandbox per progetto 0,25-1;
 - quota di RAM che liberiamo: 30-50%; nostra parte del risparmio: 25% (come la proposta del candidato 1).
"""
D8s, E8s = 0.384, 0.504      # $/ora, T1032 (Intel v5)
D8as, E8as = 0.344, 0.452    # $/ora, T1032 (AMD v5)
p_intel = (E8s - D8s) / 32
p_amd = (E8as - D8as) / 32
P_AUTOPILOT = 0.0049225   # $/GiB-ora, T1030 r.187
P = (min(p_amd, p_intel), P_AUTOPILOT)
ORE = 8760

def forchetta(nome, sandbox_medie, gib):
    lo = sandbox_medie[0] * gib[0] * P[0] * ORE
    hi = sandbox_medie[1] * gib[1] * P[1] * ORE
    print(f"{nome}: spesa RAM annua {lo/1e6:.2f}-{hi/1e6:.2f} M$")
    print(f"   a noi (libera 30-50%, quota 25%): {lo*0.30*0.25/1e3:.0f}-{hi*0.50*0.25/1e3:.0f} k$/anno")

print(f"prezzo RAM $/GiB-ora: Azure Intel {p_intel:.5f}, Azure AMD {p_amd:.5f}, GKE Autopilot {P_AUTOPILOT:.5f}")
forchetta("Mistral (RL)", (3000, 30000), (2, 4))
# Lovable: sandbox medie accese = progetti/giorno x ore per progetto / 24
forchetta("Lovable", (200000 * 0.25 / 24, 200000 * 1 / 24), (2, 4))
