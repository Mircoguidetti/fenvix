"""Confronto provider FPGA (15/12/2026). Cosa si conta:
(1) memoria interna (BRAM + URAM) per FPGA, dove stanno le istruzioni del motore;
(2) quante FPGA servono per tenere dentro le istruzioni di lr10 (32,2 M x 8 byte, memo sez. 7);
(3) banda HBM rispetto alla VU47P; (4) dollari per FPGA-ora con prezzo pubblico;
(5) giorni del passaggio da F2 al cluster HACC (passaggio.csv, STIMATO)."""
import csv, math, os
d = os.path.dirname(os.path.abspath(__file__))
rows = list(csv.DictReader(open(os.path.join(d, "fpga_dati.csv"))))
LR10_MB = 32.2e6 * 8 / 1e6
print(f"istruzioni lr10: {LR10_MB:.1f} MB")
print("FPGA | memoria utile per istruzioni da 64 bit, MB decimali | FPGA minime per lr10 | LUT migliaia | HBM GB/s | banda rispetto VU47P")
for r in rows:
    if r["tipo"] != "chip":
        continue
    # bit grezzi (con parita'), poi solo le parole da 64 bit su 72 (le istruzioni sono "4096x64 URAM")
    if r["sram_mb_dich"]:
        bit = float(r["sram_mb_dich"]) * 8e6          # 43 MB DICHIARATO, ipotesi: decimali e con parita'
    elif r["bram_n"]:
        bit = int(r["bram_n"]) * 36864 + int(r["uram_n"]) * 294912
    else:
        bit = (float(r["bram_mb"]) + float(r["uram_mb"])) * 1048576  # Mb di AMD sono binari
    mb = bit * 64 / 72 / 8 / 1e6
    n = math.ceil(LR10_MB / mb)
    print(f"{r['nome']} | {mb:.1f} | {n} | {r['lut_k'] or '-'} | {r['hbm_gbs']} | {float(r['hbm_gbs'])/460:.2f}")
print()
print("istanza | FPGA | $/h | $/FPGA-ora")
for r in rows:
    if r["tipo"] == "istanza":
        print(f"{r['nome']} | {r['fpga']} | {float(r['usd_h']):.4f} | {float(r['usd_h'])/int(r['fpga']):.4f}")
p = list(csv.DictReader(open(os.path.join(d, "passaggio.csv"))))
lav = sum(float(x["giorni"]) for x in p[1:])
print()
print(f"passaggio a HACC: attesa {float(p[0]['giorni']):.0f} g + lavoro {lav:.0f} g = {float(p[0]['giorni'])+lav:.0f} g")
print(f"costo f2.48xlarge 4 h con IVA: {4*15.84/1.0855*1.22:.2f} EUR")
