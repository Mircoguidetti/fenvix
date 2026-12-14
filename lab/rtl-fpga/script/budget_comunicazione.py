"""SUPERATO da soglia_fase3.py (non conta la memoria; revisore esterno, giro 2). Tempo che resta per la comunicazione tra FPGA in ogni ciclo RTL, su f2.48xlarge (8 FPGA), se le FPGA si
scambiano i dati solo passando dalla memoria della CPU (AWS: nessun collegamento diretto supportato).
Conta: tempo per ciclo RTL richiesto per il 3x (1/27,8 kHz) meno il tempo di calcolo per ciclo dato dal tetto di
calcolo della fase 2 (tetti_fase2.py, 8 FPGA da 398 core). Ipotesi: calcolo e scambio NON si sovrappongono (caso
peggiore) e c'e' 1 scambio per ciclo RTL. Risultato: microsecondi disponibili per lo scambio."""
obiettivo_khz = 3 * 9.27  # 3x il miglior Verilator multithread su lr10 (Parendi tab. 3: 9,27 kHz)
tetti = {"lr10 media": 47.00, "lr10 migliore": 173.03, "sr15 media": 52.54, "sr15 migliore": 193.43}
t_obj = 1e3 / obiettivo_khz  # microsecondi per ciclo RTL
print(f"obiettivo {obiettivo_khz:.2f} kHz = {t_obj:.2f} us per ciclo RTL")
for k, kHz in tetti.items():
    t_calc = 1e3 / kHz
    print(f"{k:14} calcolo {t_calc:6.2f} us/ciclo -> per lo scambio restano {t_obj - t_calc:6.2f} us")
