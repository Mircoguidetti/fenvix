"""K0: the sums from the file measures.csv of k0.py measure. Means: they are the official numbers. analysis.awk redoes them
with the medians.

Usage: python3 -I analysis.py measures.csv
It stops if a variant does not have all its runs or if the time taken inside the test is not within 5% of the process time.
"""
import csv
import sys

CYCLES = 621533
T_VER, T_OURS = 1e6 / 9270, 1e6 / 27800  # lab/rtl-fpga/testbench-clienti/velocita.py: lr10, REPORTED and ESTIMATED

times, insides = {}, {}
for r in csv.DictReader(open(sys.argv[1])):
    times.setdefault(r['variant'], []).append(float(r['seconds']))
    if r['inside']:
        insides.setdefault(r['variant'], []).append(float(r['inside']))


RUNS = {'rtl-bench_ts0': 3, 'shell-base': 3, 'shell-bench': 3, 'shell-clock_only': 3, 'rtl-plain': 5, 'rtl-base': 5,
        'rtl-bench': 5, 'rtl-falling': 5, 'rtl-clock_only': 5, 'rtl-empty': 5, 'pure': 5}
if {v: len(t) for v, t in times.items()} != RUNS:
    sys.exit('incomplete series: ' + ', '.join(f'{v} {len(times.get(v, []))}/{n}' for v, n in RUNS.items()))


def mean(x):
    return sum(x) / len(x)


def us(seconds):
    return seconds / CYCLES * 1e6


def sums(t):
    """Extra seconds of every item, given the seconds of every variant."""
    startup, base = t['rtl-empty'], t['rtl-base']
    c = {
        'cocotb, bench (mode 1)': t['rtl-bench'] - startup - base,
        'cocotb, bench_falling': t['rtl-falling'] - startup - base,
        'cocotb, bench, variable at 0': t['rtl-bench_ts0'] - startup - base,
        'cocotb, clock only': t['rtl-clock_only'] - startup,
        'our Python alone': t['pure'],
        'mode 1 minus our Python': t['rtl-bench'] - startup - base - t['pure'],
        'cocotb before the shell (mode 2)': t['shell-bench'] - startup - t['shell-base'],
        'options --vpi --public-flat-rw': base - t['rtl-plain'],
        'clock only, extra with the shell': (t['shell-clock_only'] - t['shell-base']) - (t['rtl-clock_only'] - base),
    }
    c['mode 2 minus mode 1'] = c['cocotb before the shell (mode 2)'] - c['cocotb, bench (mode 1)']
    return c


m = {v: mean(t) for v, t in times.items()}
print('Runs (seconds): mean, minimum, maximum, spread')
for v, t in times.items():
    print(f'  {v:15s} {len(t)} runs  {m[v]:8.3f}  {min(t):8.3f}  {max(t):8.3f}  {max(t) / min(t) - 1:5.1%}')

startup = m['rtl-empty']
# every item is computed inside every repetition, then the mean is taken: minimum and maximum say how much the number moves.
# An item that uses a variant with 3 runs looks only at those 3 repetitions
each = {}
for r in range(max(map(len, times.values()))):
    for n, s in sums({v: t[r] if r < len(t) else float('nan') for v, t in times.items()}).items():
        if s == s:
            each.setdefault(n, []).append(us(s))
print('Cost per cycle (us): mean, and from how much to how much in the single repetitions')
for n, x in each.items():
    noise = '' if min(x) > 0 or max(x) < 0 else ': the sign changes, it cannot be told from noise'
    print(f'  {n:35s} {mean(x):7.2f}   from {min(x):.2f} to {max(x):.2f} ({len(x)}){noise}')

print('Time from inside the test against time of the process minus startup')
for v in ('rtl-bench', 'rtl-falling', 'rtl-bench_ts0', 'rtl-clock_only', 'shell-bench', 'shell-clock_only'):
    spread = mean(insides[v]) / (m[v] - startup) - 1
    print(f'  {v:15s} {spread:+.1%}')
    if abs(spread) > 0.05:
        sys.exit(f'{v}: the two clocks do not agree')

print('lr10 (ESTIMATED): speed against the best multithreaded Verilator, host-FPGA round trip 0 / 2 / 10 us')
rows = [(n, mean(each[n])) for n in ('cocotb, clock only', 'cocotb, bench_falling', 'cocotb, bench (mode 1)',
                                     'cocotb, bench, variable at 0')]
for n, b in rows:
    print(f'  {n:35s} ' + ' / '.join(f'{(T_VER + b) / (T_OURS + b + rt):.2f}' for rt in (0, 2, 10)))
