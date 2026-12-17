"""T8 (docs/rtl-fpga/fase2/PROGETTO-fase2.md §T8): traguardo di efficienza, efficienza misurata e velocità stimata.

Efficienza = core x VCPL / istruzioni x86 di Verilator per ciclo RTL (più bassa è meglio: Manticore 1,71 nel
benchmark migliore, 6,29 di media). "core" = core in tutto (core per FPGA x FPGA). Efficienza ammessa per lr10:
    C x f x (1/obiettivo - t_x) / I_lr10
con C core in tutto (8 FPGA), f clock dei core, t_x tempo dello scambio fra FPGA per ciclo RTL. Detto in VCPL: lr10
arriva all'obiettivo se il suo VCPL è al più f x (1/obiettivo - t_x).
Proiezione su lr10 (STIMATO): se lr10 avesse la stessa efficienza di un chip, con C core il suo VCPL sarebbe
efficienza x I_lr10 / C.
Velocità stimata: 1 FPGA f / VCPL; 8 FPGA 1 / (VCPL / f + t_x).
Legge numeri/dati.txt; il conto si rifà in numeri/soglia.awk. Uso: python3 soglia.py [dati.txt]
"""
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
CORE_PER_FPGA = (225, 256, 266, 320, 398, 400, 480)  # T1; 256 = K_MAX di compila.py, il massimo che si usa oggi
CLOCK_MHZ = (250, 375, 500)
T_X_US = (0, 2, 5, 10)
FPGA = 8
PIANO_V2 = {2: 4.81, 5: 4.61, 10: 4.22}             # PIANO-v3 riga 59, a 250 MHz, senza programma nel repo


def leggi(nome):
    voci, chip, ops = {}, [], {}
    with open(nome) as f:
        for riga in f:
            p = riga.split()
            if not p or p[0].startswith('#'):
                continue
            if p[0] == 'chip':
                chip.append({'nome': p[1], 'core_fpga': int(p[2]), 'vcpl': int(p[3]), 'x86': int(p[4]),
                             'vl_hz': float(p[5]), 'fpga': int(p[6])})
            elif p[0] == 'ops':
                ops[p[1]] = {'tot': int(p[2]), 'max': int(p[3]), 'vcpl_max': int(p[4]), 'altre': int(p[5]),
                             'vcpl_altre': int(p[6]), 'somma_fpga': int(p[7])}
            else:
                voci[p[0]] = float(p[1])
    return voci, chip, ops


def ammessa(c, f_mhz, t_x_us, periodo_us, x86):
    return c * f_mhz * (periodo_us - t_x_us) / x86      # MHz x µs = cicli del core


