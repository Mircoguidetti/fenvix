"""Conti dell'ISA v4 (ISA-v4.md §9). Ingressi: numeri di A2 e della fase 3a, copiati qui con la loro fonte.
Rifatto in modo indipendente in `conti_v4.awk`: `diff <(python3 conti_v4.py) <(awk -f conti_v4.awk)` è vuoto."""
MHZ = 250                                   # ipotesi di clock della fase 2 (non misurata)
CORE = 96                                   # core per FPGA, k 96
VCPL = (4450, 5040)                         # MISURATO, fase3a/a2/RISULTATI-A2.md sez. 2, A2 (a) a k 96
TX = (3.56, 7.51)                           # STIMATO, stesso file sez. 2, t_x con 8 FPGA dopo A2 (µs)
PAROLE = 432 + 292 + 619 + 272 + 265 + 451 + 335        # MISURATO, stesso file sez. 2: parole verso la FPGA 1, la più carica
L = 14
EURO_H = 0.8064 / 1.0855 * 1.22             # m7i.4xlarge con IVA, PIANO-v4.md sez. 6 (fase 0, voce D) e CONTROLLO.md N2

print(f'parole verso la FPGA più carica: {PAROLE}; XRCV per core per Vcycle, almeno: {PAROLE / CORE:.1f}')
print(f'XRCV sul periodo: {100 * PAROLE / CORE / VCPL[1]:.2f}-{100 * PAROLE / CORE / VCPL[0]:.2f} %')
for v in VCPL:
    for t in TX:
        T, X = v / MHZ, round(t * MHZ)
        print(f'VCPL {v} t_x {t}: periodo {T:.2f} us, X {X} cicli; '
              f'in coda {1000 / (T + t):.1f} kHz, nascosto {1000 / T:.1f} kHz, rapporto {(T + t) / T:.2f}; '
              f'ultimo XSEND di stato: voli 1 al {100 * (v - L - X) / v:.0f} % del periodo, '
              f'voli 2 al {100 * (2 * v - L - X) / v:.0f} %; '
              f'corsa da 1 Vcycle con voli 2: {2 * T / (T + t):.2f} volte il tempo della v2')
for h in (11, 16):
    print(f'una sintesi da {h} h: {EURO_H * h:.2f} euro; 30 sintesi: {30 * EURO_H * h:.2f} euro')
