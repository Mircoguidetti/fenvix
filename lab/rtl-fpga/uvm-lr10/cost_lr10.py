"""The 4x with the packets of UVM, from the true cycles of lr10 with the logic inside. The formula of uvm-light-stops/light4.py, where the time of a cycle of the chip is
cycles / clock and not V / 5.5 * (1 + operations of the logic) * 1.15.

    python3 -I cost_lr10.py --limits                 the longest cycle that still gives 4x, for each number of agents
    python3 -I cost_lr10.py --control                with the made-up time of light4.py: its numbers again
    python3 -I cost_lr10.py CYCLES_CSV               cycles.csv of this folder (agents,kind,seed,cycles): how many times Verilator, with the median of the seeds

old: UVM as in uvm-ring-sum, the cost that the rule of CONTROLLO-26-12-sera-uvm.md uses; new: the lighter reader of uvm-light-stops.
middle: medians; worst: the highest cost of UVM with the lowest cost of today's bench.
"""
import collections
import csv
import os
import re
import statistics as st
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
LAB = os.path.join(HERE, '..')
OPS, V, RATIO, CLOCKS = 2416819, 1000 / 19.96, 1.768, (229.9, 250)


def rows(*path):
    with open(os.path.join(LAB, *path)) as h:
        return list(csv.DictReader(h))


def per(r):
    return float(r['cpu_ns']) / float(r['cycles']) / 1e3


def pairs(table, key, n):
    out = collections.defaultdict(dict)
    for r in table:
        if int(r['agents']) == n:
            out[int(r['rep'])][r[key]] = r
    return [out[k] for k in sorted(out)]


def costs(n):
    """{(case, reader): (B of Verilator with its own bench, L logic in Verilator, UVM on Verilator's side, UVM on ours)}, us per cycle; and the road"""
    sums = pairs(rows('uvm-ring-sum/results/pair.csv'), 'ringsum', n)
    light = pairs(rows('uvm-light-stops/results/light.csv'), 'reader', n)
    gain = [per(x['new']) / per(x['old']) for x in light]
    was = [per(r) for r in rows('uvm-attach/results/measure.csv') if int(r['agents']) == n]
    faster = max(1, st.median(was) / st.median(per(x['0']) for x in sums))
    more = [(per(x['1']) - per(x['0'])) * RATIO * faster for x in sums]
    bench = pairs(rows('uvm-packets/results/measure.csv'), 'bench', n)
    spent = lambda x, k: float(x[k]['ns']) / float(x[k]['cycles']) / 1e3
    host = lambda x, k: float(x[k]['host_ns'] or 0) / float(x[k]['all_cycles'] or 1) / 1e3
    today, fixed = ([spent(x, k) - spent(x, 'baseS') for x in bench] for k in ('today', 'fixed'))
    logic = max(0, st.median(spent(x, 'logic') - host(x, 'logic') - spent(x, 'base') for x in bench))
    a = light[0]['new']
    road = ((int(a['trips']) + int(a['stops'])) * 10 + int(a['up']) / 1600 + int(a['down']) / 1900) / int(a['cycles'])
    middle = min(st.median(today), st.median(fixed)), st.median(was) * RATIO, st.median(more), st.median(gain)
    worst = max(0, min(today + fixed)), max(was) * RATIO, max(0, max(more)), max(gain)
    return {(case, name): (b, logic, u * x, (u + d) * x) for case, (b, u, d, g) in (('middle', middle), ('worst', worst)) for name, x in (('old', 1), ('new', g))}, road


def times(cost, road, cycle):
    """how many times Verilator, low and high: a cycle of the chip in the engine takes `cycle` us"""
    b, logic, theirs, ours = cost
    return tuple((V + min(b, x)) / (cycle + ours + road) for x in (theirs, logic + theirs))


def longest(cost, road, aim=4):
    b, _logic, theirs, ours = cost
    return (V + min(b, theirs)) / aim - ours - road


def slower(n):
    ops = {int(m[1]): int(m[2]) for m in re.finditer(r'^tiles (\d+): (\d+) operations', open(os.path.join(LAB, 'uvm-ring-sum/results/convert.txt')).read(), re.M)}
    return (1 + ops[max(0, n - 2)] / OPS) * 1.15


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    if sys.argv[1] in ('--limits', '--control'):
        for n in (1, 8, 22):
            table, road = costs(n)
            for (case, name), c in sorted(table.items()):
                if sys.argv[1] == '--control':
                    made_up = V / 5.5 * slower(n)
                    # the high number of light4.py leaves the logic out of the engine: here only the low one is the same thing
                    print(f'{n} agents {case} {name}: {times(c, road, made_up)[0]:.3f} needs {V * slower(n) / longest(c, road):.3f}x')
                else:
                    t = longest(c, road)
                    print(f'{n} agents {case} {name}: a cycle of at most {t:.3f} us, ' + ', '.join(f'{int(t * m)} cycles at {m} MHz' for m in CLOCKS))
        return
    seen = collections.defaultdict(dict)
    with open(sys.argv[1]) as h:
        for r in csv.DictReader(h):
            if r['state'] != ('trim' if int(r['agents']) else 'dead'):      # without agents there is no packet logic to keep: the two are the same chip
                continue
            x = seen[int(r['agents']), r['kind']]
            if int(r['seed']) in x:
                sys.exit(f'two rows for {r["agents"]} agents, {r["kind"]}, seed {r["seed"]}: one file for each exchange and each partition')
            x[int(r['seed'])] = int(r['cycles'])
    for (n, kind), x in sorted(seen.items()):
        if len(x) != 3:
            print(f'{n} agents {kind}: only {len(x)} seeds, no median')
            continue
        cycles, plain = st.median(x.values()), seen.get((0, kind), {})
        slow = f', {100 * (cycles / st.median(plain.values()) - 1):+.1f}% on 0 agents' if len(plain) == 3 else ''
        print(f'{n} agents {kind}: median {cycles} of {sorted(x.values())}{slow}')
        if not n:
            continue
        table, road = costs(n)
        for (case, name), c in sorted(table.items()):
            line = '; '.join('{} MHz {:.3f}-{:.3f}'.format(m, *times(c, road, cycles / m)) for m in CLOCKS)
            print(f'  {case} {name}: {line}; 4x from {cycles / longest(c, road):.1f} MHz')


main()
