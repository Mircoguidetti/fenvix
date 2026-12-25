#!/usr/bin/env python3
"""What the trial synthesis of core v4 (24/12) says about 5.5x on lr10, and how many cores fit. Measures nothing.

Usage: python3 speed_synthesis.py          prints the tables and checks itself against numbers already in the repository
Second way, written apart: speed_synthesis.awk; compare_speed.sh runs both and compares them.

Period of one chip cycle, in engine cycles, for the overlapped exchange of core v4 when the received values are needed at once
(docs/rtl-fpga/core-v4/conti-d4/lr10_vero.py, road v4 with d = 0):
    period = max(VCPL, last send + L + transport + exchange inside the machine)
The transport is kept in cycles as simulated at 250 MHz: at a lower clock it really takes fewer cycles, so the speed is a low one.
"""
import csv
import pathlib

HERE = pathlib.Path(__file__).resolve().parent
S = {r['name']: float(r['value']) for r in csv.DictReader(open(HERE / 'synthesis_numbers.csv', encoding='utf-8'))}
VERILATOR = 9270                # Hz, from the Parendi paper. We measured 19,960 on 25/12/2026 (docs/rtl-fpga/verilator-lr10/RISULTATI-MISURA.md): this file stays as it was, with a warning in its output
GOAL = 5.5
CLOCK = min(S['clock_S'], S['clock_today'], S['clock_exchange'], S['clock_host'], 250)
L, INSIDE = 14, 693             # latency of the core; exchange inside the machine, high limit (lr10_vero.py)
ONE, EIGHT = 663, 1226          # transport, slowest of 10 rounds: latencies of one FPGA; estimated for 8 (exchange-shell/results/duration.txt)
VCPL, LAST = 2862, 2789         # lr10 with memory and program, 324 cores per FPGA, one seed; slowest FPGA (branch of lr10-program)
OLD_VCPL = 2556                 # lr10 without memory, 324 cores, 6 attempts (compilatore-v4)
EARLY = {ONE: 2571.0, EIGHT: 3242.0}    # its period with early sends: exchange 1378 and 2288, both slower than ours (batches-measure.txt)
# 324 -> 266 cores: VCPL of the old compiler at 266, the worse of two divisions, over the one at 320 (first division: 3074 / 2607 = 1.18) (o8-memorie/RISULTATI-O8.md, lr10-fnxir/RISULTATI-LR10.md)
AT_266 = 3164 / 2607
CORES = (324, 266, 256)
LONGER = (1.024, 1.07)   # the programs have no XRCV yet: how much longer it makes them, as in lr10_vero.py, and the worst case of clock55.py
MODULE_LUT, MODULE_BRAM = 23447, 16.5   # exchange module, Yosys (scambio-pcim/RISULTATI-scambio.md §4)
INSTRUCTIONS, FPGAS, PROGRAM = 4050304, 8, 4096


def growth(cores):
    """how much longer the program gets with fewer cores than 324; under 266 all the work is shared again"""
    return {324: 1, 266: AT_266, 256: AT_266 * 266 / 256}[cores]


def periods(cores, longer):
    g = growth(cores) * longer
    late = {t: max(VCPL * g, LAST * g + L + INSIDE + t) for t in (ONE, EIGHT)}
    early = {t: max(VCPL * g, EARLY[t] * VCPL / OLD_VCPL * g) for t in (ONE, EIGHT)}
    return {'sends at the end, transport of one FPGA': late[ONE], 'sends at the end, transport for 8': late[EIGHT],
            'early sends, transport of one FPGA': early[ONE], 'early sends, transport for 8': early[EIGHT],
            'limit: the exchange costs nothing': VCPL * g}


def times(period, mhz):
    return mhz * 1e6 / period / VERILATOR


def clock_needed(period, goal=GOAL):
    return goal * VERILATOR * period / 1e6


