#!/usr/bin/env python3
"""W1 (giro 2, risposta alla revisione) - Valore di 1 GB di DRAM server non comprato / non affittato,
NETTO del costo dell'NVMe che lo sostituisce. Tre metodi con DATI DIVERSI (non la stessa divisione riscritta).

Cosa si conta: dollari per GB di DRAM DDR5 server tolto, meno k GB di NVMe messi al suo posto (k = 1 o 2).
NON si conta: elettricita', slot, licenze per socket, server in piu' (valore prudente).

Metodo A - PREZZO DEI MODULI (acquisto). Due canali:
  A1 contratto stimato: Samsung 64 GB "benchmark" 1.240 $ [W1010:71, articolo del 27/7/2026 W1010:37]
     x 3Q26 DRAM server +13..18% [U1001:127] x 4Q26 DRAM convenzionale +10..15% [W1001:126]
     (il +10..15% e' per la DRAM convenzionale: lo applico al server, IPOTESI). Variante "1.240 $ gia' prezzo 3Q":
     solo x 4Q26.
  A2 dettaglio Amazon USA: NEMIX 2.488 $ e 2.799,99 $ [W1009]; tracker Capital&Compute 2.537 $ (11/12/2026)
     [W4017:100-101,160-162].
  NVMe acquisto: enterprise U.2 piu' economico 504 $/TB (2/12/2026, dettaglio) [W4021:223];
     VDURA 30 TB TLC 22.600 $ (3Q26) [W4020:52] (diviso per 30.000 GB: prudente).
Metodo B - LISTINO DI UN FORNITORE DI SERVER (Hetzner, noleggio mensile per componente, 1/12/2026) [W4016]:
  RAM DDR5 Reg. ECC: +32 GB 98 $, +64 GB 140 $, +96 GB 225 $ al mese; NVMe Datacenter: 960 GB 70 $ ...
  15,36 TB 516 $ al mese. Fonte, canale e data diversi da A: e' il controllo indipendente.
Metodo C - LISTINO CLOUD (AWS us-east-1, Linux, 4 vCPU). RAM = (r - m)/16 GiB; NVMe locale = (variante "d" -
  variante senza disco)/237 GB [W1023, W1024, W4012-W4015]. EMR Serverless: memoria 0,0057785 $/GB-ora [W4023:282].
"""

ORE_MESE = 730
K_NVME = (1, 2)   # GB di NVMe messi al posto di 1 GB di DRAM (IPOTESI: H2 su NVMe 1-2 volte la DRAM tolta)

print("=== Metodo A: prezzo dei moduli (acquisto, $/GB) ===")
A = {
    "A1 contratto 1240 x 3Q x 4Q (basso)": 1240 / 64 * 1.13 * 1.10,
    "A1 contratto 1240 x 3Q x 4Q (alto)": 1240 / 64 * 1.18 * 1.15,
    "A1 variante 1240 gia' 3Q, x 4Q (basso)": 1240 / 64 * 1.10,
    "A2 Amazon NEMIX 4800 [W1009]": 2488.00 / 64,
    "A2 Amazon NEMIX 5600 Red [W1009]": 2799.99 / 64,
    "A2 tracker C&C 64GB [W4017]": 2537.00 / 64,
}
for n, p in A.items():
    print(f"  {n:42s} {p:6.2f} $/GB  -> {p/36:5.3f} $/GB-mese (36 m)  {p/60:5.3f} (60 m)")
nvme_A = {"U.2 piu' economico [W4021]": 504 / 1000, "VDURA 30TB TLC 3Q26 [W4020]": 22600 / 30000}
for n, p in nvme_A.items():
    print(f"  NVMe {n:37s} {p:6.3f} $/GB")
a_min, a_max = min(A.values()), max(A.values())
n_min, n_max = min(nvme_A.values()), max(nvme_A.values())
netA_lo = a_min - K_NVME[1] * n_max
netA_hi = a_max - K_NVME[0] * n_min
print(f"  NETTO NVMe (k=1..2): {netA_lo:.2f} - {netA_hi:.2f} $/GB una tantum = "
      f"{netA_lo/36:.3f} - {netA_hi/36:.3f} $/GB-mese su 36 mesi")
print(f"  Rapporto RAM/NVMe stesso canale (dettaglio Amazon): {2537/64:.2f} / {504/1000:.3f} = {2537/64/(504/1000):.0f} : 1")
print(f"  Rapporto RAM/NVMe contratto/indice VDURA: {a_min:.1f}..{1240/64*1.18*1.15:.1f} / {22600/30000:.3f}"
      f" = {a_min/(22600/30000):.0f}..{1240/64*1.18*1.15/(22600/30000):.0f} : 1")

print("\n=== Metodo B: listino Hetzner per componente (noleggio, $/GB-mese) [W4016] ===")
ram_B = {"+32 GB": 98 / 32, "+64 GB": 140 / 64, "+96 GB": 225 / 96}
nvme_B = {"960 GB": 70 / 960, "1,92 TB": 118 / 1920, "3,84 TB": 181 / 3840, "7,68 TB": 300 / 7680, "15,36 TB": 516 / 15360}
for n, p in ram_B.items():
    print(f"  RAM DDR5 Reg ECC {n:8s} {p:5.3f} $/GB-mese = {p*12:5.2f} $/GB-anno")
for n, p in nvme_B.items():
    print(f"  NVMe DC {n:9s} {p:6.4f} $/GB-mese")
