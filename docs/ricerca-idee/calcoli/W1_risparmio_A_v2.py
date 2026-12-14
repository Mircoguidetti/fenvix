#!/usr/bin/env python3
"""W1 giro 2 - Idea A (JVM a due heap) per executor Spark: quanto vale togliere DRAM, per 1 TB di RAM degli executor
e per un cliente ESEMPIO. Sostituisce la parte A di W1_risparmio_idee.py (che restava valida per B, C, NameNode).

Cosa si conta: $ di DRAM non comprata/affittata, NETTI del costo NVMe (valori da W1_valore_gb_v2.out), e la nostra quota.
Riduzione di DRAM: IPOTESI del 17% (1,2x, Giraph) fino al 50% (2x). Misurato nel paper pubblicato: 1,3x..4,6x per
Spark (fino al 78%) contro Spark-SD con 1,8..4,6 volte piu' DRAM, solo carichi ML/grafi con RDD in cache, Parallel GC
[W4002:794, Fig. 6 W4002:660-680]. Per Spark SQL/ETL e per G1: NESSUNA misura (vedi scheda).
Cliente esempio: (a) 10 TB di RAM executor (20 nodi x 512 GB, IPOTESI del giro 1); (b) il cluster d'esempio del listino
EMR su EKS: 100 x r5.2xlarge = 6.400 GB [W4023:270] (esempio di AWS, non un cliente vero).
"""
RID = (1 - 1/1.2, 0.5)                 # frazione di DRAM tolta (ipotesi)
RID_MISURATA_MAX = 1 - 1/4.6           # massimo pubblicato, Spark-PR/CC
QUOTA = 0.30                           # nostra percentuale (ipotesi)
# $/GB netti NVMe (W1_valore_gb_v2.out)
ACQ = (19.81, 43.25)                   # una tantum, on-prem
NOL = (24.5, 36.3)                     # $/GB-anno, hosting (Hetzner)
CLOUD_NVME_C_E = (14.8, 34.5)          # $/GiB-anno, AWS, NVMe locale gia' presente
CLOUD_NVME_DA_AGG = ((0.114 - 0.103) / 16 * 8760, (0.252 - 0.2373) / 16 * 8760)  # $/GiB-anno, r6i -> m6id
EMR_SL = 0.0057785 * 8760              # $/GB-anno, EMR Serverless, lordo (storage non contato)

def blocco(nome, gb):
    lo, hi = gb * RID[0], gb * RID[1]
    print(f"{nome}: {gb:,.0f} GB; GB tolti {lo:,.0f} - {hi:,.0f} (massimo misurato {gb*RID_MISURATA_MAX:,.0f})")
    for etich, (a, b), unita in (("on-prem acquisto", ACQ, "$ una tantum"), ("hosting noleggio", NOL, "$/anno"),
                                 ("cloud, NVMe gia' presente", CLOUD_NVME_C_E, "$/anno"),
                                 ("cloud, NVMe da aggiungere", CLOUD_NVME_DA_AGG, "$/anno")):
        v_lo, v_hi = lo * a, hi * b
        print(f"  {etich:27s} {v_lo:10,.0f} - {v_hi:10,.0f} {unita:13s} quota 30%: {v_lo*QUOTA:9,.0f} - {v_hi*QUOTA:9,.0f}")
    print(f"  {'EMR Serverless (lordo)':27s} {lo*EMR_SL:10,.0f} - {hi*EMR_SL:10,.0f} $/anno        quota 30%: {lo*EMR_SL*QUOTA:9,.0f} - {hi*EMR_SL*QUOTA:9,.0f}")

blocco("Per 1 TB di RAM executor", 1024)
blocco("Cliente esempio (a) 20 x 512 GB", 20 * 512)
blocco("Cliente esempio (b) EMR su EKS 100 x r5.2xlarge", 6400)
