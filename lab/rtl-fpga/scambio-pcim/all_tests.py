#!/usr/bin/env python3
"""Every test of the exchange in Verilator (PROGETTO-scambio.md §5). Usage: all_tests.py [--quick] [--processes 4] [group ...]
Groups: static, direct, random, real, duration. Writes results/tests.txt and results/duration.txt when it runs them all and without --quick.
Before: `bash lab/rtl-fpga/installa.sh` and `source` its ambiente.sh."""
import argparse
import concurrent.futures
import os
import re
import subprocess
import sys
import tempfile
import time

HERE = os.path.dirname(os.path.abspath(__file__))
BUILD = os.environ.setdefault('FNXS_BUILD', os.path.join(HERE, 'build'))
A2 = os.path.join(HERE, '..', 'fase3a', 'risultati', 'a2-misura', 'A2-k96-a-a0.txt')
LR10 = os.path.join(HERE, '..', 'lr10-fnxir', 'risultati', 'compila-10x10-senza-morti-k266.txt')
# (build, family, first seed, how many, how many per process): `p` starts with the position near the wrap of the 24 bits
RANDOM = [('n', 'random', 1, 400, 10), ('n', 'reorder', 1, 100, 10), ('n', 'far', 1, 100, 5), ('n', 'rxready', 1, 100, 10), ('n', 'full', 1, 60, 6),
          ('n', 'self', 1, 60, 10), ('n', 'stop', 1, 100, 5), ('p', 'random', 1000, 100, 10), ('p', 'reorder', 1000, 40, 10), ('p', 'stop', 1000, 30, 5)]
REAL = [('circuits', 60), ('dense', 100), ('crashes', 60), ('starts', 30), ('outputs', 20), ('inputs', 30), ('no rst', 8)]
N_DIRECT = 43


def run(cmd, **k):
    r = subprocess.run(cmd, capture_output=True, text=True, **k)
    return r.returncode, r.stdout + r.stderr


def static():
    """the things that need no run"""
    out = []
    rtl = [os.path.join(HERE, 'rtl', n) for n in ('fnxs_exchange.sv', 'fnxs_send.sv', 'fnxs_receive.sv')]
    r, t = run(['verilator', '--lint-only', '-Wall', '-I' + os.path.join(HERE, 'rtl'), '--top-module', 'fnxs_exchange', *rtl])
    out.append(('verilator --lint-only -Wall', r == 0 and '%Warning' not in t, t[-300:] if r else 'no warnings'))
    r, t = run([sys.executable, os.path.join(HERE, 'rtl', 'make_crc.py')])
    out.append(('fnxs_crc.svh is what make_crc.py writes', r == 0 and t == open(os.path.join(HERE, 'rtl', 'fnxs_crc.svh')).read(), ''))
    host = os.path.join(HERE, 'host', 'fnxs_host.h')
    for name, cmd in (('C11', ['gcc', '-std=c11', '-x', 'c']), ('C11 with SSE4.2', ['gcc', '-std=c11', '-msse4.2', '-x', 'c']), ('C++17', ['g++', '-std=c++17', '-x', 'c++'])):
        r, t = run([*cmd, '-Wall', '-Wextra', '-Werror', '-O2', '-fsyntax-only', host])
        out.append((f'fnxs_host.h in {name} without warnings', r == 0, t[-300:]))
    return out


def one_real(x):
    sys.path.insert(0, os.path.join(HERE, 'bench'))
    import real_cores
    group, seed = x
    real_cores.NO_RST = group == 'no rst'                        # the fault of rule 8: here every case must fail
    if real_cores.NO_RST:
        try:
            real_cores.run_case('crashes', seed)
        except Exception:                                        # noqa: BLE001
            return group, seed, dict(programmi=1), None
        return group, seed, {}, 'the fault "no rst" passes'
    try:
        return group, seed, real_cores.run_case(group, seed), None
    except Exception as e:                                       # noqa: BLE001 — the error is the result of the test
        return group, seed, {}, f'{type(e).__name__}: {e}'[:300]


