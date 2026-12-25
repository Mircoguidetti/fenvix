"""Fingerprint of both buses at every cycle, from the last cycle of reset to the end of the test, the same for the published chip and for
the model: two machines can compare every cycle without exchanging traces.

Usage: python3 -I bus_fingerprint.py TRACE                 prints one line per block of 10,000 cycles and one for the whole run
       python3 -I bus_fingerprint.py TRACE --expect FILE   compares with such lines in FILE; the first block that differs says where
       python3 -I bus_fingerprint.py --check FILE          is FILE a whole expected.txt? (before hours of work)
TRACE: the bus file of the published chip (run_published.sh) or the trace of run_model / run_verilator. The 40 bus signals are read as
numbers and written in one form. In the model's trace test_done must come once, with value 1 and no unexpected mmio write before it, and
the run is cut there; the published chip stops by itself in that cycle.
Exit: 0 equal (or printed), 1 different (the message begins with DIFFERENT), 2 the comparison was not made.
"""
import hashlib
import os
import re
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'lr10-program'))
from harness import OUTPUTS  # noqa: E402
from prepare_original import BUS  # noqa: E402

BLOCK, N = 10000, len(BUS)


def lines(path):
    """-> (reset, [40 texts]) for every cycle up to the end of the test"""
    with open(path, encoding='ascii') as h:
        first = h.readline().split()
        ours = first[:1] == ['cycle']
        if ours and first != ['cycle', 'reset'] + [n for n, _w in OUTPUTS]:
            sys.exit(f'DIFFERENT: {path}: not the outputs of FnxTop')
        if not ours:
            h.seek(0)
        for k, line in enumerate(h):
            x = line.split()
            if len(x) != (N + 5 if ours else N + 1) or not line.endswith('\n'):
                sys.exit(f'DIFFERENT: {path}: line {k + 1 + ours} is cut')
            if not ours:
                yield int(x[0]), x[1:]
                continue
            if int(x[0]) != k:
                sys.exit(f'DIFFERENT: {path}: line {k + 2} is not cycle {k}')
            yield int(x[1]), x[2:2 + N]
            done, value, unexpected = (int(v, 16) for v in x[2 + N:])
            if unexpected or done and value != 1:
                sys.exit(f'DIFFERENT: {path}: cycle {k}: unexpected mmio write or value {value}')
            if done:
                return
    if ours:
        sys.exit(f'DIFFERENT: {path}: test_done never comes')


def fingerprints(path):
    whole, block, n, last, running, changed, before = hashlib.sha256(), hashlib.sha256(), 0, None, False, set(), None
    result = []

    def add(values):
        nonlocal n, block, before
        numbers = [int(v, 16) for v in values]
        text = (' '.join(f'{v:x}' for v in numbers) + '\n').encode()
        whole.update(text)
        block.update(text)
        if before is not None and before != numbers:
            changed.update(i for i in range(N) if before[i] != numbers[i])
        before = numbers
        n += 1
        if n % BLOCK == 0:
            result.append(f'block {n - BLOCK}-{n - 1} {block.hexdigest()}')
            block = hashlib.sha256()
    for reset, values in lines(path):
        if not running and not reset:
            if last is None:
                sys.exit(f'DIFFERENT: {path}: does not begin with the reset')
            running = True
            add(last)
        if running:
            if reset:
                sys.exit(f'DIFFERENT: {path}: the reset comes back')
            add(values)
        last = values
    if not changed:
        sys.exit(f'DIFFERENT: {path}: nothing ever changes')
    if n % BLOCK:
        result.append(f'block {n // BLOCK * BLOCK}-{n - 1} {block.hexdigest()}')
    return result + [f'buses {n} cycles, {len(changed)} of {N} signals change, {whole.hexdigest()}']


def check(path):
    with open(path, encoding='ascii') as h:
        text = h.read()
    form = (r'size \d+ \d+ \d+\nwords [0-9a-f]{64}\ncycles \d+\nprints SIZE 8192 max_addr \d+ letture \d+ scritture \d+ ultimo_ciclo_scrittura \d+ '
            r'impronta_scritture [0-9a-f]{16} impronta_64KiB [0-9a-f]{16}\n(block \d+-\d+ [0-9a-f]{64}\n)+buses \d+ cycles, \d+ of 40 signals change, [0-9a-f]{64}\n')
    if not re.fullmatch(form, text):
        raise ValueError(f'{path} is not a whole expected.txt')
    blocks, last = re.findall(r'^block (\d+)-(\d+) ', text, re.M), int(re.search(r'^buses (\d+)', text, re.M).group(1))
    if [(int(a), int(b)) for a, b in blocks] != [(k, min(k + BLOCK, last) - 1) for k in range(0, last, BLOCK)]:
        raise ValueError(f'{path}: a block is missing')


def main():
    if len(sys.argv) == 3 and sys.argv[1] == '--check':
        check(sys.argv[2])
        return
    if len(sys.argv) not in (2, 4) or len(sys.argv) == 4 and sys.argv[2] != '--expect':
        sys.exit(__doc__)
    found = fingerprints(sys.argv[1])
    if len(sys.argv) == 2:
        print('\n'.join(found))
        return
    with open(sys.argv[3], encoding='ascii') as h:
        right = [x.rstrip('\n') for x in h if x.startswith(('block ', 'buses '))]
    if not right or not right[-1].startswith('buses '):
        raise ValueError(f'{sys.argv[3]} has no fingerprints')
    for a, b in zip(found, right):
        if a != b:
            sys.exit(f'DIFFERENT: first in {a.rsplit(" ", 1)[0]}, expected {b.rsplit(" ", 1)[0]} (cycle 0 is the last one of reset)')
    if len(found) != len(right):
        sys.exit(f'DIFFERENT: {len(found)} lines, expected {len(right)}')
    print(f'EQUAL at every cycle: {found[-1]}')


if __name__ == '__main__':
    try:
        main()
    except (OSError, ValueError, UnicodeDecodeError) as e:
        print(f'the comparison was not made: {e}', file=sys.stderr)
        sys.exit(2)
    except SystemExit as e:
        if isinstance(e.code, str):
            print(e.code)
            sys.exit(1 if e.code.startswith('DIFFERENT') else 2)
        raise
