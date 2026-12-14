#!/usr/bin/env python3
"""S3 (giro 3) - Pool di RAM tra server contro NVMe del cliente: punto di pareggio e GB in piu', con la latenza
dell'NVMe del cliente (D) come PARAMETRO insieme alla latenza della rete (X). Risponde ai rilievi R-A1, R-M1, R-M2
della revisione giro 2. Uso: python3 -I S3_pareggio_D.py (uscita salvata in S3_pareggio_D.out).

Cosa vendiamo e a chi: un software per provider di hosting e MSP medi con server KVM (Proxmox, OpenStack, VPS) che
fa vendere piu' RAM sui server che hanno gia'. Si contano SOLO i GB di RAM vendibili in piu' oltre i livelli locali
DRAM+NVMe (candidato 1) su 100 server x 512 GB. Non si conta: DRAM non comprata, NVMe, rete, nostro costo.

METODO 1 (questo file): formula continua (integrale della legge di Zipf) + bisezione. Il punto di pareggio NON e'
scritto nel programma: si cerca con una bisezione sulla latenza (X oppure D) il punto dove i GB in piu' diventano 0.

Modello (stesso di S3_latenza_tcp.py, IPOTESI dichiarate):
  - frequenza di accesso della pagina in posizione x (0 = piu' calda, 1 = piu' fredda) = x^(-a), a = 1 (IPOTESI);
  - il candidato 1 sposta su NVMe la quota K = 30% piu' fredda: fissa il rallentamento ammesso
    B = L_nvme x (somma delle frequenze spostate);
  - con il pool, le pagine spostate piu' calde vanno nella RAM remota (fino alla capacita' c), il resto su NVMe;
    si sposta la quota f piu' grande con lo stesso B. GB in piu' = (f - K) x RAM dei server limitati dalla RAM.
Latenze (page fault completo, pagina da 4 KiB):
  L_nvme = S_n + D. S_n = software dello swap del kernel: 18,2 us (43,2 - 25, [S2015 r.642-643, r.699]) oppure
     9 us (Linux "over 15us" con un dispositivo da 6 us, [S4017 r.219-222]). D = lettura 4 KiB del NVMe del CLIENTE.
     Valori di D con fonte: 5-6 us SSD a bassa latenza tipo Optane [S4017 r.219-221; S5003 r.576, ora fuori
     produzione, S5003 r.571-574]; 25 us "state-of-art NVMe" [S2015 r.602-603, r.699]; ~30 us Kioxia CD9P-R
     Gen5 QD1 [S5005 r.228]; 60-90 us "most competing drives" QD1 [S5005 r.228]; 80 us Micron 7450 QD1 mediana
     [R3007 r.169, r.222]; 90 us Kioxia CM6/CD6 QD1 [S5004 r.49, r.70]; 110-120 us generazione PCIe 3 [S5004].
  Percorso pool "stesso software" (P1): L_pool = S_n + X. IPOTESI ottimista: somma misure di sistemi diversi
     (es. X = 10,9 us di AIFM, senza page fault, + software dello swap del kernel). Risultati = LIMITE ALTO.
  Percorso pool "misurato intero" (P2): L_pool = F, page fault di una VM KVM servito da RAM remota con
     userfaultfd (FluidMem): 34,9 / 48,3 / 86,2 us di media [S3015 r.528-538]. Confronto tra sistemi diversi
     (FluidMem contro lo swap di S2015): INDICATIVO.
  Valori di X con fonte: 4,3 RDMA [S2003]; 10,9 TCP DPDK user space 4 KiB p90 [S4017 r.877-887]; 12,9 / 19 TCP
     del KERNEL, 64 B, media / p99,9, 1 thread isolato, 400 Gbit/s [S5002 r.324-326]; 51 GET memcached via TCP
     del kernel con un salto memcached in piu' [S1020 r.500-511]; 155 RTT 10 GbE 2013 [S3016 r.505-508];
     500 ordine di grandezza [S3016 r.77].
Scenari (RAM bloccata dopo i livelli, come S3_latenza_tcp.py): Coach [S3010], simulazione; VPS = IPOTESI.
"""
import math

N, C, K, U = 100, 512, 0.30, 1.0
A = 1.0
PREZZO = 5.99 / 4 * 12  # euro/GB/anno, tetto Hetzner CX23 [K2005]
SN = (18.2, 9.0)
D_PAREGGIO = (5, 6, 10, 20, 25, 30, 40, 60, 80, 90, 120)
D_TAB = (6, 25, 30, 80, 90, 120)
X_TAB = (4.3, 10.9, 12.9, 19, 30, 51, 155, 500)
F_TAB = (34.9, 48.3, 86.2)
SCENARI = [
    # nome, p prima (livelli), p dopo, s0 dopo
    ("VPS medio, dopo = prima (ipotesi)", 0.90, 0.90, 0.016),
    ("VPS medio, s0 x3, p /2 (ipotesi)", 0.90, 0.45, 0.048),
    ("Azure CPU condivisa, s0 fisso 8%", 0.49, 0.49, 0.08),
    ("Azure CPU condivisa, dopo = Coach CPU+Mem", 0.49, 0.23, 0.24),
    ("Azure core dedicati, s0 fisso 18%", 0.29, 0.29, 0.18),
]


