"""The 4x table again, with what UVM costs when the chip runs in another program. Usage: python3 table4.py MEASURE_CSV RATIO
  MEASURE_CSV  written by measure.sh      RATIO  how much slower the machine of uvm-packets was than this one (clock.sh); used only if above 1
The formula is uvm-packets/uvm_verdict.py, not changed. Today's bench and the logic are the measures of uvm-packets (results/measure.csv), not made again.
UVM, by the rule written before measuring (PIANO.md, section 5): (d), processor time of the whole UVM program; middle = median; worst = highest repetition
with today's bench at its lowest. (a), the work at the stops only, is printed beside. Trips and bytes are the measured ones of this link,
plus one trip for each stop: in the FPGA the cycle with ack = 1 may need a trip of its own.
Two values for Verilator on lr10 without a bench: 107.87 us per cycle (9.27 kHz, from a paper) and 50.10 (19.96 kHz, measured on a server with 64 cores:
docs/rtl-fpga/verilator-lr10/RISULTATI-MISURA.md, 25/12/2026). Engine: 5.5 is the goal; 2.8 and 3.37 the
high ends of the estimates of the same sheet at 210 and 250 MHz; 4.8 the high end of the newer one at 250 MHz (docs/rtl-fpga/lavori-lanciabili/STRADA-5.5x-25-12.md); 3 as in uvm-packets.
The estimates are against 19.96 kHz and are not printed against 9.27.
"""
import csv
import importlib.util
import os
import re
import statistics as st
import sys

UP = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'uvm-packets')
OPS_LR10, READ, WRITE, GOAL, EVEN = 2416819, 1600.0, 1900.0, 4.0, 2.45       # as in uvm-packets/analyze.py
CHIPS = (('9.27 kHz', 107.87), ('19.96 kHz', 1000 / 19.96))
ENGINES = (2.8, 3.0, 3.37, 4.8, 5.5)                                       # times Verilator without a bench, each time against the same value of Verilator


spec = importlib.util.spec_from_file_location('uvm_verdict', f'{UP}/uvm_verdict.py')
keep, sys.argv = sys.argv, ['uvm_verdict.py']
v = importlib.util.module_from_spec(spec)
try:
    spec.loader.exec_module(v)              # runs its own checks
except SystemExit as e:
    assert not e.code, 'uvm_verdict.py fails its checks'
sys.argv = keep


def main(path, ratio):
    ratio = max(1.0, float(ratio))
    ops = {int(m[1]): int(m[2]) for m in re.finditer(r'^tiles (\d+): (\d+) operations', open(f'{UP}/results/convert.txt').read(), re.M)}
    old = {}
    for r in csv.DictReader(open(f'{UP}/results/measure.csv')):
        old.setdefault(int(r['agents']), {}).setdefault(r['rep'], {})[r['bench']] = r
    mine = {}
    for r in csv.DictReader(open(path)):
        mine.setdefault(int(r['agents']), []).append({k: float(x) for k, x in r.items()})
    print(f'UVM times multiplied by {ratio:.3f}')
    for n, rows in sorted(mine.items()):
        R = [r for r in old[n].values() if len(r) == 8]
        per = lambda x: float(x['ns']) / float(x['cycles']) / 1e3
        today, fixed = ([per(r[k]) - per(r['baseS']) for r in R] for k in ('today', 'fixed'))
        logic = max(0, st.median([per(r['logic']) - float(r['logic']['host_ns']) / float(r['logic']['all_cycles']) / 1e3 - per(r['base']) for r in R]))
        bench = min(st.median(today), st.median(fixed)), max(0, min(today + fixed))
        x = rows[0]
        trips, travel = (x['trips'] + x['stops']) / x['cycles'], x['up'] / x['cycles'] / READ + x['down'] / x['cycles'] / WRITE
        growth = 1 + ops[max(0, n - 2)] / OPS_LR10
        print(f"\n{n} agents, {len(rows)} repetitions, {x['cycles']:.0f} cycles, one stop every {x['cycles'] / x['stops']:.0f}, {x['trips'] / x['stops']:.2f} trips a stop (one more in the calculation), "
              f"bytes per cycle up {x['up'] / x['cycles']:.2f} down {x['down'] / x['cycles']:.2f}, load {min(r['load'] for r in rows)}-{max(r['load'] for r in rows)}")
        for name, key in (('(d) processor time', 'cpu_ns'), ('(a) work at the stops', 'work_ns')):
            u = [r[key] / r['cycles'] / 1e3 * ratio for r in rows]
            print(f'  {name}: {st.median(u):.3f} [{min(u):.3f} - {max(u):.3f}] us per cycle')
            for label, chip in CHIPS:
                for k in ENGINES if chip < 100 else ENGINES[-1:]:
                    mid, bad = (v.span(b, logic, w, trips, travel, growth, k, chip) for b, w in ((bench[0], st.median(u)), (bench[1], max(u))))
                    say, even = ('yes' if mid[0] >= g and bad[0] >= g else 'no' if mid[1] < g else 'open' for g in (GOAL, EVEN))
                    print(f'    Verilator {label}, engine {k}x: middle {mid[0]:.2f}-{mid[1]:.2f}, worst {bad[0]:.2f}-{bad[1]:.2f}; at least {GOAL:.0f}x: {say}, {EVEN}x: {even}')
        for label, chip in CHIPS:               # the most UVM can cost with the low number still at 4
            lo, hi = 0.0, 200.0
            for _ in range(50):
                m = (lo + hi) / 2
                good = v.span(bench[0], logic, m, trips, travel, growth, 5.5, chip)[0] >= GOAL
                lo, hi = (m, hi) if good else (lo, m)
            print(f'  Verilator {label}, engine 5.5x: ' + (f'4x holds with UVM up to {lo:.2f} us per cycle' if lo > 0 else 'never 4x, even with UVM at zero'))

            lo, hi, u = 0.1, 1000.0, st.median([r['cpu_ns'] / r['cycles'] / 1e3 * ratio for r in rows])     # the slowest engine with the low number, (d), at 4
            for _ in range(60):
                m = (lo + hi) / 2
                lo, hi = (lo, m) if v.span(bench[0], logic, u, trips, travel, growth, m, chip)[0] >= GOAL else (m, hi)
            print(f'  Verilator {label}: 4x needs an engine of {hi:.2f}x' if hi < 999 else f'  Verilator {label}: 4x with no engine')

main(*sys.argv[1:])
