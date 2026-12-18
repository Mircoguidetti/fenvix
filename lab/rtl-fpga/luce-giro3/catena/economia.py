"""Regressione notturna (tanti test): cicli simulati per ogni dollaro, Verilator sulla CPU contro F2 (oggi e con la
catena). Cosa si conta: cicli RTL simulati per ora e per dollaro sul Rocket a 64 core (il chip grande che abbiamo
misurato), tutti i core della macchina occupati. Rifatto in due modi (velocità per prezzo, e costo di un miliardo di
cicli); i due devono dare lo stesso rapporto.

Cosa vendiamo e a chi: simulazione RTL più veloce di Verilator, a ore, per startup di chip che usano Verilator in CI.
Numeri (etichette):
- Verilator 1 thread sul 64 core: 1,30 kHz, MISURATO su EPYC 9V45 di GitHub (lab/rtl-fpga/verilator-veloce/RISULTATI.md);
  su c7a (Zen 4) si suppone uguale: STIMATO. Contesa della memoria fra 192 copie: NON contata (favorisce la CPU).
- c7a.48xlarge: 192 vCPU = 192 core, 9,853 $/h on-demand (RIPORTATO, instances.vantage.sh, 18/12/2026).
- f2.48xlarge: 8 FPGA, 192 vCPU (96 core con SMT, STIMATO), 15,84 $/h (RIPORTATO, HANDOFF.md).
- Motore oggi, 1 test sul 64 core a 8 FPGA: 73,0 kHz con t_x 2 µs, 46,1 kHz con 10 µs (STIMATO da VCPL MISURATO,
  fase2/NUMERI.md §2).
- Catena: velocità totale = f / VCPL(L'); VCPL(L') = rapporto MISURATO sul chip di 16 PicoRV32 a k 256
  (misura_catena.py, risultati/catena_m16.json) x istruzioni del core più carico del 64 core a k 256 (203.541 / 256 =
  795, MISURATO in fase2/numeri/dati.txt). Applicare il rapporto di un altro chip è STIMATO.
- Host di F2 che fa girare anche Verilator: 96 core a 1,0 kHz (STIMATO, CPU più vecchia).
"""
import json
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
F_MOTORE = 250e6
OP_CORE_MAX_64 = 203541 / 256
VL_KHZ = 1.30
C7A = (192, 9.853)
F2_PREZZO, F2_HOST_CORE, F2_HOST_KHZ = 15.84, 96, 1.0


def rapporti_catena(percorso):
    d = json.load(open(percorso))
    r = {x['K']: x['vcpl'] / x['op_core_max'] for x in d['righe'] if x.get('k') == 256 and 'vcpl' in x}
    return r


def main():
    rap = rapporti_catena(sys.argv[1] if len(sys.argv) > 1 else os.path.join(QUI, 'risultati', 'catena_m16.json'))
    casi = [('Verilator, c7a.48xlarge, 192 test insieme', C7A[0] * VL_KHZ, C7A[1]),
            ('F2 oggi, 1 test, t_x 2 µs', 73.0, F2_PREZZO),
            ('F2 oggi, 1 test, t_x 10 µs', 46.1, F2_PREZZO),
            ('F2 oggi + Verilator sull\'host, t_x 2 µs', 73.0 + F2_HOST_CORE * F2_HOST_KHZ, F2_PREZZO)]
    for K in sorted(rap):
        v = F_MOTORE / (OP_CORE_MAX_64 * rap[K]) / 1e3
        casi.append((f'F2 catena K={K} (VCPL/lavoro {rap[K]:.2f}) + host', v + F2_HOST_CORE * F2_HOST_KHZ, F2_PREZZO))
    base1 = casi[0][1] / casi[0][2]
    base2 = casi[0][2] / (casi[0][1] * 1e3 * 3600) * 1e9
    print('caso | kHz in tutto | $/h | kHz per $/h (modo 1) | $ per 10^9 cicli (modo 2) | rispetto a Verilator (1) | (2)')
    for nome, khz, prezzo in casi:
        m1 = khz / prezzo
        m2 = prezzo / (khz * 1e3 * 3600) * 1e9
        r1, r2 = m1 / base1, base2 / m2
        assert abs(r1 - r2) < 1e-9, (r1, r2)
        print(f'{nome} | {khz:.1f} | {prezzo:.2f} | {m1:.2f} | {m2:.3f} | {r1:.2f} | {r2:.2f}')


if __name__ == '__main__':
    main()
