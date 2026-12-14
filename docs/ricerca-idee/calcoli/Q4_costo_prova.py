#!/usr/bin/env python3
"""Q4 - Costo della prima prova su AWS (NON eseguita, NON autorizzata) e valore per un cliente tipo.

Cosa vendiamo e a chi: software che divide il lavoro dell'inferenza (prefill / decode) tra GPU di tipi diversi,
a chi fa girare modelli aperti su GPU proprie o noleggiate; pagato con una percentuale del costo per token risparmiato.

Cosa si conta qui:
  A) costo in dollari delle ore-istanza AWS di una prima prova (solo calcolo ore x prezzo orario pubblico);
  B) valore annuo per un cliente tipo che noleggia H100 su AWS, con le percentuali di risparmio pubblicate.
Non si conta: dischi EBS, traffico di rete, tasse, IVA, sconti (piccoli o non letti: vedi "non verificato").

Prezzi: AWS EC2 On-Demand, Linux, US East (N. Virginia), file prezzi pubblicato 2026-12-11T17:48:25Z
[fonte: Q4026]. GPU per istanza: pagine AWS [fonte: Q4022 g6e, Q4023 p5, Q4024 g5, Q4025 g6].
Secondo metodo indipendente: Q4_costo_prova.awk (somma ora per ora, prezzi scritti di nuovo a mano).
"""

# Prezzo orario on-demand ($/ora) e numero di GPU per istanza.
ISTANZE = {
    # nome            prezzo $/h      GPU   tipo GPU          memoria GPU
    "p5.4xlarge":   (6.88,          1, "H100 80GB HBM3"),     # Q4026; 1 H100 [Q4023]
    "p5.48xlarge":  (55.04,         8, "H100 80GB HBM3"),     # Q4026; 8 H100 [Q4023]
    "p4d.24xlarge": (21.957642,     8, "A100 40GB"),          # Q4026; GPU: non letta su pagina AWS in questo giro
    "g6e.xlarge":   (1.861,         1, "L40S 48GB GDDR6"),    # Q4026; 1 L40S [Q4022]
    "g6e.12xlarge": (10.4926400,    4, "L40S 48GB GDDR6"),    # Q4026; 4 L40S [Q4022]
    "g5.xlarge":    (1.006,         1, "A10G 24GB"),          # Q4026; 1 A10G [Q4024]
    "g6.xlarge":    (0.8048,        1, "L4 24GB"),            # Q4026; 1 L4 [Q4025]
}


def prezzo(n):
    return ISTANZE[n][0]


# ---------------------------------------------------------------- A) prima prova
# Modello piccolo (classe 8B in BF16, entra in una GPU da 24-80 GB): ipotesi di lavoro, da decidere.
# Ogni fase: (descrizione, {istanza: quante}, ore). Le ore sono IPOTESI (pianificazione), non misure.
FASI_PROVA_1 = [
    ("installazione e messa a punto (1 H100 + 1 L40S)", {"p5.4xlarge": 1, "g6e.xlarge": 1}, 8),
    ("base omogenea H100: 2 x H100 aggregato", {"p5.4xlarge": 2}, 4),
    ("base omogenea L40S: 2 x L40S aggregato", {"g6e.xlarge": 2}, 4),
    ("misto A: prefill 1 H100, decode 2 L40S", {"p5.4xlarge": 1, "g6e.xlarge": 2}, 4),
    ("misto B: prefill 1 H100, decode 2 A10G", {"p5.4xlarge": 1, "g5.xlarge": 2}, 4),
]
MARGINE_RIPETIZIONI = 1.5  # IPOTESI: +50% di ore per prove ripetute/errori

# Prova 2 facoltativa, modello grande (classe 70B): stesso schema su istanze da 8 H100 e 4 L40S.
FASI_PROVA_2 = [
    ("misto 70B: prefill 8 H100, decode 4 L40S", {"p5.48xlarge": 1, "g6e.12xlarge": 1}, 4),
    ("base 70B: 8 H100 aggregato", {"p5.48xlarge": 1}, 4),
]


def costo_fasi(fasi):
    tot = 0.0
    righe = []
    for desc, mix, ore in fasi:
        orario = sum(prezzo(n) * q for n, q in mix.items())
        c = orario * ore
        tot += c
        righe.append((desc, orario, ore, c))
    return tot, righe


def stampa_prova(nome, fasi, margine):
    tot, righe = costo_fasi(fasi)
    print(f"== {nome}")
    for desc, orario, ore, c in righe:
        print(f"  {desc:48s} {orario:8.3f} $/h x {ore:2d} h = {c:8.2f} $")
    print(f"  totale senza margine: {tot:8.2f} $ ; ore-istanza di calendario: {sum(f[2] for f in fasi)} h")
    print(f"  totale con margine x{margine}: {tot * margine:8.2f} $")
    return tot


