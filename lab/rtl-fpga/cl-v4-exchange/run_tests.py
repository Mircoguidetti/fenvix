#!/usr/bin/env python3
"""The tests of the CL with the v4 core and the exchange (docs/rtl-fpga/cl-v4-exchange/PIANO.md §4).
   run_tests.py [--part K/N] [--processes 4] [--save] [--quick] [group | group:seed ...]
Groups: lint bridge reset port, the form of mailbox and queue in the circuit (form: form.py), the core alone (model pair pair-e2 pair-k1 pair-k1-256 random
whole: bench/core_alone.py; places: bench/places.py; mailbox: bench/mailbox_net.py), and those of bench/cl_cores.py (cores = the 271 programs; rest = the others; or one by its name).
--part: only a share of the programs, for machines that work together (.github/workflows/cl-v4-exchange.yml). --save: writes results/tests.txt.
--quick, for the faults: shorter benches, and it stops at the first thing that is wrong.
Before: `bash lab/rtl-fpga/installa.sh`, `source` its ambiente.sh, `bash lab/rtl-fpga/fase3/f2/prendi_aws_cl.sh`, and sdk/userspace of aws-fpga
(commit c0671419) in $AWS_FPGA. What it builds goes to $XCL_BUILD, never in the repository."""
import argparse
import concurrent.futures
import os
import subprocess
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.dont_write_bytecode = True
sys.path[:0] = [HERE, os.path.join(HERE, 'bench')]
import bridge  # noqa: E402
import cl_cores  # noqa: E402
import make_rtl  # noqa: E402

ALONE = ('lint', 'bridge', 'reset', 'port', 'form', 'places', 'mailbox', 'model', 'pair', 'pair-e2', 'pair-k1', 'pair-k1-256', 'random', 'whole')
# tests that are a program of their own: (file, a run with a fault inside, which must fail, and what it must say)
PROGRAMS = {'form': ('form.py', None, ''), 'places': ('bench/places.py', ['--loader-limit', '512'], '257 places needed, a loader with 256: not refused'), 'mailbox': ('bench/mailbox_net.py', ['--fault'], 'WRONG at cycle')}
FEW = ('quarters', 'beyond', 'limiti', 'periodi corti', 'errori', 'rifiuti')      # groups of prove4.py for the faults, before the long ones
CORES = ('circuits', 'dense', 'crashes', 'starts', 'outputs', 'inputs', 'no rst')
MUST_FAIL = ('no rst', 'full no rst')
OUT = []


def say(good, name, note):
    OUT.append(good)
    line = f'{"ok   " if good else "WRONG"} {name}: {note}'
    LINES.append(line)
    print(line, flush=True)


LINES = []


def core_alone(circuit, args):
    r = subprocess.run([sys.executable, os.path.join(HERE, 'bench', 'core_alone.py'), circuit, *args], capture_output=True, text=True, env=dict(os.environ, PYTHONDONTWRITEBYTECODE='1'))
    return r.returncode == 0, (r.stdout + (r.stderr[-900:] if r.returncode else '')).strip().replace('\n', '; ')


def program(file, args=()):
    r = subprocess.run([sys.executable, os.path.join(HERE, file), *args], capture_output=True, text=True, env=dict(os.environ, PYTHONDONTWRITEBYTECODE='1'))
    return r.returncode == 0, (r.stdout + r.stderr[-900:]).strip().replace('\n', '; ')


def alone(group, pool, shares, quick, processes):
    k, n = shares
    if group == 'lint':
        r = subprocess.run(['bash', os.path.join(HERE, 'lint.sh'), cl_cores.RTL or ''], capture_output=True, text=True)
        say(r.returncode == 0, 'lint', (r.stdout or r.stderr).strip()[:600].replace('\n', '; '))
    elif group == 'bridge' and k == 0:
        good, text = bridge.old_tests(('--caso', '1') if quick else ())
        say(good, 'the tests of core-v4-shell/prove_ponte.py on the bridge', text[-1200:].replace('\n', '; '))
    elif group == 'whole' and k == 0:
        good, text = core_alone('random whole', ['--only', 'quarters'])
        say(not good and '20 programs, 20 wrong (20 because the circuit differs)' in text and 'does not build' not in text, 'fault, a row at random when LLD and LST meet on it', text[:300])
    elif group in PROGRAMS and k == 0:
        file, fault, says = PROGRAMS[group]
        good, text = program(file)
        say(good, group, text[:900])
        if fault and good and not quick:
            good, text = program(file, fault)
            say(not good and says in text, f'fault, {group} {" ".join(fault)}', text[-300:])
    elif group in ('model', 'pair', 'pair-e2', 'pair-k1', 'pair-k1-256', 'random'):
        for only in (FEW, ('densi', 'senza memoria')) if quick else ((),):
            good, text = core_alone(group, ['--part', f'{k}/{n}', '--processes', str(processes), *(['--first'] if quick else []), *(['--only', *only] if only else [])])
            say(good, f'the core alone, {group}', text[:900] if not good else text[-900:])
            if not good:
                break
        if group == 'pair-k1-256' and k == 0 and not quick:
            good, text = core_alone(group, ['--only', 'limiti', '--processes', str(processes), '--loader-limit', '64'])
            say(not good and 'the loader refuses a program that has at most' in text, 'fault, a loader that believes in 64 places', text[:500])
    elif group in ('reset', 'port'):
        exe, seeds, cycles = (bridge.reset_exe(), 2 if quick else 24, 4000000 if quick else 10000000) if group == 'reset' else (bridge.port_exe(), 1 if quick else 4, 1000000 if quick else 5000000)
        res = list(pool.map(bridge.bench, *zip(*[(exe, s, cycles) for s in range(seeds)][k::n]))) if range(seeds)[k::n] else []
        for good, text in res:
            say(good, {'reset': 'register 0x30 and bit 4 of 0x08', 'port': 'the host port of the machine'}[group], text)


