#!/usr/bin/env python3
"""S3 - GB vendibili in piu' per un provider da 100 server KVM: solo memoria a livelli locale (DRAM+NVMe)
contro memoria a livelli + pool di RAM tra server (solo software, rete normale).

Cosa vendiamo e a chi: un software per provider di hosting e MSP medi con server KVM (Proxmox, OpenStack, VPS)
che fa vendere piu' RAM agli stessi server. Qui si contano SOLO i GB di RAM che il provider puo' vendere in piu'
sui server che ha gia', e il loro valore a listino. NON si conta: DRAM non comprata, energia, costo del software,
costo dei dischi NVMe, rete RDMA nuova.

Modello a due classi di server (metodo 1: formula sul totale del cluster).
  N server da C GB. Una quota p e' "limitata dalla RAM" (la CPU e' libera); il resto (1-p) e' "limitato dalla CPU"
  (o da rete/disco): li' resta RAM libera che non si puo' vendere = RAM bloccata (stranded).
  s0 = RAM bloccata media sul cluster (quota di tutta la DRAM).
  Livelli locali (candidato 1): sui server limitati dalla RAM la RAM logica diventa C/(1-k) (formula del calcolo R1),
     cioe' + C*e con e = k/(1-k); solo una quota u si vende davvero (la CPU deve reggere le VM in piu').
     Sui server limitati dalla CPU i livelli non servono (non ci sono vCPU da vendere).
  Pool: l'offerta e' la RAM bloccata s0*N*C, meno la quota b che il ribilanciamento gratuito (migrazioni) recupera gia'.
     - pool SENZA livelli locali: la RAM prestata ospita le pagine fredde dei server limitati dalla RAM
       -> GB in piu' = min(offerta, domanda fredda p*N*C*e*u).
     - pool CON livelli locali, rete TCP LENTA: qui e' fissato a 0 A MANO (IPOTESI, non risultato): vale solo se
       il tempo di rete per 4 KiB e' >= alla lettura NVMe (circa 25 us). Rilievo S3-2 della revisione: le fonti
       danno da ~11 us (TCP in user space, DPDK [S4017]) a ~500 us [S3016]. Il caso generale, con la latenza
       fatta variare da 4 a 500 us, e' in S3_latenza_tcp.py / S3_latenza_tcp.awk (giro 2).
     - pool CON livelli locali, rete RDMA (2-4 us [S3003], 3,55 us via ToR [S3012]): la RAM remota puo' ospitare
       pagine "tiepide" che l'NVMe non regge: quota w in piu' della RAM dei server limitati dalla RAM (IPOTESI,
       nessuna misura trovata) -> GB in piu' = min(offerta, p*N*C*w*u).
       Attenzione: RDMA richiede schede e switch che un provider medio di solito non ha (non verificato).

Dati con fonte:
  C = 512 GB per host (come calcolo R1/J1 del memo).
  k = quota fredda 25-35% (Google 32% a 2 min, Meta 35% a 5 min, dal memo [J1034, A029]).
  Azure, Coach [S3010]: senza oversubscription RAM bloccata 18%, collo di bottiglia memoria 29% dei casi;
     con CPU oversubscribed RAM bloccata 8%, collo di bottiglia memoria 49%; con CPU+memoria oversubscribed
     RAM bloccata 24%.
  Prezzo: Hetzner CX23 5,99 euro/mese per 4 GB (dal memo [K2005]) -> TETTO (il prezzo comprende CPU e disco).
  Nostra quota: 25% del valore verificato (come memo).
Ipotesi (NON verificate): p=0,90 per un VPS medio con CPU condivisa (CPU 16:1, RAM 1,5:1 di default in OpenStack
  [S3006]; caso forum: RAM al 96% e CPU "very low" [S3018]); u = 1 oppure 0,5; b = 0 oppure 0,5; w = 5% o 10%.
"""

N, C = 100, 512
PREZZO_GB_ANNO = 5.99 / 4 * 12  # euro per GB all'anno, tetto
QUOTA_NOSTRA = 0.25

SCENARI = [
    # nome, p (quota server limitati dalla RAM), s0 (RAM bloccata media), fonte
    ("Azure, CPU condivisa (Coach)", 0.49, 0.08, "S3010"),
    ("Azure, core dedicati (Coach)", 0.29, 0.18, "S3010"),
    ("VPS medio, CPU condivisa (ipotesi)", 0.90, 0.016, "ipotesi: 10% server limitati da CPU con 15,7% bloccato come Azure"),
]