# ---------------------------------------------------------------- controllo di coerenza dei prezzi
def controllo_prezzi():
    per_gpu_48 = prezzo("p5.48xlarge") / 8
    print(f"controllo: p5.48xlarge/8 = {per_gpu_48:.4f} $/GPU-h ; p5.4xlarge = {prezzo('p5.4xlarge'):.4f} $/GPU-h")
    per_gpu_g6e12 = prezzo("g6e.12xlarge") / 4
    print(f"controllo: g6e.12xlarge/4 = {per_gpu_g6e12:.4f} $/GPU-h ; g6e.xlarge = {prezzo('g6e.xlarge'):.4f} $/GPU-h")
    print(f"rapporto prezzo per GPU H100 / L40S = {prezzo('p5.4xlarge') / prezzo('g6e.xlarge'):.2f} ; "
          f"H100 / A10G = {prezzo('p5.4xlarge') / prezzo('g5.xlarge'):.2f} ; "
          f"H100 / L4 = {prezzo('p5.4xlarge') / prezzo('g6.xlarge'):.2f}")


# ---------------------------------------------------------------- B) valore per un cliente tipo
# Cliente tipo: N GPU H100 noleggiate su AWS on-demand tutto l'anno (tetto alto: chi ha prenotazioni o neocloud paga
# meno, NON verificato in questo giro). Risparmi PUBBLICATI (articoli, simulazione + prova reale):
#  - 10%: Splitwise-HA (prefill H100, decode A100) "1.18x more throughput at 10% lower cost" a pari potenza [Q4004]
#  - 25%: Splitwise-AA stessa portata di Baseline-H100 "at 25% lower cost" (GPU vecchie, stesso tipo) [Q4004]
#  - 0%: vLLM "Disaggregated prefill DOES NOT improve throughput" [Q4027]
# Quota nostra 25% del risparmio (come T1/T2, IPOTESI). Ore anno 8760.
ORE_ANNO = 8760
QUOTA_NOSTRA = 0.25
RISPARMI = [0.0, 0.10, 0.25]
PARCHI = [16, 64, 256]


def valore_cliente():
    print("== valore annuo per cliente (H100 su AWS on-demand, 24/7)")
    g = prezzo("p5.48xlarge") / 8
    for n in PARCHI:
        spesa = n * g * ORE_ANNO
        cell = " ; ".join(f"risp {int(r*100):2d}% -> cliente {spesa*r/1000:7.1f} k$, noi {spesa*r*QUOTA_NOSTRA/1000:6.1f} k$"
                          for r in RISPARMI)
        print(f"  {n:4d} H100: spesa {spesa/1e6:6.3f} M$/anno | {cell}")


# ---------------------------------------------------------------- dimensione della cache KV da spostare (illustrativo)
# Architettura classe Llama-3.1-8B: 32 strati, 8 teste KV, dimensione testa 128, BF16 (2 byte).
# NON verificato in questo giro (configurazione pubblica del modello non letta qui): solo ordine di grandezza.
def kv_trasferimento():
    strati, teste_kv, dim, byte = 32, 8, 128, 2
    per_token = strati * teste_kv * dim * 2 * byte  # K e V
    print(f"== cache KV per token (classe 8B, BF16): {per_token} byte = {per_token/1024:.0f} KiB")
    for prompt in (1000, 4000, 16000):
        mb = per_token * prompt / 1e6
        for gbps in (20, 100):  # g6e.xlarge "Up to 20" Gbps [Q4022]; p5.4xlarge 100 Gbps EFA [Q4023]
            s = per_token * prompt * 8 / (gbps * 1e9)
            print(f"  prompt {prompt:6d} token: {mb:8.1f} MB ; a {gbps:3d} Gbit/s = {s*1000:7.1f} ms (rete ideale)")


if __name__ == "__main__":
    controllo_prezzi()
    t1 = stampa_prova("PROVA 1 (modello 8B, 1 GPU per istanza)", FASI_PROVA_1, MARGINE_RIPETIZIONI)
    t2 = stampa_prova("PROVA 2 facoltativa (modello 70B)", FASI_PROVA_2, MARGINE_RIPETIZIONI)
    print(f"== PROVA 1 + PROVA 2 con margine: {(t1 + t2) * MARGINE_RIPETIZIONI:.2f} $")
    valore_cliente()
    kv_trasferimento()
