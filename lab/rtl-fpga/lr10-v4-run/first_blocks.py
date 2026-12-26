"""The first cycles of a run that has not ended against expected.txt of lr10-all-cores: every whole block of 10,000 cycles.

    python3 -I first_blocks.py TRACE EXPECTED
"""
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'lr10-all-cores'))
import hashlib  # noqa: E402

from bus_fingerprint import BLOCK, BUS, OUTPUTS  # noqa: E402

with open(sys.argv[2], encoding='ascii') as f:
    right = [x.split() for x in f if x.startswith('block ')]
block, n, last, good = hashlib.sha256(), 0, None, 0
with open(sys.argv[1], encoding='ascii') as f:
    if f.readline().split() != ['cycle', 'reset'] + [n for n, _w in OUTPUTS]:
        sys.exit('not the outputs of FnxTop')
    for line in f:
        x = line.split()
        values = (' '.join(f'{int(v, 16):x}' for v in x[2:2 + len(BUS)]) + '\n').encode()
        if x[1] == '1':
            last = values
            continue
        for text in ([last, values] if n == 0 else [values]):               # as there, cycle 0 is the last one of reset
            block.update(text)
            n += 1
            if n % BLOCK == 0:
                if block.hexdigest() != right[good][2]:
                    sys.exit(f'DIFFERENT: block {right[good][1]}')
                good, block = good + 1, hashlib.sha256()
if not good:
    sys.exit(f'only {n} cycles after the reset: no whole block to compare')
print(f'EQUAL at every cycle: the first {good * BLOCK} of {n} cycles after the reset')
