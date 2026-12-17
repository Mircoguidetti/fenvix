"""Conti dell'analisi aziende AI (17/12/2026, corretti dopo il giro 1). Uso: python3 -I conta.py aziende.csv
Cosa si conta:
 1) nella tabella delle 13 aziende, quante hanno 1 in ogni colonna (1 = trovato nelle fonti lette;
    0 = la fonte dice di no o non lo nomina; n = non trovato). Le 'n' NON contano come 1.
 2) quante volte un emulatore è più veloce del nostro traguardo (27,8 kHz su lr10), con le coppie
    (compilazione, velocità) riportate da Samsung (DVCon India 2024): emulatore ASIC (Palladium Z2)
    600 kHz con 18 h (tab. I), tab. IV flusso ASIC: SoC1 12 h a 1.100 kHz e 8 h a 1.400 kHz,
    SoC2 18 h a 780 kHz e 13 h a 1.050 kHz (accoppiamento come letto nella tabella); emulatore FPGA 2.000 kHz con 24 h (tab. I).
 3) numero di cicli N* sotto il quale noi finiamo prima, contando una compilazione per modifica:
    T_emu = C_emu + N/f_emu, T_noi = C_noi + N/f_noi  ->  N* = (C_emu - C_noi) / (1/f_noi - 1/f_emu);
    e le ore di corsa nostra corrispondenti, N*/f_noi. Se C_noi >= C_emu, N* = 0 (vince sempre l'emulatore).
    C_noi: 26 s e 40 min (Parendi, RIPORTATO); 2.202 s e 2.711 s = nostro Rocket a 64 core MISURATO nel repo
    (elaborazione 54 s + conversione 144 s + compilazione 2.004 s; 54 + 298 + 2.359 s); 8 h come caso ipotetico.
 4) Parendi diviso il miglior Verilator (massimo delle 4 colonne) per ogni design di lab/rtl-fpga/dati/parendi_tab3.csv:
    quanto il metodo "molti core" vince o perde al variare della taglia del design.
"""
import csv, sys
righe = list(csv.DictReader(open(sys.argv[1], encoding="utf-8"), delimiter=";"))
print("aziende:", len(righe))
for col in ["tile_ripetute","riscv","memoria_impilata_o_hbm","multi_chip","uvm","cocotb","verilator",
            "sim_commerciale","emulatore","fpga_prototipo","analogico","zebu_o_palladium","uvm_richiesto"]:
    uno = [r["azienda"] for r in righe if r[col] == "1"]
    print(f"{col}: {len(uno)} su {len(righe)} -> {','.join(uno)}")
emu_o_fpga = [r["azienda"] for r in righe if r["emulatore"] == "1" or r["fpga_prototipo"] == "1"]
print("emulatore o prototipo FPGA:", len(emu_o_fpga), "su", len(righe))
nessuno = [r["azienda"] for r in righe if r["emulatore"] != "1"]
print("nessun emulatore nominato:", ",".join(nessuno))
indip = [r["azienda"] for r in righe if r["stato_dic_2026"] == "indipendente"]
print("indipendenti:", len(indip))
f_noi = 27_800.0
for f_emu in (600_000.0, 780_000.0, 1_400_000.0, 2_000_000.0):
    print(f"emulatore {f_emu/1e3:.0f} kHz / noi 27,8 kHz = {f_emu/f_noi:.1f} volte")
coppie = [(18.0, 600_000.0), (12.0, 1_100_000.0), (8.0, 1_400_000.0), (18.0, 780_000.0), (13.0, 1_050_000.0), (24.0, 2_000_000.0)]
for c_noi_h in (26/3600, 40/60, 2202/3600, 2711/3600, 8.0):
    for c_emu_h, f_emu in coppie:
        dc = (c_emu_h - c_noi_h) * 3600
        n = max(0.0, dc / (1/f_noi - 1/f_emu))
        print(f"comp noi {c_noi_h:.4f} h, emu {c_emu_h:g} h a {f_emu/1e3:.0f} kHz: N* = {n:.3e} cicli = {n/f_noi/3600:.1f} h di corsa nostra")

import os
tab3 = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "..", "lab", "rtl-fpga", "dati", "parendi_tab3.csv")
for riga in open(tab3, encoding="utf-8"):
    if riga.startswith("#") or not riga.strip():
        continue
    c = riga.strip().split(",")
    migliore = max(float(x) for x in c[1:5])
    print(f"parendi {c[0]}: {float(c[5]):.2f} / {migliore:.2f} = {float(c[5])/migliore:.2f}")
