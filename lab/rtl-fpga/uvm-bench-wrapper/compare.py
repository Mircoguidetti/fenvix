"""Says if two builds told the same story in every run. Usage: python3 -I compare.py BUILD_A BUILD_B RUNS [no-counter]
For each run in the logs/ of both: every line of the output must be the same, in the same order: all the UVM messages with
their time and text, the report, and the fingerprint lines. Left out: the time and memory of Verilator, and with `no-counter` the line
that says how many times a fault acted. The closing line of the wrapper is taken out too, but its number of cycles is printed for the
two sides: 0 is a chip in Verilator, any other number is a wrapper. RUNS: how many runs there must be.
Prints one line per run, with counts and hashes and never the text of a message, and which copy of the chip or wrapper each side was (build.sh).
Exit 0 only if every run is there and is the same."""
import hashlib
import os
import re
import sys

DROP = re.compile(r'- Verilator: |- S i m u l a t i o n |.*walltime ')
ENGINE = re.compile(r'^guscio FnxTop: (\d+) Vcycle\n', re.M)     # runs.sh keeps it on its own line
MESSAGE = re.compile(r'^UVM_(INFO|WARNING|ERROR|FATAL) .*@ ')


def read(path, no_counter):
    text = open(path, errors='replace').read()
    engine = ENGINE.findall(text)
    rows = []
    for r in ENGINE.sub('', text).splitlines():
        if DROP.match(r) or (no_counter and r.startswith('FAULT ')):
            continue
        rows.append(r)
    return rows, sum(map(int, engine)) if len(engine) < 2 else -1


def main(a, b, runs, *rest):
    bad = 0
    names = [set(os.listdir(f'{x}/logs')) for x in (a, b)]
    for x in sorted(names[0] ^ names[1]):
        bad = 1
        print(f'ONLY IN ONE: {x}')
    both = sorted(names[0] & names[1])
    if len(both) != int(runs):
        bad = 1
        print(f'RUNS: {len(both)}, expected {runs}')
    same = 0
    for x in both:
        r, engine = zip(*(read(f'{d}/logs/{x}', rest == ('no-counter',)) for d in (a, b)))
        end = [[y for y in z if y.startswith('FP end ')] for z in r]
        messages = [sum(bool(MESSAGE.match(y)) for y in z) for z in r]
        what = []
        if any(len(e) != 1 for e in end):
            what.append('NO END')
        if not all(messages) or not all(any(y.startswith('UVM_ERROR :') for y in z) for z in r):
            what.append('NO UVM REPORT')
        if r[0] != r[1]:
            i = next((i for i, (p, q) in enumerate(zip(*r)) if p != q), min(map(len, r)))
            fp = next((p for p, q in zip(*[[y for y in z if y.startswith('FP ')] for z in r]) if p != q), 'FP none').split()[1]
            what.append(f'DIFFERENT at line {i + 1} of {len(r[0])} and {len(r[1])}, first fingerprint that differs: {fp}')
        same += not what
        h = [hashlib.sha256('\n'.join(z).encode()).hexdigest()[:12] for z in r]
        cycles, value = (end[0][0].split()[2:4]) if end[0] else ('-', '-')
        print(f'{"; ".join(what) or "same"} | {x[:-4].strip("_")} | messages {messages[0]} and {messages[1]} | output {h[0]} {h[1]} | engine {engine[0]} and {engine[1]} | cycles {cycles} fingerprint {value}')
    for side, d in (('A', a), ('B', b)):
        for x in ('chip.txt', 'wrapper.txt'):
            if os.path.exists(f'{d}/{x}'):
                print(f'side {side}: {open(f"{d}/{x}").read().strip()}')
    print(f'{"ALL THE SAME" if not bad and same == int(runs) else "NOT THE SAME"}: {same} of {runs}')
    return bad or same != int(runs)


if __name__ == '__main__':
    sys.exit(bool(main(*sys.argv[1:])))
