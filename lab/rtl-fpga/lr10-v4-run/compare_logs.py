"""Two runs of lr10 made on two machines, from their logs: the same marks of the registers and of the memories (`mark_blocks.py`)?

    python3 -I compare_logs.py LOG LOG                  two whole runs, of the program without the lane and of the one with it: every line of marks
    python3 -I compare_logs.py WHOLE LOG --first        LOG is a run of the same program that stops before (`windows_lr10.sh`, `first_lr10.sh`): its whole blocks of 10,000 cycles

What was run is in the line `RUN OF` of `run_lr10.sh`: lane or none, then the fingerprints of the program, of its input and of the engine (built on that machine: not compared).
"""
import re
import sys


def read(file):
    with open(file, encoding='utf-8', errors='replace') as f:
        text = f.read()
    text = text[max(text.rfind('RUN OF '), 0):]                     # the last launch, if a log has more than one
    runs = re.findall(r'RUN OF (lane|none) ([0-9a-f]{64}) ([0-9a-f]{64}) ', text)
    if len(runs) != 1:
        sys.exit(f'{file}: no run')
    return runs[0], 'THE WHOLE RUN IS RIGHT' in text, re.findall(r'\bmarks (\d+-\d+|of \d+ cycles) ([0-9a-f]{64})$', text, re.M)


(ra, whole_a, a), (rb, whole_b, b) = read(sys.argv[1]), read(sys.argv[2])
if not whole_a or ra[2] != rb[2]:
    sys.exit('the first log is not of a whole run, or the inputs are not the same')
if sys.argv[3:] == ['--first']:
    if ra != rb:
        sys.exit('two programs')
    b = [x for x in b if re.fullmatch(r'(\d+)-(\d+)', x[0]) and (int(x[0].split('-')[1]) + 1) % 10000 == 0]
    a = a[:len(b)]
elif len(sys.argv) != 3 or not whole_b or {ra[0], rb[0]} != {'lane', 'none'}:
    sys.exit('these are not two whole runs, one with the lane and one without')
if not b:
    sys.exit('nothing to compare')
if a != b:
    sys.exit(f'DIFFERENT: first in {next((x[0] for x, y in zip(a, b) if x != y), "the number of blocks")}')
print(f'EQUAL marks: {len(a)} lines, the last one {a[-1][0]}')
