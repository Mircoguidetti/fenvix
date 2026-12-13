#!/usr/bin/env python3
"""I1: quanto vale togliere la RAM UGUALE tra sandbox di agenti (dedup), per un cliente.

Cosa vendiamo e a chi: un programma sul nodo che fa condividere le pagine di memoria
identiche tra sandbox simili DELLO STESSO cliente (stessa immagine, stesse librerie),
a chi fa girare molte sandbox di agenti (piattaforme di sandbox, app builder, laboratori
che fanno RL/valutazioni). Ogni numero fuori da questa riga non si conta.

Cosa si conta: risparmio annuo = sandbox contemporanee medie N x GiB usati per sandbox m
x quota IN PIU' tolta dalla dedup f (oltre a quello che gli strumenti gratis gia' fanno)
x prezzo della RAM per GiB-ora p x 8760 ore. Poi la nostra parte (20% del risparmio).

Dati (fonti nei fonti/):
 - p Fargate x86 memoria 0.000001235 USD/GB-s = 0.004446 USD/GB-h (G2055): costo cloud
   della sola RAM, vicino a quanto paga chi compra nodi.
 - p Daytona 0.0162 USD/GiB-h (G2022): prezzo di listino che un cliente paga a una
   piattaforma di sandbox (NON il costo della piattaforma).
 - DSec (G4012): 250 TB DRAM, 380K sandbox contemporanee -> circa 0.66 GB per sandbox
   (capacita', non uso medio).
 - Sandman (I1032): picco 11.858 contemporanee; richiesta 8 GiB; uso medio misurato
   1.9% della memoria richiesta (campione di 198 pod) -> ~0.15 GiB usati.
 - Ambar (G4001): container mediano 396-635 MB.
 - f: 10% / 25% / 40% = SCENARI [deduzione]. AgentZip (G4003) misura molto di piu' sulla
   memoria "propria" della sandbox, ma su 16 fratelli dello stesso compito e senza densita';
   DSec ottiene -40.2% di picco con sola configurazione (gratis), quindi la quota IN PIU'
   per un prodotto pagato e' quella che resta dopo.
"""
ORE = 8760
QUOTA_NOSTRA = 0.20
PREZZI = {"Fargate RAM (G2055)": 0.000001235 * 3600, "Daytona listino (G2022)": 0.0162}
CLIENTI = [
    # nome, sandbox contemporanee medie, GiB usati per sandbox
    ("piattaforma media (ipotesi 2.000 x 0.5 GiB, Ambar mediana)", 2000, 0.5),
    ("laboratorio RL tipo Sandman (5.000 x 0.15 GiB usati)", 5000, 0.15),
    ("laboratorio RL tipo Sandman se si contano 8 GiB richiesti", 5000, 8.0),
    ("scala DSec (380.000 x 0.66 GB)", 380000, 0.66),
]
F = [0.10, 0.25, 0.40]

def risparmio(n, m, f, p):
    return n * m * f * p * ORE

if __name__ == "__main__":
    for nome_p, p in PREZZI.items():
        print(f"== prezzo {nome_p}: {p:.6f} USD/GiB-h")
        for nome, n, m in CLIENTI:
            spesa = n * m * p * ORE
            righe = "  ".join(
                f"f={f:.0%}: risp {risparmio(n, m, f, p):,.0f} / nostra {QUOTA_NOSTRA*risparmio(n, m, f, p):,.0f}"
                for f in F)
            print(f"  {nome}: spesa RAM/anno {spesa:,.0f} USD | {righe}")
