"""Says if two runs of the bench told the same story. Usage: python3 -I compare.py A.log B.log [A.ops B.ops [A.in B.in]]
Compares: messages (severity, component, name, text) in order; CHECKS, REQUESTS, QUIET, END; the lists of operations, line by line;
the inputs given to the chip, cycle by cycle, up to the end of the shorter file (+INLOG of tb/replay.cpp). Exit 1 at the first difference.
Prints only counts and hashes: the lists hold data of the chip."""
import hashlib
import re
import sys

LINE = re.compile(r'^UVM_(ERROR|FATAL|WARNING|INFO) (?:\S+\(\d+\) )?@ \d+: (\S+) \[(\w+)\] (.*)')


def messages(path):
    out = []
    for r in open(path, errors='replace'):
        m = LINE.match(r)
        if m and (m.group(1) != 'INFO' or m.group(3) in ('END', 'CHECKS', 'REQUESTS', 'QUIET')):
            out.append(' '.join(m.groups()))
    return out


def first(a, b):
    return next((i for i, (x, y) in enumerate(zip(a, b)) if x != y), min(len(a), len(b)))


def main(a):
    bad = 0
    m = [messages(p) for p in a[:2]]
    errors = sum(not x.startswith('INFO') for x in m[0])
    if m[0] != m[1] or not m[0]:
        i = first(*m)
        bad = 1
        print(f'MESSAGES DIFFER at {i} of {len(m[0])} and {len(m[1])}')
        for x in m:
            print('   ', x[i][:220] if i < len(x) else '(nothing)')
    if len(a) >= 4:
        o = [open(p, 'rb').read().splitlines() for p in a[2:4]]
        if o[0] != o[1]:
            bad = 1
            print(f'OPERATIONS DIFFER at line {first(*o) + 1} of {len(o[0])} and {len(o[1])}')
    if len(a) >= 6:
        d = [open(p, 'rb').read() for p in a[4:6]]
        n = min(map(len, d))
        if d[0][:n] != d[1][:n] or not n:
            bad = 1
            print(f'ANSWERS TO THE CHIP DIFFER at cycle {first(*d) // 20 if n else 0} of {len(d[0]) // 20} and {len(d[1]) // 20}')
    if not bad:
        print(f'SAME: {len(m[0])} messages, {errors} errors or warnings' + (f', {len(o[0])} operations, sha256 {hashlib.sha256(b"".join(o[0])).hexdigest()[:16]}' if len(a) >= 4 else '')
              + (f', {n // 20} cycles of answers' if len(a) >= 6 else ''))
    return bad


sys.exit(main(sys.argv[1:]))
