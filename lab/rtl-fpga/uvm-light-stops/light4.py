"""The 4x of uvm-ring-sum with the lighter reader. Usage: python3 -I light4.py PAIR_CSV LIGHT_CSV CONVERT_TXT RATIO
  PAIR_CSV, CONVERT_TXT  uvm-ring-sum/results/pair.csv, convert.txt     LIGHT_CSV  measure_light.sh     RATIO  1.768, as in uvm-ring-sum
Rule written before measuring (PIANO.md, section 4): the cost of UVM is the one of uvm-ring-sum (uvm-attach plus what the sums cost), times new / old measured here pair by pair.
Middle: median of the ratios. Worst: the highest ratio. The new cost is used on Verilator's side too, where it counts against us. Everything else as in uvm-ring-sum/cost4.py."""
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


pair, light, ratio = rows(sys.argv[1]), rows(sys.argv[2]), float(sys.argv[4])
ops = {int(m[1]): int(m[2]) for m in re.finditer(r'^tiles (\d+): (\d+) operations', open(sys.argv[3]).read(), re.M)}
attach, bench = rows(f'{LAB}/uvm-attach/results/measure.csv'), rows(f'{LAB}/uvm-packets/results/measure.csv')
per = lambda r, k='cpu_ns': float(r[k]) / float(r['cycles']) / 1e3
for n in sorted({int(r['agents']) for r in light}):
    of = lambda table, key: {(r['rep'], r[key]): r for r in table if int(r['agents']) == n}
    sums, two = of(pair, 'ringsum'), of(light, 'reader')
    reps = sorted({k[0] for k in two}, key=int)
    gain = [per(two[k, 'new']) / per(two[k, 'old']) for k in reps]
    was = [per(r) for r in attach if int(r['agents']) == n]
    off = [per(r) for k, r in sums.items() if k[1] == '0']
    faster = max(1, st.median(was) / st.median(off))
    more = [(per(sums[k, '1']) - per(sums[k, '0'])) * ratio * faster for k in sorted({k[0] for k in sums})]
    was_bench = {}
    for r in bench:
        if int(r['agents']) == n:
            was_bench.setdefault(r['rep'], {})[r['bench']] = float(r['ns']) / float(r['cycles']) / 1e3, float(r['host_ns'] or 0) / float(r['all_cycles'] or 1) / 1e3
    today, fixed = ([x[k][0] - x['baseS'][0] for x in was_bench.values()] for k in ('today', 'fixed'))
    logic = max(0, st.median(x['logic'][0] - x['logic'][1] - x['base'][0] for x in was_bench.values()))
    a = next(r for k, r in two.items() if k[1] == 'new')
    road = ((int(a['trips']) + int(a['stops'])) * 10 + int(a['up']) / 1600 + int(a['down']) / 1900) / int(a['cycles'])
    slow = (1 + ops[max(0, n - 2)] / OPS) * 1.15
    print(f"\n{n} agents, {len(gain)} pairs | UVM here, us per cycle: old {st.median(per(two[k, 'old']) for k in reps):.3f}, new {st.median(per(two[k, 'new']) for k in reps):.3f}; new / old, pair by pair: "
          f"median {st.median(gain):.3f} [{min(gain):.3f} {max(gain):.3f}], gain {100 * (1 - st.median(gain)):.1f}%")
    for name, u, d, B, g in (('middle', st.median(was) * ratio, st.median(more), min(st.median(today), st.median(fixed)), st.median(gain)),
                             ('worst', max(was) * ratio, max(0, max(more)), max(0, min(today + fixed)), max(gain))):
        out = []
        for x in (1, g):
            # without a gain, the formula of cost4.py: what the sums cost is ours only, Verilator with the packets has no link to protect
            mine, theirs = (u + d) * x, u * x
            low, high = (V + min(B, theirs)) / (V / 5.5 * slow + mine + road), (V + min(B, logic + theirs)) / (V / 5.5 + mine + road)
            need, room = V * slow / ((V + min(B, theirs)) / 4 - mine - road), (V + min(B, theirs)) / 4 - V / 5.5 * slow - mine - road
            out.append(f'{low:.3f}-{high:.3f}, needs {need:.3f}x, room {room:.3f} us')
        print(f'  {name}: engine 5.5x, reader of uvm-ring-sum {out[0]} | lighter {out[1]}')