def area(cores, program_and_data_in_uram, queue_in_lut, module):
    """(BRAM tiles, URAMs, LUTs). LUTs: everything grows with the cores, a high limit"""
    common_bram = S['cl_bram'] - S['cores'] * (S['core_ramb36'] + S['core_ramb18'] / 2)
    core_bram, core_uram = S['core_ramb36'] + S['core_ramb18'] / 2, S['core_uram']
    if program_and_data_in_uram:        # left: register file, mailbox, queue of the XSEND
        core_bram, core_uram = S['rf_ramb36'] + 1, 2
    if queue_in_lut:
        core_bram -= .5
    return (cores * core_bram + common_bram + module * MODULE_BRAM, cores * core_uram + S['cl_uram'] - S['cores'] * S['core_uram'],
            S['cl_lut'] * cores / S['cores'] + module * MODULE_LUT)


def most_cores(*how):
    n = 1
    while area(n + 1, *how)[0] <= S['cl_bram_avail'] and area(n + 1, *how)[1] <= S['cl_uram_avail'] and area(n + 1, *how)[2] <= S['cl_lut_avail']:
        n += 1
    return n


def check():
    assert abs(1000 / (4 - S['slack_post_route']) - S['clock_today']) < .05                 # slack and clock say the same
    for part, text in (('lut', 12.28), ('lutram', 6.15), ('ff', 2.70), ('bram', 50.67), ('uram', 8.88)):   # percentages on the screenshot
        assert abs(100 * S[f'cl_{part}'] / S[f'cl_{part}_avail'] - text) < .0051, part
    assert S['m_ramb36'] + S['m_ramb18'] / 2 == S['cl_bram'] and S['cl_dsp'] == S['cores']
    assert S['cores'] * S['core_ramb36'] + 1 == S['m_ramb36']
    assert S['cores'] * S['core_ramb18'] + S['delivery_ramb18'] + S['collection_ramb18'] == S['m_ramb18']
    assert S['cores'] * S['core_uram'] + S['delivery_uram'] + S['collection_uram'] == S['cl_uram']
    assert 2517 + L + INSIDE + 685 == 3909 and 2517 + L + INSIDE + 1595 == 4819             # the formula gives the periods of the compiler log
    old = [round(times(p, 250), 1) for p in (3909, 4819, 2571, 3242)]
    assert old == [6.9, 5.6, 10.5, 8.3], old                                                # clock55.txt
    assert [round(clock_needed(p)) for p in (3909, 4819, 2571, 3242)] == [199, 246, 131, 165]


def main():
    check()
    print('WARNING, 25/12/2026: the times are against Verilator at 9.27 kHz, from a paper. Measured by us it does 19.96: divide the times by 2.15; the MHz must be worked out again, they grow more than that (docs/rtl-fpga/verilator-lr10/RISULTATI-MISURA.md)')
    print(f'clock {CLOCK:.1f} MHz, 64 cores; one chip cycle must last at most {1e6 / GOAL / VERILATOR:.2f} us for {GOAL}x')
    for cores in CORES:
        for longer, (name, p) in ((x, row) for x in LONGER for row in periods(cores, x).items()):
            print(f'speed|{cores}|{longer}|{name}|{p:.0f} cycles|{times(p, CLOCK):.2f}x|{clock_needed(p):.0f} MHz|{100 * (clock_needed(p) / CLOCK - 1):+.0f} %')
    print(f'cores per FPGA that lr10 needs just to hold its program: {-(-INSTRUCTIONS // (FPGAS * PROGRAM))}')
    forms = {'as synthesized': (0, 0, 0), 'with the exchange module': (0, 0, 1), 'E2: program and data in URAM': (1, 0, 1), 'E2 and K1: queue in LUTs': (1, 1, 1)}
    for name, how in forms.items():
        for cores in (64, 256, 266, 324, 331):
            b, u, l = area(cores, *how)
            print(f'area|{name}|{cores}|BRAM {b:.1f} {100 * b / S["cl_bram_avail"]:.0f} %|URAM {u:.0f} {100 * u / S["cl_uram_avail"]:.0f} %|LUT {l:.0f} {100 * l / S["cl_lut_avail"]:.0f} %')
        print(f'most|{name}|{most_cores(*how)}')


if __name__ == '__main__':
    main()
