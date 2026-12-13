#!/usr/bin/env python3
"""Q3 - cosa vendere (memoria a livelli DRAM+NVMe su host KVM di hosting provider) e a che prezzo.

Cosa vendiamo e a chi: software sull'host KVM che sposta su NVMe la RAM fredda delle VM, cosi' il
provider vende piu' VM per host; a hosting provider con Proxmox/OpenStack/pannelli VPS.

Cosa conta questo programma (tutti i numeri d'ingresso hanno la fonte accanto):
 A) sconto dei piani "elastici" dei cloud rispetto al piano normale di pari taglia;
 B) budget di scrittura dei dischi NVMe (RI contro MU) e costo d'usura per TB scritto;
 C) quanto costano oggi i software che un host di hosting gia' paga (2 socket, 512 GB, ~100 VPS);
 D) tre modelli di prezzo nostri, contro il valore per host gia' calcolato in M1_ricavo_host.out.
Secondo modo indipendente: Q3_prezzi.awk (stessi dati scritti a mano, formule riordinate).
"""

# ---------- A) piani elastici: prezzo orario $ (stessa regione us-east / us-central) ----------
A = [
    # nome, elastico, normale, fonte
    ("AWS t3.large vs m5.large (2 vCPU, 8 GiB)", 0.0832, 0.096, "Q3023/Q3022"),
    ("Azure B2s v2 vs D2s v5 (2 vCPU, 8 GiB)", 0.0832, 0.096, "Q3024/Q3025"),
    ("GCP e2-standard-2 vs n2-standard-2 (2 vCPU, 8 GB)", 0.067, 0.0971, "Q3020/Q3021"),
    ("netcup VPS vs RS (EUR/mese, scheda M1)", 8.26, 12.93, "scheda M1"),
]
print("== A) sconto del piano elastico/condiviso sul piano normale")
for n, e, s, f in A:
    print(f"{n:52s} {e:8.4f} vs {s:8.4f} -> sconto {100*(1-e/s):5.1f}%  [{f}]")
VIRMACH = [(48, 34), (64, 40), (96, 52)]  # GB, $/mese, [Q3057] 50% RAM garantita + 50% swap
for gb, usd in VIRMACH:
    print(f"VirMach {gb:3d} GB (50% RAM + 50% swap) {usd:3d} $/mese -> {usd/gb:.3f} $/GB-mese  [Q3057]")

# ---------- B) budget di scrittura (garanzia 5 anni = 1825 giorni) ----------
GIORNI = 5 * 365
DISCHI = [
    # nome, TB esposti, TBW, prezzo GBP (None se non c'e'), fonte
    ("Micron 7500 PRO 3,84 TB (RI, 1 DWPD)", 3.84, 7008, None, "Q3028"),
    ("Micron 7500 MAX 3,2 TB (MU, 3 DWPD)", 3.20, 17520, None, "Q3028"),
    ("Solidigm D7-P5520 7,68 TB (RI, 1 DWPD)", 7.68, 7.68 * 1 * GIORNI, 5256.22, "Q3070 prezzo; TBW dedotto 1 DWPD x 5 anni"),
    ("Solidigm D7-P5620 6,4 TB (MU, 3 DWPD)", 6.40, 6.40 * 3 * GIORNI, 4388.00, "Q3070 prezzo; TBW dedotto 3 DWPD x 5 anni"),
]
print("\n== B) budget di scrittura su 5 anni")
gbp_tbw = {}
for n, tb, tbw, gbp, f in DISCHI:
    tb_giorno = tbw / GIORNI
    mbs = tb_giorno * 1e12 / 86400 / 1e6
    riga = f"{n:42s} TBW {tbw:8.0f}  -> {tb_giorno:5.2f} TB/giorno = {mbs:6.1f} MB/s continui"
    if gbp:
        gbp_tbw[n] = gbp / tbw
        riga += f"  | {gbp/tb:7.2f} GBP/TB  {gbp/tbw:.3f} GBP/TB scritto"
    print(riga + f"  [{f}]")
# coppie RI/MU stessa famiglia: prezzo per TB esposto (Amazon UK, IVA inclusa, 13/12/2026)
for n, ri, tri, mu, tmu, f in [("Solidigm P5520 7,68 / P5620 6,4", 5256.22, 7.68, 4388.00, 6.40, "Q3070"),
                               ("Kioxia CD8P-R 3,84 / CD8-V 3,2", 3513.29, 3.84, 3347.12, 3.20, "Q3064/Q3070")]:
    print(f"{n:34s} RI {ri/tri:7.2f} GBP/TB  MU {mu/tmu:7.2f} GBP/TB  -> sovrapprezzo MU per TB {100*(mu/tmu/(ri/tri)-1):5.1f}%  [{f}]")
