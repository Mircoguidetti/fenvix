"""The marks of a run of `run_v4`, in a form that two machines can compare: a fingerprint for every 10,000 cycles and one for the whole run.

    python3 -I mark_blocks.py MARKS
"""
import hashlib
import sys

BLOCK = 10000
whole, block, n = hashlib.sha256(), hashlib.sha256(), 0
with open(sys.argv[1], 'rb') as f:
    for line in f:
        if int(line.split()[0]) != n or not line.endswith(b'\n'):
            sys.exit(f'line {n + 1} is not cycle {n}')
        whole.update(line)
        block.update(line)
        n += 1
        if n % BLOCK == 0:
            print(f'marks {n - BLOCK}-{n - 1} {block.hexdigest()}')
            block = hashlib.sha256()
if n % BLOCK:
    print(f'marks {n // BLOCK * BLOCK}-{n - 1} {block.hexdigest()}')
print(f'marks of {n} cycles {whole.hexdigest()}')