def main():
    voci, chip, ops = leggi(sys.argv[1] if len(sys.argv) > 1 else os.path.join(QUI, 'dati.txt'))
    periodo = 1e6 / voci['obiettivo_hz']
    x86 = voci['lr10_x86']
    print(f'obiettivo {voci["obiettivo_hz"]:.0f} Hz: un ciclo RTL ha {periodo:.2f} µs; lr10 {x86:.0f} istruzioni x86 '
          f'per ciclo (RIPORTATO)')
    print('efficienza ammessa (STIMATO) = C x f x (periodo - t_x) / I_lr10; righe: core per FPGA (C = 8 x), '
          'colonne: f MHz / t_x µs')
    print('core/FPGA ' + ' '.join(f'{f}/{t:>2}' for f in CLOCK_MHZ for t in T_X_US))
    for n in CORE_PER_FPGA:
        print(f'{n:>9} ' + ' '.join(f'{ammessa(FPGA * n, f, t, periodo, x86):6.2f}' for f in CLOCK_MHZ for t in T_X_US))
    print('VCPL ammesso per lr10 (STIMATO) = f x (periodo - t_x): ' +
          ', '.join(f'{f}/{t} {f * (periodo - t):.0f}' for f in CLOCK_MHZ for t in T_X_US))
    print('confronto con il piano v2 (250 MHz, 398 core per FPGA):')
    for t, v in PIANO_V2.items():
        print(f'  t_x {t:>2} µs: piano {v:.2f}, questo programma {ammessa(FPGA * 398, 250, t, periodo, x86):.2f}')
    p = sorted(PIANO_V2.items())
    pend = [(p[i + 1][1] - p[i][1]) / (p[i + 1][0] - p[i][0]) for i in range(len(p) - 1)]
    print(f'  pendenze del piano fra i suoi tre punti: {", ".join(f"{x:.4f}" for x in pend)} per µs: diverse, quindi '
          f'nessuna formula lineare in t_x (come questa) li dà tutti e tre')

    print('chip misurati: efficienza = core in tutto x VCPL / x86 di Verilator (dai numeri MISURATI del file dati)')
    for c in chip:
        core = c['core_fpga'] * c['fpga']
        eff = core * c['vcpl'] / c['x86']
        print(f'  {c["nome"]}: {c["core_fpga"]} core per FPGA x {c["fpga"]} FPGA = {core} core, VCPL {c["vcpl"]}, '
              f'x86 {c["x86"]}: efficienza {eff:.2f}')
        print('    proiezione su lr10 (STIMATO): VCPL ' + ', '.join(
            f'{eff * x86 / (FPGA * n):.0f} con {FPGA * n} core' for n in (256, 398)))
        for f in CLOCK_MHZ:
            if c['fpga'] == 1:
                v = f * 1e6 / c['vcpl']
                print(f'    {f} MHz: {v / 1e3:.1f} kHz (STIMATO), Verilator su questa macchina '
                      f'{c["vl_hz"] / 1e3:.1f} kHz (MISURATO): {v / c["vl_hz"]:.2f} volte')
            else:
                vs = [1 / (c['vcpl'] / (f * 1e6) + t * 1e-6) for t in T_X_US]
                print(f'    {f} MHz: ' + ', '.join(f't_x {t} µs {v / 1e3:.1f} kHz' for t, v in zip(T_X_US, vs)) +
                      f' (STIMATO); Verilator su questa macchina {c["vl_hz"] / 1e3:.2f} kHz (MISURATO): '
                      f'{vs[0] / c["vl_hz"]:.1f}-{vs[-1] / c["vl_hz"]:.1f} volte')

    lavoro_per_core(voci, chip, ops, periodo, x86)