print("Scenari di scrittura della memoria a livelli (1 MB/s = TMO di Meta [P1005]; 10 e 50 MB/s = ipotesi):")
for mbs in (1, 10, 50):
    tb_g = mbs * 1e6 * 86400 / 1e12
    q_ri = tb_g / 3.84
    q_mu = tb_g / 9.60
    usura_ri = tb_g * 365 * gbp_tbw["Solidigm D7-P5520 7,68 TB (RI, 1 DWPD)"]
    usura_mu = tb_g * 365 * gbp_tbw["Solidigm D7-P5620 6,4 TB (MU, 3 DWPD)"]
    print(f"  {mbs:3d} MB/s = {tb_g:5.2f} TB/giorno: {100*q_ri:6.1f}% del budget RI 3,84 TB, {100*q_mu:5.1f}% del MU 3,2 TB;"
          f" usura/anno {usura_ri:6.0f} GBP su RI, {usura_mu:6.0f} GBP su MU")

# ---------- C) software che l'host paga gia' (2 socket, 512 GB, 100 VPS, 64 core) ----------
SOCKET, VPS, CORE, GB_LIBERATI = 2, 100, 64, 171  # 171 GB = quota fredda 25% da M1_ricavo_host.out
C = [
    ("Proxmox Community (120 EUR/socket/anno)", 120 * SOCKET, "EUR", "Q3001"),
    ("Proxmox Premium (1.100 EUR/socket/anno)", 1100 * SOCKET, "EUR", "Q3001"),
    ("SolusVM nodo VPS illimitate (anno)", 132.50, "$", "Q3005"),
    ("Virtualizor Premium (anno)", 95, "$", "Q3004"),
    ("Virtualizor Professional (anno)", 195, "$", "Q3004"),
    ("Datadog Infrastructure Pro (15 $/host/mese)", 15 * 12, "$", "Q3048"),
    ("Tuxis Insights 1 anno storico (45 EUR/cluster/mese)", 45 * 12, "EUR", "Q3044"),
    ("Turbonomic ~18,80 $/VM/mese x 100 VM", 18.80 * 12 * VPS, "$", "Q3072"),
    ("VCF listino 350 $/core x 64 core", 350 * CORE, "$", "Q3042"),
    ("MEXT 3,99 $/GB/anno x 171 GB spostati", 3.99 * GB_LIBERATI, "$", "K2035/J1024"),
]
print("\n== C) costo annuo per host dei software di riferimento")
for n, v, cur, f in C:
    print(f"{n:52s} {v:10,.0f} {cur}/anno  [{f}]")

# ---------- D) tre modelli di prezzo ----------
# valore netto annuo per host (ricavo VM in piu' - costo NVMe) da M1_ricavo_host.out, quota fredda 25%
NETTO = [("Contabo Cloud VPS 10", 690), ("OVH VPS-1", 1462), ("Hetzner CX23", 2548),
         ("netcup VPS 500", 3435), ("DigitalOcean Basic 4 GB", 9320)]
QUOTA = 0.25
print("\n== D) modelli di prezzo (valore netto per host da M1_ricavo_host.out, quota fredda 25%, 171 GB)")
MA = 30 * 12  # M-A: 30 EUR/host/mese fissi (prezzo d'esempio, tra Datadog 15$ e Tuxis 45 EUR)
MB = 0.25     # M-B: 0,25 EUR per GB liberato al mese (vicino a MEXT 3,99 $/GB/anno = 0,33 $/GB-mese)
for n, net in NETTO:
    mc = QUOTA * net
    mb = MB * GB_LIBERATI * 12
    print(f"{n:26s} netto {net:6,} EUR/a | M-A {MA:5.0f} ({100*MA/net:5.1f}% del valore) | "
          f"M-B {mb:5.0f} ({100*mb/net:5.1f}%) | M-C 25% = {mc:6.0f} | valore per GB-mese {net/12/GB_LIBERATI:5.2f} EUR")
print("Pilot a prezzo fisso: 10 host x 3 mesi x quota M-C attesa")
for n, net in NETTO:
    print(f"  {n:26s} {10 * 3/12 * QUOTA * net:7,.0f} EUR")
print("Host necessari per 1.000.000 EUR/anno a noi con M-C (quota fredda 25%):")
for n, net in NETTO:
    print(f"  {n:26s} {1_000_000 / (QUOTA * net):7,.0f} host")
