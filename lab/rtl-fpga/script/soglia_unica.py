"""SUPERATO da soglia_fase3.py (non conta la memoria; revisore esterno, giro 2). Soglia unica per 3a + fase 3 (rilievo A1 della revisione eng v2): per il 3x su lr10 su 8 FPGA il tempo di un ciclo RTL
e' calcolo + scambio <= 1/27,81 kHz = 35,96 us. Calcolo = istruzioni per FPGA / (core x MHz) us.
Istruzioni per ciclo RTL lr10: 32,2 M (efficienza media) o 8,7 M (migliore), da tetti_fase2.py; divise su 8 FPGA.
Stampa: core x MHz necessari per ogni tempo di scambio, e core necessari a 250 MHz (clock della shell AWS)."""
t_obj = 1e3 / (3 * 9.27)
for nome, istr in (("media", 32.2e6), ("migliore", 8.7e6)):
    per_fpga = istr / 8
    for t in (0, 2, 5, 10, 14.68):
        if t >= t_obj: continue
        cm = per_fpga / (t_obj - t)
        print(f"lr10 {nome:8} scambio {t:5.2f} us -> core x MHz >= {cm:9.0f}; a 250 MHz servono {cm/250:6.0f} core per FPGA")