def coda(y, a=A):
    """Somma (integrale) delle frequenze delle pagine da y a 1."""
    if abs(a - 1.0) < 1e-12:
        return -math.log(y)
    return (1.0 - y ** (1.0 - a)) / (1.0 - a)


def quota(ln, lp, c):
    """Quota f spostabile fuori dalla DRAM con lo stesso rallentamento del solo NVMe. Nessuna scorciatoia."""
    bud = ln * coda(1.0 - K)
    if c <= 0:
        return K

    def costo(f):
        cp = min(c, f)
        return lp * (coda(1.0 - f) - coda(1.0 - f + cp)) + ln * coda(1.0 - f + cp)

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


def gb(p_dopo, s0, ln, lp):
    return p_dopo * N * C * (quota(ln, lp, s0 / p_dopo) - K) * U


SOGLIA = 1e-6  # quota minima di RAM in piu' per dire "il pool aggiunge" (0,0001% della RAM)


def aggiunge(ln, lp, c):
    return quota(ln, lp, c) - K > SOGLIA


def pareggio_x(d, sn, c):
    """Bisezione su X: la X piu' alta per cui il pool (percorso P1) aggiunge ancora GB."""
    lo, hi = 0.0, 2000.0
    if not aggiunge(sn + d, sn + lo, c):
        return 0.0
    for _ in range(100):
        mid = (lo + hi) / 2
        if aggiunge(sn + d, sn + mid, c):
            lo = mid
        else:
            hi = mid
    return lo


def pareggio_d(f, sn, c):
    """Bisezione su D: la D piu' bassa per cui il pool con percorso misurato P2 (L_pool = f) aggiunge GB."""
    lo, hi = 0.0, 2000.0
    for _ in range(100):
        mid = (lo + hi) / 2
        if aggiunge(sn + mid, f, c):
            hi = mid
        else:
            lo = mid
    return hi


if __name__ == "__main__":
    c_ref = 0.18 / 0.29  # capacita' del pool per server, scenario core dedicati (il pareggio non dipende da c > 0)
    print(f"Provider {N} x {C} GB, k={K:.0%}, a={A}, u={U}. Prezzo tetto {PREZZO:.2f} euro/GB/anno.\n")
    print("TABELLA 1 - Pareggio cercato con bisezione (non scritto nel programma).")
    print("  P1 'stesso software': X* = latenza di rete sopra la quale il pool non aggiunge GB.")
    print("  P2 'FluidMem misurato': D* = lettura NVMe sotto la quale il pool non aggiunge GB.")
    for sn in SN:
        print(f"  S_n = {sn} us (software swap kernel)")
        print("    D (us): " + " ".join(f"{d:>7}" for d in D_PAREGGIO))
        print("    X* P1 : " + " ".join(f"{pareggio_x(d, sn, c_ref):7.2f}" for d in D_PAREGGIO))
        for f in F_TAB:
            print(f"    P2 L_pool={f:5.1f} us -> D* = {pareggio_d(f, sn, c_ref):6.2f} us")
    print()
    print("TABELLA 2 - GB in piu' oltre i livelli (100 server), righe D, colonne X (percorso P1 = LIMITE ALTO)")
    print("          e colonne F (percorso P2 = FluidMem misurato, INDICATIVO).")
    for sn in SN:
        for nome, pp, pd, s0 in SCENARI:
            liv = pp * N * C * K / (1 - K) * U
            print(f"== S_n={sn} | {nome}: (A) livelli +{liv:,.0f} GB; RAM bloccata dopo {s0*N*C:,.0f} GB")
            print("  D(us) " + "".join(f"{'X=' + str(x):>9}" for x in X_TAB) + "".join(f"{'F=' + str(f):>9}" for f in F_TAB))
            for d in D_TAB:
                ln = sn + d
                vals = [gb(pd, s0, ln, sn + x) for x in X_TAB] + [gb(pd, s0, ln, f) for f in F_TAB]
                print(f"  {d:5}  " + "".join(f"{v:9.0f}" for v in vals))
    print()
    print("Valore a listino (tetto) del caso core dedicati, S_n=18,2, a noi 25%:")
    for d in D_TAB:
        g1 = gb(0.29, 0.18, 18.2 + d, 18.2 + 4.3)
        print(f"  D={d:3}: X=4,3 -> +{g1:,.0f} GB = {g1*PREZZO:,.0f} euro/anno, a noi {g1*PREZZO*0.25:,.0f}")
