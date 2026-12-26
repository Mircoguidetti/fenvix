#!/usr/bin/env python3
"""For .github/workflows/small-cl-faults.yml: from run_on_github.txt, `parts=[...]`, the arguments of shaped.py for each machine.
A line `stuck 24` or `circuit_faults 100` is a whole test in so many parts; `circuit_faults 100: 3 7 20-25` only those parts of it."""
import json
import os
import re

out = []
for line in open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'run_on_github.txt'), encoding='utf-8'):
    line = line.split('#')[0].strip()
    if not line:
        continue
    what, n, some = re.fullmatch(r'(stuck|circuit_faults) (\d+)(?:: ([\d -]+))?', line).groups()
    chosen = [i for x in some.split() for i in range(int(x.split('-')[0]), int(x.split('-')[-1]) + 1)] if some else range(int(n))
    assert all(i < int(n) for i in chosen), line
    out += [f'{what} --processes {4 if what == "stuck" else 1} --part {i}/{n}' for i in chosen]
assert 0 < len(out) <= 256 and len(set(out)) == len(out), len(out)              # 256: the most jobs of a matrix
print('parts=' + json.dumps(out))
