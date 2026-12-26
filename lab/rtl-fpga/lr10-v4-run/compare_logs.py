"""Two runs of lr10 made on two machines, from their logs: the same marks of the registers and of the memories (`mark_blocks.py`)?

    python3 -I compare_logs.py LOG LOG [--first]

The program without the lane and the one with it: every line of marks, the last one too, that of the whole run. `--first`: one of the two is only the beginning of a run
(`windows_lr10.sh`): the whole blocks of 10,000 cycles that both have.
"""
import re
import sys


def marks(file):
    with open(file, encoding='utf-8', errors='replace') as f:
        return re.findall(r'\bmarks (\d+-\d+|of \d+ cycles) ([0-9a-f]{64})$', f.read(), re.M)


a, b = marks(sys.argv[1]), marks(sys.argv[2])
if sys.argv[3:] == ['--first']:
    a, b = ([(n, x) for n, x in m if re.fullmatch(r'\d*0000-\d*9999|0-9999', n)] for m in (a, b))
    k = min(len(a), len(b))
    a, b = a[:k], b[:k]
elif len(sys.argv) != 3 or not all(m and m[-1][0].startswith('of ') for m in (a, b)):
    sys.exit('there is no whole run in both')
if not a:
    sys.exit('nothing to compare')
if a != b:
    sys.exit(f'DIFFERENT: first in {next((x[0] for x, y in zip(a, b) if x != y), "the number of blocks")}')
print(f'EQUAL marks: {len(a)} lines, the last one {a[-1][0]}')