def main():
    p = argparse.ArgumentParser()
    p.add_argument('--quick', action='store_true')
    p.add_argument('--processes', type=int, default=4)
    p.add_argument('groups', nargs='*')
    a = p.parse_args()
    does = lambda g: not a.groups or g in a.groups
    t0, lines, wrong, durations = time.time(), [], 0, []

    def say(x):
        lines.append(x)
        print(x, flush=True)

    if does('static'):
        for name, good, t in static():
            wrong += not good
            say(f'{"ok  " if good else "FAIL"}  {name} {"" if good else t}')
    with concurrent.futures.ThreadPoolExecutor(a.processes) as e:
        if does('direct') or does('random') or does('duration'):
            for r, t in e.map(lambda x: run(['bash', os.path.join(HERE, 'build.sh'), os.path.join(BUILD, x[0]), os.path.join(HERE, 'rtl'), x[1]]),
                              [('n', '000000'), ('p', 'FFFE00')]):
                if r:
                    raise SystemExit(t)
        jobs = []
        if does('direct'):
            jobs += [(c, 'direct', n, 1) for c in 'np' for n in range(1, N_DIRECT + 1)]
        if does('random'):
            jobs += [(c, f, s, min(q, s0 + n - s)) for c, f, s0, n, q in RANDOM for n in [max(q, n // 10) if a.quick else n] for s in range(s0, s0 + n, q)]
        total = {}
        for (c, f, s, n), (r, t) in zip(jobs, e.map(lambda x: run([os.path.join(BUILD, x[0], 'bench'), x[1], str(x[2]), str(x[3])]), jobs)):
            m = re.search(r'(\d+) runs, (\d+) wrong, (\d+) cycles, (\d+) lots, (\d+) credits, (\d+) rereads', t)
            v = [int(x) for x in m.groups()] if m else [n, n, 0, 0, 0, 0]
            k = f + (' (wrap of the position)' if c == 'p' else '')
            total[k] = [x + y for x, y in zip(total.get(k, [0] * 6), v)]
            for x in t.splitlines():
                if x.startswith('FAIL') or not m:
                    say(x)
        for k, v in total.items():
            wrong += v[1]
            say(f'{"FAIL" if v[1] else "ok  "}  {k}: {v[0]} runs, {v[1]} wrong, {v[2]} cycles, {v[3]} lots, {v[4]} credits, {v[5]} rereads')
        if does('duration'):
            with tempfile.TemporaryDirectory() as d:
                cases = []
                for name, path in (('Rocket with 64 cores, k 96 (A2-k96-a-a0.txt)', A2), ('lr10 (compila-10x10-senza-morti-k266.txt)', LR10)):
                    f = os.path.join(d, os.path.basename(path))
                    with open(f, 'w') as g:
                        g.write('\n'.join(x.split(' ', 1)[1].strip() for x in open(path) if x.startswith('coppie_da_')))
                    cases += [(name, k, x, f) for k, x in (('1', '0'), ('1.5', '101'))]
                laps = '3' if a.quick else '10'
                for (name, *_), (r, t) in zip(cases, e.map(lambda x: run([os.path.join(BUILD, 'n', 'bench'), 'duration', *x[1:], laps]), cases)):
                    wrong += r != 0
                    durations += [f'# {name}', *t.splitlines()]
                say(f'{"FAIL" if any(x.startswith("FAIL") for x in durations) else "ok  "}  duration: {len(cases)} cases')
    if does('real'):
        cases = [(q, s) for q, n in REAL for s in range(max(4, n // 10) if a.quick else n)]
        with concurrent.futures.ProcessPoolExecutor(a.processes) as e:
            total = {}
            for q, s, c, err in e.map(one_real, cases):
                v = total.setdefault(q, [0, 0, 0, 0, 0, 0])
                # the counts of `core-v4/prove4.py` keep their Italian names
                for i, x in enumerate((c.get('programmi', 0), c.get('saltati', 0), err is not None, c.get('cicli', 0), c.get('lotti', 0), c.get('rereads', 0))):
                    v[i] += x
                if err:
                    say(f'FAIL  v4 machines, {q} {s}: {err}')
        for q, v in total.items():
            wrong += v[2]
            if q == 'no rst':
                say(f'{"FAIL" if v[2] else "ok  "}  real v4 machines, host crashed and cores without `rst` (fault on purpose): caught {v[0]} times out of {v[0] + v[2]}')
                continue
            say(f'{"FAIL" if v[2] else "ok  "}  real v4 machines, {q}: {v[0]} programs, {v[1]} skipped (they do not compile for these sizes), {v[2]} wrong, '
                f'{v[3]} cycles, {v[4]} lots with the host, {v[5]} rereads')
    say(f'{"FAIL: " + str(wrong) if wrong else "ALL GOOD"} in {time.time() - t0:.0f} s with {a.processes} processes')
    print('\n'.join(durations))
    if not a.groups and not a.quick:
        open(os.path.join(HERE, 'results', 'tests.txt'), 'w').write('\n'.join(lines) + '\n')
        open(os.path.join(HERE, 'results', 'duration.txt'), 'w').write('\n'.join(durations) + '\n')
    return wrong != 0


if __name__ == '__main__':
    raise SystemExit(main())
