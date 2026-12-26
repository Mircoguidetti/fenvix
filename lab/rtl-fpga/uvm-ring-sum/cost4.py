"""The 4x of uvm-attach again, with the sums of the rings. Usage: python3 -I cost4.py PAIR_CSV CONVERT_TXT RATIO
  PAIR_CSV measure_pair.sh     CONVERT_TXT rtl/convert.sh (operations of the logic with the sums)     RATIO as in uvm-attach/table4.py (1.768)
Rule written before measuring (PIANO.md, section 4): the cost of UVM is the one measured in uvm-attach (results/measure.csv, processor time); to it we add what the sums cost here,
repetition by repetition, on minus off. Middle: medians. Worst: highest UVM, highest difference, lowest bench. If this machine is faster than the one of uvm-attach, the
difference is multiplied by the ratio of the times without sums. Only we pay for the sums: Verilator with the packets has no link to protect, so the difference is not in its time.
Verilator on lr10 19.96 kHz; bench, logic and formula as in uvm-attach. A negative difference counts as it is in the middle, and as 0 when it would help us in the worst case."""
import csv
import os
import re
import statistics as st
import sys

LAB = os.environ.get('BASE') or os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
OPS, V = 2416819, 1000 / 19.96


def rows(path):
    with open(path) as h:
        return list(csv.DictReader(h))


def operations(path):
    return {int(m[1]): int(m[2]) for m in re.finditer(r'^tiles (\d+): (\d+) operations', open(path).read(), re.M)}


pair, ratio = rows(sys.argv[1]), float(sys.argv[3])
new, old = operations(sys.argv[2]), operations(f'{LAB}/uvm-packets/results/convert.txt')
attach, bench = rows(f'{LAB}/uvm-attach/results/measure.csv'), rows(f'{LAB}/uvm-packets/results/measure.csv')
per = lambda r, k: float(r[k]) / float(r['cycles']) / 1e3
for n in sorted({int(r['agents']) for r in pair}):
    mine = {(r['rep'], r['ringsum']): r for r in pair if int(r['agents']) == n}
    on, off = ([mine[k] for k in sorted(mine) if k[1] == s] for s in '10')
    was = [per(r, 'cpu_ns') for r in attach if int(r['agents']) == n]
    faster = max(1, st.median(was) / st.median(per(r, 'cpu_ns') for r in off))
    more = [(per(a, 'cpu_ns') - per(b, 'cpu_ns')) * ratio * faster for a, b in zip(on, off, strict=True)]
    reps = {}
    for r in bench:
        if int(r['agents']) == n:
            reps.setdefault(r['rep'], {})[r['bench']] = float(r['ns']) / float(r['cycles']) / 1e3, float(r['host_ns'] or 0) / float(r['all_cycles'] or 1) / 1e3
    today, fixed = ([x[k][0] - x['baseS'][0] for x in reps.values()] for k in ('today', 'fixed'))
    logic = max(0, st.median(x['logic'][0] - x['logic'][1] - x['base'][0] for x in reps.values()))
    a, b, tiles = on[0], off[0], max(0, n - 2)
    print(f"\n{n} agents, {len(on)} repetitions | operations {old[tiles]} -> {new[tiles]}, {new[tiles] - old[tiles]} more, {100 * (new[tiles] - old[tiles]) / OPS:.2f}% of lr10"
          f" | bytes read at a stop {int(b['up']) / int(b['stops']):.0f} -> {int(a['up']) / int(a['stops']):.0f}, written {int(b['down']) / int(b['stops']):.0f} -> {int(a['down']) / int(a['stops']):.0f}"
          f" | records {a['summed']}, sums compared {a['compared']}")
    print(f"  UVM here, us per cycle: without {st.median(per(r, 'cpu_ns') for r in off):.3f}, with {st.median(per(r, 'cpu_ns') for r in on):.3f}; work at the stops {st.median(per(r, 'work_ns') for r in off):.3f}, "
          f"{st.median(per(r, 'work_ns') for r in on):.3f} | in the calculation {st.median(more):+.3f} [{min(more):+.3f} {max(more):+.3f}] (this machine {faster:.2f} times faster than the one of uvm-attach)")
    for name, u, d, B in (('middle', st.median(was) * ratio, st.median(more), min(st.median(today), st.median(fixed))), ('worst', max(was) * ratio, max(0, max(more)), max(0, min(today + fixed)))):
        out = []
        for r, ops, extra in ((b, old[tiles], 0), (a, new[tiles], d)):
            road = ((int(r['trips']) + int(r['stops'])) * 10 + int(r['up']) / 1600 + int(r['down']) / 1900) / int(r['cycles'])
            slow = (1 + ops / OPS) * 1.15
            low, high = (V + min(B, u)) / (V / 5.5 * slow + u + extra + road), (V + min(B, logic + u)) / (V / 5.5 + u + extra + road)
            need, room = V * slow / ((V + min(B, u)) / 4 - u - extra - road), (V + min(B, u)) / 4 - V / 5.5 * slow - u - extra - road
            out.append(f'{low:.3f}-{high:.3f}, needs {need:.3f}x, room {room:.3f} us')
        print(f'  {name}: engine 5.5x without the sums {out[0]} | with {out[1]}')
