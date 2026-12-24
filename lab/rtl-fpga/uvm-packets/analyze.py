"""The numbers of checks 2, 5, 6 and 7 from measure.sh and convert.sh. Usage:
python3 -I analyze.py MEASURE_CSV CONVERT_TXT MEASURE_UVM_CSV
Rules written in docs/rtl-fpga/uvm-packets/PIANO.md, section 5, before the measurement. Microseconds for each cycle of the chip:
  cost    bench on the CPU = run with the bench - run of the replay alone, same recording
  L       logic run - its work at the stops - replay alone
  U (a)   clock around everything the host does at the stops (reading the rings, UVM, writing the tables)
  U (b)   packets run - (logic run - its work at the stops); it also holds what Verilator pays, cycle by cycle, for having UVM beside the chip
  U alone the program with UVM and nothing else, fed with the recorded packets (measure_uvm.sh). Added after the plan, when (b) turned out
          to hold mostly 'aside' and noise; it is shown beside the rule of the plan, not in its place
  aside   the same program with UVM, not started, against logic: what Verilator pays every cycle for having UVM in the program; it is in
          U (b), and it would not be there with the chip in the FPGA. Only to understand (b), the verdict does not use it
  noise   logic run against the same program run again (logicB)
Middle: U = higher of the two medians. Worst: today's bench = its lowest repetition; U = higher of the largest (a) and of the median of (b)
plus the 95th percentile of the difference between the medians of two groups of 10 runs of one program (bootstrap on logic and logicB)."""
import csv
import importlib.util
import os
import random
import re
import statistics as st
import sys

LAUNCH = 4.0                                # against the best Verilator, bench included: chosen by Mirco on 24/12 after the measurement; 2.45 is only break-even
ENGINES = (3.0, 5.5, 7.8, 10.5)             # 7.8 and 10.5: estimates of today for the engine, docs/rtl-fpga/obiettivo-uvm/COSTO-CLIENTE.md, section 5
OPS_LR10 = 2416819                          # lr10-program/results/lr10-compile.txt at 2ea5d561
READ, WRITE = 1600.0, 1900.0                # bytes in a microsecond, estimated in docs/rtl-fpga/contratti/CL.md
spec = importlib.util.spec_from_file_location('uvm_verdict', os.path.join(os.path.dirname(os.path.abspath(__file__)), 'uvm_verdict.py'))
sys_argv, sys.argv = sys.argv, ['uvm_verdict.py']
v = importlib.util.module_from_spec(spec)
try:
    spec.loader.exec_module(v)              # runs its own checks
except SystemExit as e:
    assert not e.code, 'uvm_verdict.py fails its checks'
sys.argv = sys_argv


