#!/usr/bin/env python3
"""S3 (giro 2) - Quanti GB in piu' da' il pool di RAM tra server DOPO i livelli locali, in funzione della
latenza di rete per pagina. Risponde ai rilievi S3-2 e S3-7 della revisione: prima (C) era scritto 0 a mano.

Cosa vendiamo e a chi: un software per provider di hosting e MSP medi con server KVM (Proxmox, OpenStack, VPS)
che fa vendere piu' RAM sui server che hanno gia'. Si contano SOLO i GB di RAM vendibili in piu' oltre i livelli
locali DRAM+NVMe (candidato 1), e il loro valore a listino (tetto). Non si conta: DRAM non comprata, NVMe, rete.

METODO 1 (questo file): formula continua + bisezione.

Modello "stesso rallentamento ammesso" (IPOTESI, dichiarata):
  - Le pagine di un server hanno frequenze di accesso diverse. Ordinate dalla piu' calda alla piu' fredda,
    la frequenza della pagina in posizione x (x da 0 a 1, quota della RAM) e' x^(-a) (legge di Zipf,
    esponente a = IPOTESI, si fa variare 0,8 / 1,0 / 1,2; nessuna fonte lo misura per VM KVM).
  - Spostare una pagina fuori dalla DRAM costa (sua frequenza) x (latenza del livello dove va).
  - Il candidato 1 sposta su NVMe la quota k piu' fredda (k = 30%, dal memo). Questo fissa il "rallentamento
    ammesso" B = L_nvme x (somma delle frequenze delle pagine spostate).
  - Con il pool: le pagine spostate piu' calde vanno nella RAM remota (latenza L_pool), fino alla capacita' c;
    il resto su NVMe. Si sposta la quota f piu' grande che non supera lo stesso B.
    GB in piu' = (f - k) x RAM dei server limitati dalla RAM x u.
  - Se L_pool >= L_nvme il pool non serve (meglio l'NVMe, che non ha limite di capacita'): f = k.

Latenze (per una pagina da 4 KiB, page fault completo):
  L_nvme = 43,2-63,2 us: swap Linux su NVMe, da 1 a 128 thread [S2015].
  di cui lettura del dispositivo D = 25 us [S2015] (altre fonti 20 us [S2003], range 10-40 us [S2004]).
  L_pool(X) = (L_nvme - D) + X: STESSO percorso software dello swap (es. disco di rete come livello di swap,
     IPOTESI), al posto della lettura NVMe c'e' il tempo di rete X per leggere 4 KiB dalla RAM remota.
  Quindi il pool batte l'NVMe solo se X < D (20-25 us).
  X fatto variare da 4 a 500 us. Punti con fonte:
     4,3 us   RDMA, lettura sola [S2003]
     10,9 us  TCP in user space (DPDK, Shenango), 4 KiB, p90, 26.055 cicli a 2,4 GHz, 25 GbE [S4017 r.579, r.887]
     51 us    TCP del kernel, GET memcached remoto 73 us - 22 us locale (con un salto memcached in piu') [S1020]
     155 us   RTT TCP su 10 GbE, Xeon del 2013 [S3016 r.508]
     500 us   ordine di grandezza in tabella [S3016 r.77]
RAM bloccata e quota di server limitati dalla RAM (p), PRIMA e DOPO i livelli (rilievo S3-7):
  Azure CPU condivisa: prima p=0,49, s0=8%; dopo (Coach "CPU+Mem") p=0,23, s0=24% [S3010 r.300-311].
     Coach e' una SIMULAZIONE con VM ipotetiche da 4 GB/core su tracce Azure [S3010 r.207-212]; p e' la quota
     di TEMPO in cui la RAM e' il collo di bottiglia, usata qui come quota di server (IPOTESI).
  Azure core dedicati: prima p=0,29, s0=18% [S3010]; dopo: non dato da Coach -> uguale (IPOTESI).
  VPS medio (IPOTESI, nessuna misura): prima p=0,90, s0=1,6%; dopo (a) uguale, (b) s0 x3 e p /2 come in Azure.
Altre ipotesi: N=100 server da C=512 GB; u=1 (la CPU regge le VM in piu'); b=0 (niente migrazioni gratuite);
  prezzo tetto Hetzner CX23 5,99 euro/mese per 4 GB [K2005]; quota nostra 25%.
"""
import math

N, C = 100, 512
PREZZO = 5.99 / 4 * 12
K = 0.30
U = 1.0
B_MIGR = 0.0
D_NVME = 25.0
L_NVME = (43.2, 63.2)
ESP = (0.8, 1.0, 1.2)
XS = (4.3, 5, 10.9, 15, 20, 24, 25, 30, 51, 100, 155, 300, 500)