def calcola(p, s0, k, u, b, w):
    e = k / (1 - k)
    tot = N * C
    livelli = p * tot * e * u
    offerta = s0 * tot * (1 - b)
    pool_solo = min(offerta, p * tot * e * u)
    pool_tcp = 0.0
    pool_rdma = min(offerta, p * tot * w * u)
    return livelli, offerta, pool_solo, pool_tcp, pool_rdma


def eur(gb):
    return gb * PREZZO_GB_ANNO


if __name__ == "__main__":
    print(f"Provider {N} server x {C} GB = {N*C} GB di DRAM. Prezzo tetto {PREZZO_GB_ANNO:.2f} euro/GB/anno.\n")
    for nome, p, s0, fonte in SCENARI:
        print(f"== {nome}: p={p:.2f}, RAM bloccata s0={s0:.1%} [{fonte}] -> {s0*N*C:,.0f} GB bloccati")
        for k in (0.25, 0.35):
            for u in (1.0, 0.5):
                for b in (0.0, 0.5):
                    for w in (0.05, 0.10):
                        liv, off, solo, tcp, rdma = calcola(p, s0, k, u, b, w)
                        print(f"  k={k:.0%} u={u:.1f} b={b:.1f} w={w:.0%}: livelli {liv:7,.0f} GB "
                              f"({eur(liv):9,.0f} EUR) | pool da solo {solo:6,.0f} GB | "
                              f"livelli+pool TCP lenta (ipotesi) +{tcp:4,.0f} GB | livelli+pool RDMA +{rdma:6,.0f} GB "
                              f"(+{rdma/liv:5.1%}, {eur(rdma):8,.0f} EUR, a noi {eur(rdma)*QUOTA_NOSTRA:7,.0f})")
        print()
    # riga di sintesi per il caso centrale
    liv, off, solo, tcp, rdma = calcola(0.90, 0.016, 0.30, 1.0, 0.0, 0.10)
    print("SINTESI caso centrale VPS medio (k=30%, u=1, b=0, w=10%):")
    print(f"  livelli locali: +{liv:,.0f} GB = {eur(liv):,.0f} EUR/anno tetto, a noi {eur(liv)*QUOTA_NOSTRA:,.0f}")
    print(f"  RAM bloccata nel cluster: {0.016*N*C:,.0f} GB; pool da solo: +{solo:,.0f} GB")
    print(f"  livelli + pool TCP lenta (ipotesi, X>=25 us): +{tcp:,.0f} GB; livelli + pool RDMA: +{rdma:,.0f} GB = {eur(rdma):,.0f} EUR/anno, "
          f"a noi {eur(rdma)*QUOTA_NOSTRA:,.0f}")
    liv, off, solo, tcp, rdma = calcola(0.49, 0.08, 0.30, 1.0, 0.0, 0.10)
    print("SINTESI caso Azure CPU condivisa (k=30%, u=1, b=0, w=10%):")
    print(f"  livelli locali: +{liv:,.0f} GB = {eur(liv):,.0f} EUR/anno; RAM bloccata {0.08*N*C:,.0f} GB; "
          f"pool da solo +{solo:,.0f} GB; livelli+pool TCP lenta (ipotesi) +{tcp:,.0f}; livelli+pool RDMA +{rdma:,.0f} GB "
          f"= {eur(rdma):,.0f} EUR/anno, a noi {eur(rdma)*QUOTA_NOSTRA:,.0f}")

# Controllo a parte: quando la CPU blocca la RAM su un host VPS (deduzione, NON misura).
# RAM vendibile = min(RAM host, thread x rapporto CPU x GB per vCPU del listino). Ipotesi: host 512 GB, 128 thread;
# listino 2 GB per vCPU (Hetzner CX23 = 2 vCPU / 4 GB, dal memo [K2005]); rapporti CPU 1:1 (core dedicati),
# 2:1, 4:1, 16:1 (default OpenStack [S3006]).
if __name__ == "__main__":
    print("\nControllo CPU che blocca la RAM (host 512 GB, 128 thread, listino 2 GB per vCPU):")
    for gb_vcpu in (2, 4):
        for r in (1, 2, 4, 16):
            vend = min(512, 128 * r * gb_vcpu)
            print(f"  {gb_vcpu} GB/vCPU, CPU {r}:1 -> RAM vendibile {vend} GB, bloccata {512-vend} GB ({(512-vend)/512:.0%})")