def main(path, conv, alone_csv):
    ops = {int(m[1]): int(m[2]) for m in re.finditer(r'^tiles (\d+): (\d+) operations', open(conv).read(), re.M)}
    runs = {}
    for r in csv.DictReader(open(path)):
        runs.setdefault(int(r['agents']), {}).setdefault(int(r['rep']), {})[r['bench']] = {k: float(r[k]) for k in r if r[k] and k not in ('bench', 'recording')}
    alone = {}
    for r in csv.DictReader(open(alone_csv)):
        alone.setdefault(int(r['agents']), []).append(float(r['host_ns']) / float(r['cycles']) / 1e3)
    per = lambda x: x['ns'] / x['cycles'] / 1e3
    host = lambda x: x['host_ns'] / x['all_cycles'] / 1e3
    med = st.median
    rnd = random.Random(1)
    print('Times in us per cycle of the chip: median [lowest - highest]')
    final, launch = [], []
    for n in sorted(runs):
        R = [r for _, r in sorted(runs[n].items()) if len(r) == 8]
        c = {'today': [per(r['today']) - per(r['baseS']) for r in R], 'fixed': [per(r['fixed']) - per(r['baseS']) for r in R],
             'L': [per(r['logic']) - host(r['logic']) - per(r['base']) for r in R],
             'Ua': [host(r['packets']) for r in R],
             'Ub': [per(r['packets']) - per(r['logic']) + host(r['logic']) for r in R],
             'alone': alone[n], 'aside': [per(r['idle']) - host(r['idle']) - per(r['logic']) + host(r['logic']) for r in R],
             'null': [per(r['logicB']) - per(r['logic']) for r in R],
             'replay': [per(r['base']) for r in R], 'load': [x['load'] for r in R for x in r.values()]}
        pool = [per(r[k]) for r in R for k in ('logic', 'logicB')]
        diff = sorted(abs(med(rnd.choices(pool, k=10)) - med(rnd.choices(pool, k=10))) for _ in range(4000))
        p95 = diff[int(.95 * len(diff))]
        p = R[0]['packets']
        cyc = p['all_cycles']
        stops, reads = p['stops'] / cyc, p['ring_reads'] / cyc
        travel = p['bytes_up'] / cyc / READ + p['bytes_down'] / cyc / WRITE
        growth = 1 + ops[max(0, n - 2)] / OPS_LR10
        print(f'\n{n} agents, {len(R)} repetitions, load of the machine {min(c["load"]):.1f} - {max(c["load"]):.1f}'
              + (' TOO HIGH: SOMETHING ELSE WAS RUNNING' if max(c['load']) > 1.5 else ''))
        for k in ('replay', 'today', 'fixed', 'L', 'Ua', 'Ub', 'alone', 'aside', 'null'):
            print(f'  {k:7} {med(c[k]):8.3f} [{min(c[k]):.3f} - {max(c[k]):.3f}]')
        print(f'  noise p95 {p95:.3f}; operations {p["records"] / cyc:.4f} per cycle; one stop every {cyc / p["stops"]:.0f} cycles; '
              f'ring reads {reads / stops:.1f} a stop; bytes per cycle up {p["bytes_up"] / cyc:.2f} down {p["bytes_down"] / cyc:.2f}; logic {ops[max(0, n - 2)]} operations, +{100 * (growth - 1):.2f} %')
        bench = [min(med(c['today']), med(c['fixed'])), min(min(c['today']), min(c['fixed']))]
        cases = {'rule of the plan': (max(med(c['Ua']), med(c['Ub'])), max(max(c['Ua']), med(c['Ub']) + p95)), 'only (a)': (med(c['Ua']), max(c['Ua'])), 'UVM alone': (med(alone[n]), max(alone[n]))}
        L = max(0, med(c['L']))
        for label, u in cases.items():
            for e in ENGINES:
                launch.append((label, e, n, v.span(bench[0], L, max(0, u[0]), stops, travel, growth, e), v.span(max(0, bench[1]), L, max(0, u[1]), stops, travel, growth, e)))
        for e in ENGINES:                   # how heavy the UVM side can be: the largest U whose low number is still 4
            lo, hi = 0.0, bench[0]
            for _ in range(60):
                x = (lo + hi) / 2
                lo, hi = (x, hi) if v.span(bench[0], L, x, stops, travel, growth, e)[0] >= LAUNCH else (lo, x)
            launch.append(('room', e, n, lo, None))
        for label, u in cases.items():
            for way, trips in (('grouped reads', stops), ('one trip for each ring', reads)):
                line = []
                for e in (3.0, 5.5):
                    mid = v.span(bench[0], max(0, med(c['L'])), max(0, u[0]), trips, travel, growth, e)
                    bad = v.span(max(0, bench[1]), max(0, med(c['L'])), max(0, u[1]), trips, travel, growth, e)
                    a, b = v.verdict(*mid), v.verdict(*bad)
                    line.append(f'engine {e}x: middle {mid[0]:.2f}-{mid[1]:.2f} {a}, worst {bad[0]:.2f}-{bad[1]:.2f} {b}')
                    final.append((label, way, e, n, a == b == 'yes', mid, bad))
                print(f'  {label:17} {way:23} ' + ' | '.join(line))
    print('\nAt least 2.45x, middle and worst values both:')
    for key in dict.fromkeys(f[:3] for f in final):
        yes = [f[3] for f in final if f[:3] == key and f[4]]
        print(f'  {key[0]:17} {key[1]:23} engine {key[2]}x: {"agents " + ", ".join(map(str, yes)) if yes else "never"}')
    say = lambda x: 'yes' if x[0] >= LAUNCH else 'no' if x[1] < LAUNCH else 'open'
    print(f'\nAt least {LAUNCH}x (grouped reads):')
    for label, e, n, mid, bad in sorted((x for x in launch if x[0] != 'room'), key=lambda x: (x[1], x[0], x[2])):
        print(f'  engine {e:4}x {label:17} {n:2} agents: middle {mid[0]:.2f}-{mid[1]:.2f} {say(mid)}, worst {bad[0]:.2f}-{bad[1]:.2f} {say(bad)}')
    for _, e, n, u, _ in sorted((x for x in launch if x[0] == 'room'), key=lambda x: (x[1], x[2])):
        print(f'  engine {e:4}x {n:2} agents: {LAUNCH}x holds with UVM up to {u:.2f} us per cycle' if u > 0 else f'  engine {e:4}x {n:2} agents: {LAUNCH}x never, even with UVM at zero')


main(*sys.argv[1:])