SCENARI = [
    # nome, p prima (per i livelli), p dopo, s0 dopo
    ("VPS medio, dopo = prima (ipotesi)", 0.90, 0.90, 0.016),
    ("VPS medio, dopo: s0 x3, p /2 (ipotesi)", 0.90, 0.45, 0.048),
    ("Azure CPU condivisa, s0 fisso 8%", 0.49, 0.49, 0.08),
    ("Azure CPU condivisa, dopo = Coach CPU+Mem", 0.49, 0.23, 0.24),
    ("Azure core dedicati, s0 fisso 18%", 0.29, 0.29, 0.18),
]


def coda(y, a):
    """Somma (integrale) delle frequenze delle pagine da y a 1."""
    if abs(a - 1.0) < 1e-12:
        return -math.log(y)
    return (1.0 - y ** (1.0 - a)) / (1.0 - a)


def quota_spostata(a, ln, lp, c):
    """Quota f di RAM spostabile con lo stesso rallentamento ammesso del solo NVMe (quota K)."""
    bud = ln * coda(1.0 - K, a)
    if lp >= ln or c <= 0:
        return K

    def costo(f):
        cp = min(c, f)
        return lp * (coda(1.0 - f, a) - coda(1.0 - f + cp, a)) + ln * coda(1.0 - f + cp, a)

    lo, hi = K, 1.0 - 1e-12
    if costo(hi) <= bud:
        return hi
    for _ in range(200):
        mid = (lo + hi) / 2
        if costo(mid) <= bud:
            lo = mid
        else:
            hi = mid
    return lo


def gb_in_piu(p_dopo, s0_dopo, a, ln, x):
    lp = (ln - D_NVME) + x
    c = s0_dopo * (1 - B_MIGR) / p_dopo  # RAM del pool per server limitato dalla RAM (quota della sua RAM)
    f = quota_spostata(a, ln, lp, c)
    return p_dopo * N * C * (f - K) * U


if __name__ == "__main__":
    print(f"Provider {N} x {C} GB. k={K:.0%}, u={U}, b={B_MIGR}. Prezzo tetto {PREZZO:.2f} euro/GB/anno.")
    print(f"Lettura NVMe D = {D_NVME} us: il pool batte l'NVMe solo se la rete X < D.\n")
    print("Punto di pareggio X* (sopra X* il pool non aggiunge nulla) per diverse letture NVMe D:")
    for d in (10, 20, 25, 40):
        print(f"  D = {d:2d} us -> X* = {d} us")
    print()
    for nome, p_prima, p_dopo, s0 in SCENARI:
        liv = p_prima * N * C * K / (1 - K) * U
        print(f"== {nome}: livelli (A) +{liv:,.0f} GB; dopo i livelli p={p_dopo}, RAM bloccata {s0:.1%} = "
              f"{s0*N*C:,.0f} GB")
        intest = "  X (us)  " + "  ".join(f"a={a} Lnvme={ln:>4}" for a in ESP for ln in L_NVME)
        print(intest)
        for x in XS:
            vals = [gb_in_piu(p_dopo, s0, a, ln, x) for a in ESP for ln in L_NVME]
            print(f"  {x:6.1f}  " + "  ".join(f"{v:16,.0f}" for v in vals))
        g = gb_in_piu(p_dopo, s0, 1.0, 43.2, 10.9)
        g2 = gb_in_piu(p_dopo, s0, 1.0, 43.2, 4.3)
        print(f"  caso centrale a=1, Lnvme=43,2: X=10,9 us (TCP DPDK) +{g:,.0f} GB = {g*PREZZO:,.0f} EUR/anno "
              f"(a noi {g*PREZZO*0.25:,.0f}), {g/liv:.1%} di (A); X=4,3 us (RDMA) +{g2:,.0f} GB "
              f"({g2/liv:.1%} di (A))\n")

    # Controllo: quota "tiepida" w che il modello da' con capacita' illimitata (da confrontare con w=5-10% del giro 1)
    print("Controllo: GB in piu' come quota della RAM (w) con pool SENZA limite di capacita':")
    for a in ESP:
        for ln in L_NVME:
            for x in (4.3, 10.9, 20):
                f = quota_spostata(a, ln, (ln - D_NVME) + x, 1.0)
                print(f"  a={a} Lnvme={ln} X={x:5.1f}: w = {f - K:.1%}")