b_min, b_max = min(ram_B.values()), max(ram_B.values())
bn_min, bn_max = min(nvme_B.values()), max(nvme_B.values())
netB_lo = b_min - K_NVME[1] * bn_max
netB_hi = b_max - K_NVME[0] * bn_min
print(f"  NETTO NVMe (k=1..2): {netB_lo:.3f} - {netB_hi:.3f} $/GB-mese = {netB_lo*12:.1f} - {netB_hi*12:.1f} $/GB-anno")
print(f"  Rapporto RAM/NVMe stesso listino: {b_min/bn_max:.0f} - {b_max/bn_min:.0f} : 1")

print("\n=== Confronto A contro B (fonti indipendenti) ===")
print(f"  A ammortizzato 36 mesi: {a_min/36:.3f} - {a_max/36:.3f} $/GB-mese; B noleggio: {b_min:.3f} - {b_max:.3f} $/GB-mese")
print(f"  B/A = {b_min/(a_max/36):.1f} - {b_max/(a_min/36):.1f} volte (margine, energia, rischio del fornitore)")
print(f"  Mesi di noleggio Hetzner che pagano il modulo: {a_min/b_max:.0f} - {a_max/b_min:.0f} mesi")

print("\n=== Metodo C: listino cloud AWS (on-demand e riservata 3 anni) ===")
ist = {  # nome: (GiB, NVMe GB, on-demand $/h, riservata 3 anni $/h)
    "m7i.xlarge": (16, 0, 0.2016, 0.091), "r7i.xlarge": (32, 0, 0.2646, 0.120),   # [W1023, W1024]
    "m6i.xlarge": (16, 0, 0.192, 0.087), "r6i.xlarge": (32, 0, 0.252, 0.114),     # [W4012, W4014]
    "m6id.xlarge": (16, 237, 0.2373, 0.103), "r6id.xlarge": (32, 237, 0.3024, 0.131),  # [W4013, W4015]
}
for col, nome in ((2, "on-demand"), (3, "riservata 3 anni")):
    ram7 = (ist["r7i.xlarge"][col] - ist["m7i.xlarge"][col]) / 16
    ram6 = (ist["r6i.xlarge"][col] - ist["m6i.xlarge"][col]) / 16
    nv_m = (ist["m6id.xlarge"][col] - ist["m6i.xlarge"][col]) / 237
    nv_r = (ist["r6id.xlarge"][col] - ist["r6i.xlarge"][col]) / 237
    print(f"  {nome}: RAM r7i-m7i {ram7*ORE_MESE:.2f}, r6i-m6i {ram6*ORE_MESE:.2f} $/GiB-mese; "
          f"NVMe locale {nv_m*ORE_MESE:.3f}..{nv_r*ORE_MESE:.3f} $/GB-mese; rapporto {ram6/nv_r:.0f}..{ram6/nv_m:.0f} : 1")
    # Scenario per istanza: dimezzare la RAM (32 -> 16 GiB) con TeraHeap
    gia = ist["r6id.xlarge"][col] - ist["m6id.xlarge"][col]     # il cliente ha gia' l'NVMe locale
    nuovo = ist["r6i.xlarge"][col] - ist["m6id.xlarge"][col]    # il cliente deve passare a un'istanza con NVMe
    print(f"    da r6id a m6id (NVMe gia' presente): risparmio {gia:.4f} $/h = {gia/ist['r6id.xlarge'][col]:.1%} dell'istanza")
    print(f"    da r6i  a m6id (NVMe da aggiungere): risparmio {nuovo:.4f} $/h = {nuovo/ist['r6i.xlarge'][col]:.1%} dell'istanza")
    quota = ram6 * 32 / ist["r6i.xlarge"][col]
    print(f"    quota della RAM nel prezzo di r6i.xlarge (32 GiB x prezzo/GiB): {quota:.0%}")

emr_gb_h, emr_vcpu_h = 0.0057785, 0.052624   # [W4023:282, 281] us-east-1 x86
w_mem, w_cpu = 30 * emr_gb_h, 4 * emr_vcpu_h
print(f"\n  EMR Serverless: memoria {emr_gb_h*ORE_MESE:.2f} $/GB-mese = {emr_gb_h*8760:.1f} $/GB-anno; "
      f"worker 4 vCPU/30 GB: memoria {w_mem/(w_mem+w_cpu):.0%} del costo")

print("\n=== Riepilogo valore di 1 GB tolto (netto NVMe) ===")
print(f"  on-prem acquisto (A): {netA_lo:.1f} - {netA_hi:.1f} $/GB una tantum")
print(f"  hosting noleggio (B): {netB_lo*12:.1f} - {netB_hi*12:.1f} $/GB-anno")
c_lo = (0.114 - 0.087) / 16 * 8760 - 0   # riservata 3 anni, NVMe gia' presente (prudente)
c_hi = (0.2646 - 0.2016) / 16 * 8760
print(f"  cloud AWS (C), NVMe gia' presente: {c_lo:.1f} (riservata 3a, r6i-m6i) - {c_hi:.1f} (on-demand, r7i-m7i) $/GiB-anno")

print("\n=== Hetzner AX102 con costo di attivazione (rilievo C9) [W1029:28-30,80-81; W1027:190,195] ===")
for mesi in (12, 36):
    prima, dopo = 104 * mesi + 269, 259 * mesi + 129
    print(f"  {mesi} mesi: prima {prima:,} EUR, oggi {dopo:,} EUR -> +{dopo/prima-1:.0%}")
