"""C0: quante sandbox entrano in un server con ciascun metodo, contando RAM e CPU insieme (calcolo, nessun banco).
Cosa si conta: per ogni sandbox, RAM media e core medi su un ciclo "lavoro + attesa". Sandbox per server =
min(RAM utile / RAM media, core utili / core medi). Metodo 1: valore atteso con una griglia di quantili della
distribuzione delle attese. Il metodo 2 (densita.awk) fa la stessa cosa con un campionamento casuale.

Dati (provato, lab/exp3-contro-scaleops/risultati/analisi.out): RAM durante l'attesa in MiB
N 354.3, S-zram 179 (media lz4/lzo), S-disco con rilettura 79.9, S-disco pigro 55.6, R 25.0;
CPU di macchina per prova (attesa + ritorno + ricarica di riferimento): N 1.42 s, S-zram 2.78, S-disco 2.32,
S-disco-pigro 2.00, R 5.51 -> costo in più per risveglio = differenza con N.
Ipotesi (stima, da rivedere): server 8 vCPU e 30 GiB (c4-standard-8, come la guida GKE), 90% utilizzabile;
attesa = 75% del ciclo (Ambar 72-81%); il metodo si applica solo se l'attesa supera 3 s (serve tempo per liberare
e per riportare 1,5 s prima), con preavviso perfetto (a favore di tutti); negli ultimi 1,5 s dell'attesa la RAM
è già quella di N; CPU della sandbox mentre lavora = u core (sconosciuto: 0.05, 0.2, 0.5; Ambar: flotte al 5,6-9,1%
dei core)."""
import math, statistics as st, sys

RAM_N = 354.3
MET = {  # nome: (RAM in attesa MiB, CPU in più per risveglio in core-secondi, ritardo mediano al risveglio s)
    "N (niente)": (RAM_N, 0.0, 0.0),
    "S zram": (179.0, 2.78 - 1.42, 0.0),
    "S disco + rilettura": (79.9, 2.32 - 1.42, 0.0),
    "S disco pigro (swap k8s)": (55.6, 2.00 - 1.42, 0.04),
    "R spegni/riaccendi": (25.0, 5.51 - 1.42, 0.81),
}
RAM_SRV, CORE_SRV, UTILE = 30 * 1024, 8, 0.9
ATTESA_MIN, ANTICIPO, QUOTA_ATTESA = 3.0, 1.5, 0.75


def quantili_lognormale(mediana, sigma, n=2000):
    # griglia di quantili (i+0.5)/n con l'inversa della normale (Acklam via math.erf + bisezione semplice)
    out = []
    for i in range(n):
        p = (i + 0.5) / n
        lo, hi = -10.0, 10.0
        for _ in range(60):
            m = (lo + hi) / 2
            if 0.5 * (1 + math.erf(m / math.sqrt(2))) < p:
                lo = m
            else:
                hi = m
        out.append(mediana * math.exp(sigma * (lo + hi) / 2))
    return out


def capacita(attese, ram_m, cpu_scatto, u, quota):
    w_med = st.mean(attese)
    lavoro = w_med * (1 - quota) / quota
    ram_s = cpu_s = 0.0  # MiB*s e core*s per ciclo, in media
    applicato = 0
    for w in attese:
        if w >= ATTESA_MIN and ram_m < RAM_N:
            ram_s += ram_m * (w - ANTICIPO) + RAM_N * ANTICIPO
            cpu_s += cpu_scatto
            applicato += 1
        else:
            ram_s += RAM_N * w
    n = len(attese)
    ciclo = lavoro + w_med
    ram = (ram_s / n + RAM_N * lavoro) / ciclo
    core = (cpu_s / n + u * lavoro) / ciclo
    k_ram, k_cpu = RAM_SRV * UTILE / ram, CORE_SRV * UTILE / core
    return min(k_ram, k_cpu), k_ram, k_cpu, applicato / n


REGIMI = {  # nome: (attese, quota del tempo in attesa) - modello: Ambar 72-81%; utente: Ambar 90% (A) e 66% (D)
    "attese del modello (mediana 2,7 s, sigma 1)": (quantili_lognormale(2.7, 1.0), 0.75),
    "attese di 12 s (banco)": ([12.0], 0.75),
    "attese di 60 s (utente)": ([60.0], 0.90),
    "attese di 600 s (utente via)": ([600.0], 0.90),
}
if __name__ == "__main__":
    for u in (0.05, 0.2, 0.5):
        print(f"\n=== CPU della sandbox mentre lavora: {u} core ===")
        for r, (att, q) in REGIMI.items():
            base = capacita(att, RAM_N, 0, u, q)[0]
            print(f"{r}")
            for m, (ram, cpu, rit) in MET.items():
                k, kr, kc, ap = capacita(att, ram, cpu, u, q)
                lim = "RAM" if kr <= kc else "CPU"
                print(f"   {m:26} {k:6.0f} sandbox ({k / base:4.2f}x; limite {lim}; metodo usato nel {100 * ap:3.0f}% delle attese; "
                      f"ritardo mediano +{rit:.2f} s)")