def lavoro_per_core(voci, chip, ops, periodo, x86):
    """VCPL di lr10 dal lavoro per core (giri 2-3 delle revisioni di T8). R = VCPL x core in tutto / operazioni del chip
    (operazioni medie per core, come per lr10: niente copie fra FPGA e niente sbilanciamento da nessuna delle due
    parti; sul 64 core copie e sbilanciamento restano dentro il VCPL misurato, quindi dentro R).
    VCPL di lr10 = R x operazioni di lr10 / core di lr10; operazioni di lr10 = istruzioni x86 / x86 per operazione del
    64 core. Con R del 64 core la stima è la stessa della proporzione dall'efficienza (stesso modello)."""
    print('VCPL di lr10 dal lavoro per core (STIMATO): R = VCPL x core in tutto / operazioni del chip')
    R = {}
    for c in chip:
        if c['nome'] not in ops:
            raise SystemExit(f'manca la riga ops di {c["nome"]} in dati.txt')
        o = ops[c['nome']]
        core = c['core_fpga'] * c['fpga']
        R[c['nome']] = c['vcpl'] * core / o['tot']
        print(f'  {c["nome"]}: {o["tot"]} operazioni / {core} core = {o["tot"] / core:.0f} per core, VCPL {c["vcpl"]}: '
              f'R {R[c["nome"]]:.2f}')
        if o['altre']:
            rf = o['vcpl_altre'] * core / o['tot']
            print(f'    se la FPGA più carica scendesse al VCPL più alto delle altre ({o["vcpl_altre"]}): R {rf:.2f}, '
                  f'efficienza {core * o["vcpl_altre"] / c["x86"]:.2f}')
            x86_op, r_oggi, r_fix = c['x86'] / o['tot'], R[c['nome']], rf
            print(f'    x86 per operazione {x86_op:.3f}; lr10 / 64 core in x86 per ciclo {x86 / c["x86"]:.2f}; operazioni '
                  f'nelle FPGA (copie, catene e letture anticipate) {o["somma_fpga"] / o["tot"]:.4f} volte il chip, FPGA più carica {o["max"] * c["fpga"] / o["somma_fpga"]:.4f} volte la media')
    if 'x86_op' not in locals():
        raise SystemExit('serve una riga ops con più FPGA (il 64 core) in dati.txt')
    op_lr10 = x86 / x86_op
    al_carico(chip, ops, op_lr10, periodo)
    print(f'  lr10: {op_lr10:.0f} operazioni (STIMATO). VCPL di lr10 con R di oggi {r_oggi:.2f} e con la FPGA lenta '
          f'corretta {r_fix:.2f}, contro il VCPL ammesso:')
    casi = [(250, 2), (250, 10), (375, 2), (375, 10)]
    print('    core/FPGA  per core  VCPL oggi  VCPL corretta | ' + '  '.join(f'{f}/{t}: ammesso, margini' for f, t in casi))
    for n in (256, 266, 320, 398):
        pc = op_lr10 / (FPGA * n)
        v1, v2 = r_oggi * pc, r_fix * pc
        print(f'    {n:>9} {pc:9.0f} {v1:10.0f} {v2:14.0f} | ' + '  '.join(
            f'{f * (periodo - t):.0f}, {f * (periodo - t) / v1:.2f}/{f * (periodo - t) / v2:.2f}' for f, t in casi))
        print(f'      R massimo per stare nel caso: ' + ', '.join(f'{f}/{t} {f * (periodo - t) / pc:.2f}' for f, t in casi)
              + f'; t_x massimo a 250 MHz {periodo - v1 / 250:.2f} µs (oggi), {periodo - v2 / 250:.2f} µs (corretta); '
              f'clock minimo con t_x 2 µs {v1 / (periodo - 2):.0f} MHz (oggi), {v2 / (periodo - 2):.0f} MHz (corretta)')

def al_carico(chip, ops, op_lr10, periodo):
    """R misurato al carico per core di lr10 (REGISTRI.md, corse k 80 e k 96 del 64 core): a pari operazioni per core
    il VCPL stimato di lr10 è R x operazioni per core, cioè il VCPL misurato della corsa; i core per FPGA di lr10 con
    quel carico sono operazioni di lr10 / (8 x operazioni per core della corsa)."""
    print('R misurato al carico per core di lr10 (corse del 64 core su 8 FPGA con k dato; MISURATO il VCPL, STIMATO lr10):')
    for c in chip:
        o = ops.get(c['nome'])
        if not o or not o['altre']:
            continue
        core = c['core_fpga'] * c['fpga']
        pc = o['tot'] / core
        n = op_lr10 / (FPGA * pc)
        r, rf = c['vcpl'] * core / o['tot'], o['vcpl_altre'] * core / o['tot']
        print(f'  {c["nome"]}: {pc:.0f} operazioni per core, R {r:.2f} (FPGA lenta corretta {rf:.2f}); lr10 a '
              f'{n:.1f} core per FPGA: VCPL {r * op_lr10 / (FPGA * n):.0f} / {rf * op_lr10 / (FPGA * n):.0f}; margini ' +
              ', '.join(f'{f}/{t} {f * (periodo - t) / c["vcpl"]:.2f}/{f * (periodo - t) / o["vcpl_altre"]:.2f}'
                        for f, t in ((250, 2), (250, 10), (375, 2), (375, 10))) +
              f'; clock minimo con t_x 2 µs {c["vcpl"] / (periodo - 2):.0f}/{o["vcpl_altre"] / (periodo - 2):.0f} MHz')


if __name__ == '__main__':
    main()
