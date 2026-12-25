"""The 4x table again, with what UVM costs when the chip runs in another program. Usage: python3 table4.py MEASURE_CSV RATIO
  MEASURE_CSV  written by measure.sh      RATIO  how much slower the machine of uvm-packets was than this one (clock.txt); used only if above 1
The formula is uvm-packets/uvm_verdict.py, not changed. Today's bench and the logic are the measures of uvm-packets (results/measure.csv), not made again.
UVM, by the rule written before measuring (PIANO.md, section 5): (d), processor time of the whole UVM program; middle = median; worst = highest repetition
with today's bench at its lowest. (a), the work at the stops only, is printed beside. Trips and bytes are the measured ones of this link.
Two values for Verilator on lr10 without a bench: 107.87 us per cycle (9.27 kHz, from a paper) and 50.25 (19.9 kHz, measured on AWS with 64 cores on 25/12/2026).
"""
import csv
import os
import re
import statistics as st
import subprocess
import sys

UP = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'uvm-packets')
OPS_LR10, READ, WRITE, GOAL = 2416819, 1600.0, 1900.0, 4.0       # as in uvm-packets/analyze.py
CHIPS = (('9.27 kHz', 107.87), ('19.9 kHz', 1000 / 19.9))
ENGINES = (2.8, 3.0, 5.5)                                        # times Verilator without a bench, each time against the same value of Verilator


def verdict(bench, logic, uvm, trips, bytes_us, growth, chip, k):
    r = subprocess.run([sys.executable, f'{UP}/uvm_verdict.py', *map(repr, (bench, logic, uvm, trips, bytes_us, growth, chip))], check=True, capture_output=True, text=True).stdout
    return {m[1]: (float(m[2]), float(m[3])) for m in re.finditer(r'engine ([\d.]+)x: from ([\d.]+)x to ([\d.]+)x', r)}.get(str(k))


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
        trips, travel = x['trips'] / x['cycles'], x['up'] / x['cycles'] / READ + x['down'] / x['cycles'] / WRITE
        growth = 1 + ops[max(0, n - 2)] / OPS_LR10
        print(f"\n{n} agents, {len(rows)} repetitions, {x['cycles']:.0f} cycles, one stop every {x['cycles'] / x['stops']:.0f}, {x['trips'] / x['stops']:.2f} trips a stop, "
              f"bytes per cycle up {x['up'] / x['cycles']:.2f} down {x['down'] / x['cycles']:.2f}, load {min(r['load'] for r in rows)}-{max(r['load'] for r in rows)}")
        for name, key in (('(d) processor time', 'cpu_ns'), ('(a) work at the stops', 'work_ns')):
            u = [r[key] / r['cycles'] / 1e3 * ratio for r in rows]
            print(f'  {name}: {st.median(u):.3f} [{min(u):.3f} - {max(u):.3f}] us per cycle')
            for label, chip in CHIPS:
                for k in ENGINES:
                    if k == 2.8:                # uvm_verdict.py prints 3 and 5.5 only: the time of the chip on the engine is chip / k, so 2.8 is asked with the formula itself
                        f = lambda b, v: ((chip + min(b, v)) / (chip / k * growth * 1.15 + v + trips * 10 + travel), (chip + min(b, logic + v)) / (chip / k + v + trips * 10 + travel))
                        mid, bad = f(bench[0], st.median(u)), f(bench[1], max(u))
                    else:
                        mid, bad = (verdict(b, logic, v, trips, travel, growth, chip, k) for b, v in ((bench[0], st.median(u)), (bench[1], max(u))))
                    say = 'yes' if mid[0] >= GOAL and bad[0] >= GOAL else 'no' if mid[1] < GOAL else 'open'
                    print(f'    Verilator {label}, engine {k}x: middle {mid[0]:.2f}-{mid[1]:.2f}, worst {bad[0]:.2f}-{bad[1]:.2f}; at least {GOAL:.0f}x: {say}')
        for label, chip in CHIPS:               # the most UVM can cost with the low number still at 4
            lo, hi = 0.0, 200.0
            for _ in range(50):
                m = (lo + hi) / 2
                good = (chip + min(bench[0], m)) / (chip / 5.5 * growth * 1.15 + m + trips * 10 + travel) >= GOAL
                lo, hi = (m, hi) if good else (lo, m)
            print(f'  Verilator {label}, engine 5.5x: 4x holds with UVM up to {lo:.2f} us per cycle')


main(*sys.argv[1:])
