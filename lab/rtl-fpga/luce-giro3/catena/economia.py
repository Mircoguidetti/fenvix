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
- Catena: velocità totale = f / VCPL_K, con VCPL_K = 2.927 (VCPL MISURATO del 64 core a k 256, fase2/numeri/dati.txt)
  x VCPL(k 256, K) / VCPL(k 256, K 1) MISURATI sul chip di 16 PicoRV32 (misura_catena.py, risultati/catena_m16.json).
  Così con K = 1 la catena è il motore di oggi (correzione del giro 1: prima si usava 203.541 / 256, che è la media
  per core della FPGA più carica, non il core più carico). Applicare il guadagno di un altro chip è STIMATO. Con K >= 2
  lo scambio t_x si suppone coperto dagli altri test (STIMATO).
- Controllo dei due modi: il modo 2 riparte dalle velocità per core e dal tempo per ciclo; per le righe della catena
  è la stessa formula girata, quindi controlla unità e costanti scritte a mano (73,0 e 46,1 kHz), non i dati
  misurati. Il confronto fra due campi del JSON controlla solo la lettura delle righe giuste, non la misura.
- Host di F2 che fa girare anche Verilator: 96 core a 1,0 kHz (STIMATO, CPU più vecchia).
"""
import json
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
F_MOTORE = 250e6
VCPL_64 = 2927
VL_KHZ = 1.30
C7A = (192, 9.853)
F2_PREZZO, F2_HOST_CORE, F2_HOST_KHZ = 15.84, 96, 1.0


def rapporti_catena(percorso):
    d = json.load(open(percorso))
    righe = [x for x in d['righe'] if x.get('k') == 256 and 'vcpl' in x]
    v = {x['K']: x['vcpl'] for x in righe}
    r = {K: v[K] / v[1] for K in v}
    # controllo da un'altra strada: il campo totale_rel_stesso_k che misura_catena.py ha calcolato da sé
    for x in righe:
        assert abs(r[x['K']] - 1 / x['totale_rel_stesso_k']) < 2e-3, (x['K'], r[x['K']], x['totale_rel_stesso_k'])
    return r


def main():
    rap = rapporti_catena(sys.argv[1] if len(sys.argv) > 1 else os.path.join(QUI, 'risultati', 'catena_m16.json'))
    casi = [('Verilator, c7a.48xlarge, 192 test insieme', C7A[0] * VL_KHZ, C7A[1]),
            ('F2 oggi, 1 test, t_x 2 µs', 73.0, F2_PREZZO),
            ('F2 oggi, 1 test, t_x 10 µs', 46.1, F2_PREZZO),
            ('F2 oggi + Verilator sull\'host, t_x 2 µs', 73.0 + F2_HOST_CORE * F2_HOST_KHZ, F2_PREZZO)]
    for K in sorted(rap):
        if K == 1:
            continue                                 # K = 1 è "F2 oggi"
        v = F_MOTORE / (VCPL_64 * rap[K]) / 1e3
        casi.append((f'F2 catena K={K} (VCPL x {rap[K]:.3f}) + host', v + F2_HOST_CORE * F2_HOST_KHZ, F2_PREZZO))
    # Modo 1: kHz in tutto / prezzo orario. Modo 2 (indipendente, da zero dai dati di partenza): tempo di macchina
    # per un ciclo simulato (secondi), poi dollari per 10^9 cicli = prezzo al secondo x tempo per ciclo x 10^9.
    def tempo_ciclo(nome):
        if nome.startswith('Verilator'):
            return 1 / (VL_KHZ * 1e3) / C7A[0]                      # un ciclo su un core, 192 core in parallelo
        host = 1 / (F2_HOST_CORE * F2_HOST_KHZ * 1e3)
        if 'catena' in nome:
            K = int(nome.split('K=')[1].split()[0])
            t_k = K * VCPL_64 * rap[K] / F_MOTORE                   # K test a turno: K x VCPL_K cicli di macchina
            fpga = t_k / K
        else:
            t_x = 2e-6 if '2 µs' in nome else 10e-6
            fpga = VCPL_64 / F_MOTORE + t_x
        if 'host' not in nome:
            return fpga
        return 1 / (1 / fpga + 1 / host)                            # FPGA e host lavorano insieme
    base1 = casi[0][1] / casi[0][2]
    m2_vl = C7A[1] / 3600 * tempo_ciclo(casi[0][0]) * 1e9
    print('caso | kHz in tutto | $/h | kHz per $/h (modo 1) | $ per 10^9 cicli (modo 2) | rispetto a Verilator (1) | (2)')
    for nome, khz, prezzo in casi:
        m1 = khz / prezzo
        m2 = prezzo / 3600 * tempo_ciclo(nome) * 1e9
        r1, r2 = m1 / (casi[0][1] / casi[0][2]), m2_vl / m2
        assert abs(r1 - r2) < 1e-3, (nome, r1, r2)                  # controlla unità e costanti scritte a mano
        print(f'{nome} | {khz:.1f} | {prezzo:.2f} | {m1:.2f} | {m2:.3f} | {r1:.2f} | {r2:.2f}')
    # Casi peggiori per la catena (STIMATO): lo scambio t_x = 2 µs non tutto nascosto
    print('catena con t_x pagato | K | kHz in tutto (con host) | rispetto a Verilator per $')
    for K in sorted(rap):
        if K == 1:
            continue
        t_ciclo = VCPL_64 * rap[K] / F_MOTORE                       # secondi per ciclo di un test, senza t_x
        giro = K / (K * t_ciclo + 2e-6) / 1e3                       # t_x una volta per giro di K test
        ogni = 1 / (t_ciclo + 2e-6) / 1e3                           # t_x per ogni test
        for nome, khz in (('una volta per giro', giro), ('per ogni test', ogni)):
            tot = khz + F2_HOST_CORE * F2_HOST_KHZ
            print(f'{nome} | {K} | {tot:.1f} | {tot / F2_PREZZO / base1:.2f}')

if __name__ == '__main__':
    main()
