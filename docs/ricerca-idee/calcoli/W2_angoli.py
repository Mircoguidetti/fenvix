#!/usr/bin/env python3
"""W2 - Disponibilita' a pagare degli angoli (giro W, 14/12/2026).

Cosa si conta (riga di mercato): software che fa bastare la RAM dei server a chi ha VM su hypervisor
che NON danno memoria a livelli (vSphere Standard/Enterprise Plus 8, vSphere Express, Nutanix AHV,
OpenShift Virtualization oggi). Si conta solo: licenze dell'hypervisor che il cliente paga gia',
la DRAM che dovrebbe comprare, il costo per avere il tiering dal venditore. Niente altro.

Fonti (tutte in docs/ricerca-idee/fonti/):
  RAM_USD_GB 40.89      J1016 (mediana RDIMM DDR5, 11/12/2026, dettaglio)
  EXPRESS 9600 $/anno   W2050, W2051, W2053 (TD SYNNEX, 128 core fissi)
  VVF 135-190 $/core    J1048 (135), W2049 (135-190)
  VCF 350 $/core        J1048, W2049
  NVMe 1,6 TB ~ costo di 128 GB DRAM   J1008 tramite J1 (Lenovo); IPOTESI dichiarata
  Nutanix ARR 2,63 mld $, 32.770 clienti   W2013, W2014
  OVE 4.702,99 $/nodo/anno (1-2 socket, fino a 128 core)  W2038
IPOTESI (non verificate): cliente tipo = 3 host x 2 CPU x 16 core = 96 core; bisogno = +256 GB per host
(768 GB); orizzonte 3 anni; nostra quota 25% del risparmio verificato (regola del progetto).
"""

RAM = 40.89
EXPRESS = 9600.0
VVF_LO, VVF_HI = 135.0, 190.0
VCF = 350.0
HOSTS, CORES = 3, 96
GB_PER_HOST = 256
YEARS = 3
NVME_PER_HOST = 128 * RAM   # IPOTESI: un NVMe 1,6 TB costa come 128 GB di DRAM (Lenovo via J1)
QUOTA = 0.25

gb = HOSTS * GB_PER_HOST
print("A) Piccolo cliente VMware, 96 core, bisogno +%d GB di memoria logica, %d anni" % (gb, YEARS))
dram = gb * RAM
nvme = HOSTS * NVME_PER_HOST
print("  1. Resta su Express/Standard e compra DRAM: %.0f $" % dram)
for nome, prezzo in (("VVF 135", VVF_LO), ("VVF 190", VVF_HI), ("VCF 350", VCF)):
    up = max(CORES, 72) * prezzo - EXPRESS
    tot = up * YEARS + nvme
    print("  2. Passa a %s per avere il tiering: +%.0f $/anno di licenza, + NVMe %.0f $ = %.0f $ in %d anni" % (nome, up, nvme, tot, YEARS))
risp = dram - nvme
fee = risp * QUOTA
print("  3. Nostro modo (dentro la VM, NVMe uguale): risparmio sulla DRAM %.0f $, a noi %.0f $, al cliente %.0f $" % (risp, fee, risp - fee))
print("  Prezzo totale cliente con noi: %.0f $ (NVMe + nostra quota)" % (nvme + fee))

print()
print("B) Nutanix: ARR medio per cliente")
arr, clienti = 2.63e9, 32770
print("  %.0f $ per cliente all'anno" % (arr / clienti))

print()
print("C) OpenShift Virtualization Engine contro VVF sullo stesso nodo da 128 core (listini)")
ove = 4702.99
print("  OVE %.0f $/nodo/anno; VVF 135 -> %.0f; VVF 190 -> %.0f; VCF -> %.0f" % (ove, 128 * VVF_LO, 128 * VVF_HI, 128 * VCF))
print("  DRAM equivalente all'abbonamento OVE di un anno: %.1f GB" % (ove / RAM))
