"""Conti dell'analisi aziende AI (17/12/2026, versione dopo il giro 5). Uso: python3 -I conta.py aziende.csv
Cosa si conta:
 1) nella tabella delle 13 aziende, quante hanno 1 in ogni colonna (1 = trovato nelle fonti lette;
    0 = la fonte dice di no o non lo nomina; n = non trovato). Le 'n' NON contano come 1.
 2) quante volte un emulatore è più veloce del nostro traguardo (27,8 kHz su lr10): Samsung (DVCon India 2024)
    Palladium Z2 600-1.400 kHz (tab. I e IV, a livello di porte), emulatore FPGA 2.000 kHz (tab. I).
 3) con la velocità di compilazione DICHIARATA da Cadence per Palladium Z1 (140 milioni di porte all'ora) e Z2 (10 miliardi in 10 h), quante porte
    compila nel tempo del nostro flusso misurato sul Rocket a 64 core (2.202-2.711 s).
 4) conti piccoli citati nel testo: somme dei tempi del nostro flusso, rapporto 64 core / 1 core, bit per ciclo Positron.
 5) Parendi diviso il miglior Verilator (massimo delle 4 colonne) per ogni design di lab/rtl-fpga/dati/parendi_tab3.csv.
Secondi modi: conta.awk (punti 1-3), piccoli.awk (punto 4), parendi.awk (punto 5).
"""
import csv, os, sys
righe = list(csv.DictReader(open(sys.argv[1], encoding="utf-8"), delimiter=";"))
print("aziende:", len(righe))
for col in ["tile_ripetute","riscv","memoria_impilata_o_hbm","multi_chip","uvm","cocotb","verilator",
            "sim_commerciale","emulatore","fpga_prototipo","analogico","zebu_o_palladium","uvm_richiesto"]:
    uno = [r["azienda"] for r in righe if r[col] == "1"]
    print(f"{col}: {len(uno)} su {len(righe)} -> {','.join(uno)}")
print("emulatore o prototipo FPGA:", sum(1 for r in righe if r["emulatore"] == "1" or r["fpga_prototipo"] == "1"), "su", len(righe))
print("nessun emulatore nominato:", ",".join(r["azienda"] for r in righe if r["emulatore"] != "1"))
print("indipendenti:", sum(1 for r in righe if r["stato_dic_2026"] == "indipendente"))
f_noi = 27_800.0
for f_emu in (600_000.0, 1_400_000.0, 2_000_000.0):
    print(f"emulatore {f_emu/1e3:.0f} kHz / noi 27,8 kHz = {f_emu/f_noi:.1f} volte")
for c_noi in (2202.0, 2711.0):
    print(f"Cadence 140 Mporte/h: in {c_noi:.0f} s si compilano {140e6 * c_noi / 3600 / 1e6:.1f} milioni di porte")
    print(f"Cadence Z2 1.000 Mporte/h: in {c_noi:.0f} s si compilano {1e9 * c_noi / 3600 / 1e6:.1f} milioni di porte")
print("flusso 64 core:", 54 + 144 + 2004, "s e", round(54 + 298.4 + 2359, 1), "s")
print("64 core / 1 core:", round(2004 / 168.1, 1), "-", round(2359 / 168.1, 1), "volte")
print("Positron 16 Tbps a 2 GHz:", int(16e12 / 2e9), "bit per ciclo")
tab3 = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "..", "lab", "rtl-fpga", "dati", "parendi_tab3.csv")
for riga in open(tab3, encoding="utf-8"):
    if riga.startswith("#") or not riga.strip():
        continue
    c = riga.strip().split(",")
    migliore = max(float(x) for x in c[1:5])
    n = int(c[0][2:])
    print(f"parendi {c[0]} ({n*n-3} core): {float(c[5]):.2f} / {migliore:.2f} = {float(c[5])/migliore:.2f}")
