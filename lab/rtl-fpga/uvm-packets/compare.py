"""Says if two runs of the bench told the same story. Usage: python3 -I compare.py A.log B.log [A.ops B.ops [A.in B.in]]
Compares: messages (severity, component, name, text) in order; CHECKS, REQUESTS, QUIET, END; the lists of operations, line by line;
the inputs given to the chip, cycle by cycle (+INLOG of tb/replay.cpp; the last cycle may be missing in one). Both runs must have reached
their end, and the lists cannot be empty. Exit 0 only if all is the same.
Prints only counts, hashes, places and names of messages, never their text or an operation: they hold data of the chip, and the logs of
GitHub Actions are public."""
import hashlib
import re
import sys

LINE = re.compile(r'^UVM_(ERROR|FATAL|WARNING|INFO) (?:\S+\(\d+\) )?@ \d+: (\S+) \[(\w+)\] (.*)')


def sha(b):
    return hashlib.sha256(b).hexdigest()[:16]


def messages(path):
    out = []
    for r in open(path, errors='replace'):
        m = LINE.match(r)
        if m and (m.group(1) != 'INFO' or m.group(3) in ('END', 'CHECKS', 'REQUESTS', 'QUIET')):
            out.append(m.groups())
    return out


def first(a, b):
    return next((i for i, (x, y) in enumerate(zip(a, b)) if x != y), min(len(a), len(b)))


def main(a):
    bad = 0
    m = [messages(p) for p in a[:2]]
    for x, name in zip(m, 'AB'):
        for want in ('END', 'CHECKS', 'REQUESTS'):
            if not any(y[2] == want for y in x):
                bad = 1
                print(f'NOT COMPLETE: run {name} has no {want}')
    errors = sum(x[0] != 'INFO' for x in m[0])
    if m[0] != m[1]:
        i = first(*m)
        bad = 1
        print(f'MESSAGES DIFFER at {i} of {len(m[0])} and {len(m[1])}')
        for x in m:
            print('   ', f'{x[i][0]} {x[i][1]} {x[i][2]} text {sha(x[i][3].encode())}' if i < len(x) else '(nothing)')
    if len(a) >= 4:
        o = [open(p, 'rb').read().splitlines() for p in a[2:4]]
        if o[0] != o[1]:
            bad = 1
            print(f'OPERATIONS DIFFER at line {first(*o) + 1} of {len(o[0])} and {len(o[1])}')
        if not o[0] or not o[1]:
            bad = 1
            print('NOT COMPLETE: no operations')
    if len(a) >= 6:
        d = [open(p, 'rb').read() for p in a[4:6]]
        n = min(map(len, d))
        if d[0][:n] != d[1][:n] or not n or abs(len(d[0]) - len(d[1])) > 20:
            bad = 1
            print(f'ANSWERS TO THE CHIP DIFFER at cycle {first(d[0][:n], d[1][:n]) // 20} of {len(d[0]) // 20} and {len(d[1]) // 20}')
    if not bad:
        print(f'SAME: {len(m[0])} messages, {errors} errors or warnings' + (f', {len(o[0])} operations, sha256 {sha(b"".join(o[0]))}' if len(a) >= 4 else '')
              + (f', {n // 20} cycles of answers' if len(a) >= 6 else ''))
    return bad


sys.exit(main(sys.argv[1:]))
