#!/usr/bin/env python3
"""S1 (giro 2, rilievo S1-5) - A che dimensione di blocco la rete batte un NVMe locale? Solo trasferimento.

Cosa vendiamo e a chi: (contesto) un livello di memoria "RAM di un altro nodo" tra DRAM e NVMe per provider KVM medi.
Qui NON si stima un mercato: si confronta solo il tempo per portare un blocco da 4 KiB, 64 KiB, 2 MiB.
Cosa si conta (METODO 1: tempo per blocco):
  rete:  X0 + byte*8/banda      (X0 = latenza fissa della rete, IPOTESI fatta variare: 5, 11, 50 us;
                                 11 us = TCP in user space DPDK, 4 KiB p90 [S4017]; 50 us circa TCP del kernel [S1020])
  NVMe:  D0 + byte/banda_nvme   (D0 = 25 us lettura 4 KiB [S2015]; banda 5-5,6 GiB/s a blocchi da 1 MiB [S2017])
Non si conta: software dello swap (uguale per i due, ipotesi), code, contesa, protocollo (intestazioni).
"""
GIB = 1024 ** 3
for blocco, nome in ((4096, "4 KiB"), (65536, "64 KiB"), (2 * 1024 * 1024, "2 MiB")):
    print(f"== blocco {nome}")
    for bw_nvme in (5.0, 5.6):
        t_nvme = 25 + blocco / (bw_nvme * GIB) * 1e6
        print(f"  NVMe {bw_nvme} GiB/s: {t_nvme:8.1f} us")
    for gbit in (10, 25, 50, 100):
        for x0 in (5, 11, 50):
            t = x0 + blocco * 8 / (gbit * 1e9) * 1e6
            print(f"  rete {gbit:3d} Gbit/s, latenza fissa {x0:2d} us: {t:8.1f} us")
# banda di rete minima perche' il solo trasferimento di 2 MiB non sia piu' lento dell'NVMe (ignorando le latenze fisse)
for bw_nvme in (5.0, 5.6):
    print(f"Pareggio a 2 MiB (solo banda): rete >= {bw_nvme * GIB * 8 / 1e9:.1f} Gbit/s (NVMe {bw_nvme} GiB/s)")