def programs(jobs, pool, quick):
    total = {}
    for f in concurrent.futures.as_completed([pool.submit(cl_cores.one, j) for j in jobs]):
        g, s, c, err, note = f.result()
        v = total.setdefault(g, dict(n=0, skipped=0, wrong=0, cycles=0, lots=0, notes={}))
        for name, key in (('n', 'programmi'), ('skipped', 'saltati'), ('cycles', 'cicli'), ('lots', 'lotti')):
            v[name] += c.get(key, 0)
        if note:
            v['notes'][note] = v['notes'].get(note, 0) + 1
        if err:
            v['wrong'] += 1
            say(False, f'{g} {s}', err[:900])
            if quick:
                pool.shutdown(cancel_futures=True)
                return
    for g, v in total.items():
        what = f'{v["n"]} times seen, {v["wrong"]} not' if g in MUST_FAIL else f'{v["n"]} programs, {v["skipped"]} skipped (they do not compile for these sizes), {v["wrong"]} wrong, {v["cycles"]} cycles, {v["lots"]} lots with the host'
        say(v['n'] and not v['wrong'], ('fault, ' if g in MUST_FAIL else '') + g, what + ''.join(f'; {k}: {n}' for k, n in sorted(v['notes'].items())))


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--part', default='0/1')
    a.add_argument('--processes', type=int, default=4)
    a.add_argument('--save', action='store_true')
    a.add_argument('--quick', action='store_true')
    a.add_argument('groups', nargs='*')
    a = a.parse_args()
    k, n = (int(x) for x in a.part.split('/'))
    if not 0 <= k < n:
        sys.exit(f'no part {a.part}')
    names = [g for g, _n in cl_cores.CASES]
    groups = a.groups or [*ALONE, 'cores', 'rest']
    t0 = time.time()
    bad = make_rtl.check()
    say(not bad, 'make_rtl.py --check', '; '.join(bad) or 'the files of the CL and of the tests, as they should be')
    if bad:
        sys.exit(1)
    wanted = [g for g in names if g in groups or 'cores' in groups and g in CORES or 'rest' in groups and g not in CORES]
    single = [(g.split(':')[0], int(g.split(':')[1])) for g in groups if ':' in g]
    assert {g.split(':')[0] for g in groups} <= {*names, *ALONE, 'cores', 'rest'}, 'groups: ' + ' '.join([*ALONE, 'cores', 'rest', *names])
    with concurrent.futures.ThreadPoolExecutor(a.processes) as pool:
        for g in ALONE:
            if g in groups:
                alone(g, pool, (k, n), a.quick, a.processes)
                if a.quick and not all(OUT):
                    sys.exit(1)
    jobs = [(g, s) for g, m in cl_cores.CASES if g in wanted for s in range(m)] + single
    jobs.sort(key=lambda x: x[0] != 'large')                         # the longest first, one for each machine
    if jobs[k::n]:
        with concurrent.futures.ProcessPoolExecutor(a.processes) as pool:
            programs(jobs[k::n], pool, a.quick)
    if len(OUT) == 1:
        say(False, 'nothing ran', 'no test of these groups in this part')
    LINES.append(f'{"ALL PASSED" if all(OUT) else "NOT PASSED"}, part {a.part}: {" ".join(groups)}, {time.time() - t0:.0f} s')
    print(LINES[-1])
    if a.save:
        os.makedirs(os.path.join(HERE, 'results'), exist_ok=True)
        with open(os.path.join(HERE, 'results', 'tests.txt'), 'w', encoding='utf-8') as f:
            f.write('\n'.join(LINES) + '\n')
    sys.exit(not all(OUT))


if __name__ == '__main__':
    main()
