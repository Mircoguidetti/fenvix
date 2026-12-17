"""Quanto resta del 3x su lr10 quando il banco gira fuori dal motore (cocotb o UVM), per scenario.
Cosa si conta: tempo per ciclo RTL = tempo del chip + tempo del banco + viaggio host<->FPGA, mediato su N cicli fra
due interventi del banco. Velocita' relativa = tempo con Verilator / tempo con noi, con lo stesso banco.
Il chip in Verilator costa sempre T_VER, con noi T_NOI = 1/27,8 kHz: senza banco il rapporto e' 2,999 (3 arrotondato).
Rifatto in velocita.awk con frequenze invece che tempi (stesso modello riscritto: controlla i conti, non il modello).

Dati (etichette in STIMA.md):
  T_VER  = 1/9,27 kHz: miglior Verilator multithread su lr10, solo chip (RIPORTATO, Parendi, PIANO.md)
  T_NOI  = 1/27,8 kHz: obiettivo del motore su lr10 (STIMATO, traguardo del piano: 3x)
  banco cocotb per intervento: 4,7 us (solo clock, cocotb 1.x: conto nostro su discussione cocotb #3579, (580-17) s
           su 1,2e8 cicli, cicli = ipotesi nostra: stessa durata della prova Icarus, "10 s a 12 MHz"), 20, 114, 200 us (114 = (5,116-1) s / 36.167
           cicli di coreblocks PR 1110: tempo totale meno 1 s fisso, comprende anche la simulazione del core)
  RT = 0, 2, 10 us: viaggio host<->FPGA per intervento (STIMATO, stesso ordine del t_x di NUMERI.md; 0 = caso limite)
  UVM a segnali: quota s del tempo TOTALE di Verilator spesa nel banco, 20% e 50% (20%: esempio di van der Schoot e
           Yehia, DVCon); banco per ciclo = s/(1-s) * T_VER
"""
T_VER = 1e6 / 9270
T_NOI = 1e6 / 27800
PY_CLK = (580 - 17) / 1.2e8 * 1e6
PY_ATT = (5.116 - 1) / 36167 * 1e6

def rel(n, banco, rt):
    return (n * T_VER + banco) / (n * T_NOI + banco + rt)

print(f'T_VER {T_VER:.2f} us, T_NOI {T_NOI:.2f} us, banco solo clock {PY_CLK:.2f} us, banco attivo {PY_ATT:.2f} us')
print('cocotb, banco che interviene ogni N cicli: velocita relativa con RT 0 / 2 / 10 us')
for nome, b in [('solo clock', PY_CLK), ('banco 20 us', 20.0), ('banco attivo', PY_ATT), ('banco 200 us', 200.0)]:
    for n in (1, 10, 100, 1000):
        print(f'  {nome:12s} N={n:5d}: {rel(n, b, 0):.2f} / {rel(n, b, 2):.2f} / {rel(n, b, 10):.2f}')
print('UVM a segnali, intervento a ogni ciclo, quota s del banco nel tempo totale di Verilator: RT 0 / 2 / 10 us')
for s in (0.2, 0.5):
    b = s / (1 - s) * T_VER
    print(f'  s={s:.0%} (banco {b:.2f} us): {rel(1, b, 0):.2f} / {rel(1, b, 2):.2f} / {rel(1, b, 10):.2f}')
print('senza comando a blocchi ma senza Python a ogni ciclo (il runtime in C fa N=1 viaggi): banco 0, RT 2 / 10 us')
print(f'  {rel(1, 0, 2):.2f} / {rel(1, 0, 10):.2f}')
print(f'tetto con motore infinitamente veloce: s=20% {1/0.2:.1f}, s=50% {1/0.5:.1f} (Amdahl)')
