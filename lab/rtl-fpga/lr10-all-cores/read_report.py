"""How much every core worked: reads the bus file of a run of a --report program on the published chip (run_published.sh).

Usage: python3 -I read_report.py BUS.txt CORES [MINIMUM]
For every core: cycles from its start to its result, instructions finished in them without those of the barrier. Exit 1 if a core is
missing or finishes fewer than MINIMUM (default 0.25) useful instructions per cycle.
"""
import os
import statistics
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'lr10-program'))
from prepare_original import BUS  # noqa: E402

column = {n: i + 1 for i, (n, _wire, _w) in enumerate(BUS)}
cores, minimum = int(sys.argv[2]), float(sys.argv[3]) if len(sys.argv) > 3 else 0.25
sent, first = {}, None
with open(sys.argv[1], encoding='ascii') as h:
    for k, line in enumerate(h):
        x = line.split()
        if x[0] == '0' and x[column['mmio_a_valid']] == '1' and x[column['mmio_a_ready']] == '1':
            first = k if first is None else first
            sent[int(x[column['mmio_a_bits_address']], 16) - 0x60000000] = int(x[column['mmio_a_bits_data']], 16)
values = [sent.get(8 + 8 * i) for i in range(2 * cores)]
if len(sent) == cores + 1 and None not in values[:cores]:              # one word for every core: cycles * 2^32 + instructions
    values = [y for v in values[:cores] for y in (v >> 32, v & 0xffffffff)]
elif len(sent) != 2 * cores + 1:
    values = [None]
if None in values or sent.get(0) != 1:
    sys.exit(f'the report is not whole: {len(sent)} addresses written, final value {sent.get(0)}')
cycles, useful = values[::2], values[1::2]
rate = [u / c for u, c in zip(useful, cycles)]
print(f'{cores} cores, first mmio write at cycle {first}; cycles of a core {min(cycles)}-{max(cycles)}; useful instructions {min(useful)}-{max(useful)}; '
      f'per cycle: lowest {min(rate):.3f} (core {rate.index(min(rate))}), median {statistics.median(rate):.3f}, highest {max(rate):.3f}')
if min(rate) < minimum:
    sys.exit(f'BELOW {minimum}: {sum(r < minimum for r in rate)} cores')
