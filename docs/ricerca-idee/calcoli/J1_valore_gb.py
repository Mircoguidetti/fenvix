#!/usr/bin/env python3
"""J1 - Valore della DRAM non comprata con memoria a livelli DRAM+NVMe su host KVM.

Cosa vendiamo e a chi: software di memoria a livelli per host KVM (Proxmox/OpenStack/KVM)
a hosting provider e MSP che comprano host nuovi; il valore e' la DRAM che non comprano.

Cosa si conta: solo l'acquisto di host nuovi (DRAM + NVMe del livello), niente licenze,
niente energia, niente ricavi in piu'. Metodo 1: distinta del singolo host (tutto DRAM vs
DRAM ridotta + NVMe), per scenari di prezzo. Metodo 2 (file .awk): stesso conto per GB.

Dati (fonte nel memo temi/J1-memoria-livelli-kvm.md):
- RDIMM DDR5 al dettaglio, mediana 12/2026: 40.89 $/GB; 64GB = 39.64 $/GB [J1016]
- Prezzo OEM usato da VMware (ottobre 2026, con sconto 50%): 68-78 $/GB [A017]
- NVMe mixed use 3 DWPD: Lenovo "256 GB DRAM costa circa come due 7600 MAX 1.6 TB" [J1008]
  -> un 1.6 TB costa ~ 128 GB di DRAM. Alternativa: Lenovo "NVMe 4-6 volte meno per GB" [J1028]
- Livello: rapporto 1:1 (default VMware) [A018][J1008]; mirror = 2 dischi [J1008]
- Prezzo MEXT prima di AMD: 3.99 $/GB/anno [J1024]
"""

HOST_LOGICAL_GB = 1024      # memoria che il cliente vuole presentare alle VM per host
TIER_RATIO = 1.0            # 1:1 -> meta' DRAM, meta' NVMe
DRIVE_GB = 1600             # un Micron 7600 MAX 1.6 TB (taglio consigliato da Lenovo) [J1008]
HOSTS_PER_YEAR = [10, 50]   # cliente tipo: piccolo MSP / hosting medio (ipotesi, non verificato)
FEE_SHARE = 0.25            # nostra quota del risparmio verificato (ipotesi di prezzo)

scenari_dram = {"dettaglio 12/2026 [J1016]": 40.89, "OEM VMware 10/2026 basso [A017]": 68.0,
                "OEM VMware 10/2026 alto [A017]": 78.0}

def nvme_cost_per_drive(dram_per_gb, mode):
    if mode == "lenovo_256GB_eq_2_drive":
        return 128 * dram_per_gb           # [J1008]
    if mode == "lenovo_4x":
        return DRIVE_GB * dram_per_gb / 4  # [J1028] caso peggiore per noi
    if mode == "lenovo_6x":
        return DRIVE_GB * dram_per_gb / 6
    raise ValueError(mode)

dram_tiered = HOST_LOGICAL_GB / (1 + TIER_RATIO)
dram_saved = HOST_LOGICAL_GB - dram_tiered
print(f"Host da {HOST_LOGICAL_GB} GB logici, rapporto 1:{TIER_RATIO:g}: DRAM {dram_tiered:.0f} GB, "
      f"DRAM non comprata {dram_saved:.0f} GB, livello NVMe {dram_saved:.0f} GB (1 disco da {DRIVE_GB} GB)")
righe = []
for nome, p in scenari_dram.items():
    for mode in ["lenovo_256GB_eq_2_drive", "lenovo_6x", "lenovo_4x"]:
        for mirror in (1, 2):
            nv = nvme_cost_per_drive(p, mode) * mirror
            all_dram = HOST_LOGICAL_GB * p
            tiered = dram_tiered * p + nv
            net = all_dram - tiered
            righe.append((nome, mode, mirror, all_dram, tiered, net))
            print(f"{nome:34s} {mode:24s} dischi={mirror}  tutto-DRAM={all_dram:9.0f}$  "
                  f"livelli={tiered:9.0f}$  risparmio netto/host={net:9.0f}$  ({net/all_dram*100:5.1f}% della memoria)")

print("\nCliente tipo, scenario centrale (dettaglio 12/2026, 256GB=2 dischi, 1 disco):")
c = [r for r in righe if r[0].startswith("dettaglio") and r[1] == "lenovo_256GB_eq_2_drive" and r[2] == 1][0]
for h in HOSTS_PER_YEAR:
    tot = c[5] * h
    print(f"  {h:3d} host/anno: risparmio {tot:10.0f}$  -> nostra quota {FEE_SHARE:.0%} = {tot*FEE_SHARE:9.0f}$ (una tantum per quegli host)")
c2 = [r for r in righe if r[0].startswith("dettaglio") and r[1] == "lenovo_4x" and r[2] == 2][0]
print("Scenario peggiore (dettaglio, NVMe solo 4x meno caro, mirror):")
for h in HOSTS_PER_YEAR:
    tot = c2[5] * h
    print(f"  {h:3d} host/anno: risparmio {tot:10.0f}$  -> nostra quota {FEE_SHARE:.0%} = {tot*FEE_SHARE:9.0f}$")

mext = 3.99 * dram_saved
print(f"\nConfronto prezzo MEXT pre-AMD (3.99 $/GB/anno) [J1024] sui {dram_saved:.0f} GB spostati: {mext:.0f} $/anno per host;"
      f" in 3 anni {3*mext:.0f} $ contro un risparmio una tantum di {c[5]:.0f} $ (scenario centrale)")
print("Controllo con i numeri VMware (host 1 TB tutto DRAM 55.878$ vs 512+512 33.792$) [A018]: "
      f"risparmio {55878-33792}$ per host")
