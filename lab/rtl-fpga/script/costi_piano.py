"""Costi stimati delle fasi 3-6 (le fasi 1-2 sono a 0 €, regola di Mirko del 14/12/2026) del piano (docs/rtl-fpga/PIANO.md). Conta: ore di istanza AWS on-demand (USA) per
sintesi Vivado (m7i.4xlarge, 64 GiB), per compilare e misurare i SoC grandi
nelle fasi 1-2 (r7i.8xlarge, 256 GiB, 32 vCPU) e per prove su FPGA (f2.6xlarge, f2.48xlarge). Le ore sono stime mie."""
P = {"grande": 2.1168, "sintesi": 0.8064, "f2.6xlarge": 1.98, "f2.48xlarge": 15.84}  # listino AWS letto il 14/12/2026
fasi = {
    "3 core su 1 FPGA": {"sintesi": 30 * 6, "f2.6xlarge": 60},
    "4 otto FPGA, SoC grande": {"sintesi": 20 * 8, "f2.48xlarge": 30},
    "5 testbench": {"f2.6xlarge": 40, "f2.48xlarge": 5},
    "6 prodotto da mostrare": {"f2.48xlarge": 10},
}
tot = 0
for f, u in fasi.items():
    c = sum(P[k] * h for k, h in u.items()); tot += c
    print(f"fase {f:26} {c:8.2f} $")
print(f"totale {tot:.2f} $")
print("fuori dal totale, solo se dimostrato indispensabile: 60 h di r7i.8xlarge = %.2f $" % (60 * P["grande"]))
