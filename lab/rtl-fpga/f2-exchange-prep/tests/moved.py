#!/usr/bin/env python3
"""Which bits of the real circuit do the replays never move? A fault that acts only through one of them cannot be seen, whatever the program: so the list of what is not tried is
written by the simulator, and not from memory. Every program of circuit_faults.py is replayed with every FPGA in the place of the real one, on a circuit built with the toggle coverage of Verilator. A
bit has moved if it has gone up and down, in a core at least: the cores are all alike. The contents of the memories are not looked at, their addresses and what is read from them are.
Usage: moved.py [--processes 3] [--write]
Without --write it fails if a bit that has not moved is missing from not_moved.txt. 10-20 minutes."""
import argparse
import concurrent.futures
import glob
import os
import re
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
LIST = os.path.join(HERE, 'not_moved.txt')
sys.path.insert(0, HERE)
TOP = """# Written by moved.py: the bits of the circuit that no replay moves (up and down, in one core at least). A fault that acts only through them is not seen.
# file signal: bits    (counted after the reset; a register written once in a run counts as not moved even if it takes different values from program to program; arrays above 4,096 bits are not counted)
"""


def replay(kind, seed, n):
    """one program, every FPGA in turn (in a process of its own: the counters belong to the process)"""
    import circuit_faults
    import record_replay as rr
    with tempfile.TemporaryDirectory() as d:
        rec = rr.Recorded(d, kind, seed, n, circuit_faults.VCYCLES)
        for real in rec.busy:
            p = rr.Replay(rec, real, 100 * seed + 2 * real, every=1, turn_on=False)
            p.how('no referee', 0, 0, 1)
            p.start()
            wanted = circuit_faults.ROUNDS.get(kind, circuit_faults.TRIALS)
            rounds, e = p.many(wanted, 65527)
            if rounds != wanted:
                raise SystemExit(f'the right circuit is stopped: {kind} {seed} {n}, real {real}: {e}')
            del p                                                              # it writes its counters and clears them: before the next one is born


def read(path, moved):
    """moved[file, signal]: times, the most in one place of the circuit"""
    counters = 0
    for x in open(path, encoding='latin-1'):
        if x.startswith("C '"):
            counters += 1
            keys, times = x[3:].rsplit("' ", 1)
            v = dict(k.split('\x02', 1) for k in keys.split('\x01') if k)
            at = os.path.basename(v['f']), v['o']
            if at[0] in ('bench_top.sv', 'cores_top.sv'):                     # ours, to hold the circuit in the simulation
                continue
            moved[at] = max(moved.get(at, 0), int(times))
    if not counters:
        raise SystemExit(f'{path}: no counters, so one FPGA would not be counted')


def still(moved):
    """[line] of the list: the bits that have not gone both ways, those of one signal together"""
    bad = {(f, s.rsplit(':', 1)[0]) for (f, s), times in moved.items() if not times}
    out = {}
    for f, s in bad:
        m = re.fullmatch(r'(.*)\[(\d+)\]', s)
        out.setdefault((f, m[1] if m else s), set()).add(int(m[2]) if m else -1)
    lines = []
    for (f, s), bits in sorted(out.items()):
        b, runs = sorted(bits), []
        for x in b:
            if runs and x == runs[-1][1] + 1:
                runs[-1][1] = x
            else:
                runs.append([x, x])
        lines.append(f'{f} {s}: ' + (' '.join(f'{i}-{j}' if i != j else str(i) for i, j in runs) if b != [-1] else 'all'))
    return lines


def each(lines):
    """{(file and signal, bit)} of the lines of a list"""
    out = set()
    for x in lines:
        if x[:1] != '#':
            signal, runs = x.rsplit(': ', 1)
            for run in runs.split():
                out |= {(signal, 'all')} if run == 'all' else {(signal, i) for i in range(int(run.split('-')[0]), int(run.split('-')[-1]) + 1)}
    return out


def main():
    p = argparse.ArgumentParser()
    p.add_argument('--one', nargs=3)
    p.add_argument('--write', action='store_true')
    p.add_argument('--processes', type=int, default=3)
    a = p.parse_args()
    if a.one:
        return replay(a.one[0], int(a.one[1]), int(a.one[2]))
    import circuit_faults
    moved = {}

    def one(program):
        with tempfile.TemporaryDirectory(prefix='moved-') as d:
            r = subprocess.run([sys.executable, os.path.abspath(__file__), '--one', *map(str, program)], capture_output=True, text=True, env=dict(os.environ, F2X_MOVED=d, F2X_SILENT='1'))
            if r.returncode:
                raise SystemExit(f'{program}: {(r.stdout + r.stderr)[-2000:]}')
            its = {}
            for x in glob.glob(os.path.join(d, '*.dat')):
                read(x, its)
        return program, its
    with concurrent.futures.ThreadPoolExecutor(a.processes) as pool:
        for program, its in pool.map(one, circuit_faults.PROGRAMS):
            for at, times in its.items():
                moved[at] = max(moved.get(at, 0), times)
            print(*program, 'replayed', flush=True)
    lines = still(moved)
    bits = {(f, s.rsplit(':', 1)[0]) for f, s in moved}
    never = each(lines)
    print(f'{len(bits)} bits, {len(never)} never moved, in {len(lines)} signals')
    if a.write:
        open(LIST, 'w').write(TOP + '\n'.join(lines) + '\n')
        return 0
    known = each(open(LIST).read().splitlines())
    new = [f'{signal}: {bit}' for signal, bit in sorted(each(lines) - known)]
    print('\n'.join(['not in not_moved.txt:', *new] if new else ['every one is in not_moved.txt']))
    return bool(new)


if __name__ == '__main__':
    raise SystemExit(main())
