# M3: conti per la scheda temi/M3-perche-non-in-casa.md
# Cosa si conta: (A) costo memoria host DRAM-only vs DRAM+NVMe [fonte M3050];
# (B) budget di scrittura NVMe in MB/s per 1 e 3 DWPD contro la velocita' di
#     configurazione d'esempio di memtierd nella documentazione NRI, 50 MB/s [fonti M3047, K2044];
# (C) fattori di miglioramento migrazione dalle slide Red Hat [fonte M3043];
# (D) metadati pghot: 1 byte per pagina 4 KiB per 1 TiB [fonte M3010];
# (E) memoria recuperabile con/senza THP [fonte M3034].
dram, nvme = 40.0, 1.0                     # $/GB, M3050
a_only = 2048*dram
a_mix = 1024*dram + 1024*nvme
print(f"A host 2TB DRAM ${a_only:.0f}; 1TB DRAM+1TB NVMe ${a_mix:.0f}; risparmio ${a_only-a_mix:.0f} ({(a_only-a_mix)/a_only*100:.1f}%)")
for cap_tb in (1.0, 3.84):
    for dwpd in (1, 3):
        mbs = cap_tb*1e12*dwpd/86400/1e6
        print(f"B disco {cap_tb} TB, {dwpd} DWPD -> {mbs:.1f} MB/s medi di scrittura")
memtierd = 50.0                             # MB/s, K2044
for cap_tb in (1.0, 3.84):
    print(f"B memtierd 50 MB/s continui su {cap_tb} TB = {memtierd*1e6*86400/(cap_tb*1e12):.3f} DWPD")
print(f"C shmem migrazione 32s->13s: x{32/13:.2f}; p99 100ms->30us: x{100e-3/30e-6:.0f}")
print(f"C anon migrazione 25s->12s: x{25/12:.2f}; p99 40ms->400us: x{40e-3/400e-6:.0f}")
print(f"C con swap ~40s vs senza ~6s: x{40/6:.1f}")
pages = 2**40 // 4096
print(f"D pagine 4KiB in 1 TiB = {pages}; metadati 1 B/pagina = {pages/2**20:.0f} MiB")
print(f"E recuperabile senza THP 33-49%, con THP 16-25%: rapporto {16/33:.2f}-{25/49:.2f}")
