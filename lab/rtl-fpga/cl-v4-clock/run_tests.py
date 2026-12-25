#!/usr/bin/env python3
"""The tests of the CL with the clock of the cores apart (docs/rtl-fpga/cl-v4-clock/PIANO.md §5).
   run_tests.py [--part K/N] [--mhz 250,225,200,187.5,random] [--processes 4] [--save NAME] [--quick] [group | group:seed ...]
Groups without programs: lint, fifo and crossing (the queues and the whole crossing alone, 100 million cycles each), control (the clock lost at every cycle around a reset of the shell), wires (the list of what goes from
one clock to the other), connections (every wire of the top around the crossing), constraints, bridge and reset (the bridge alone, as in cl-v4-exchange), start (starts of the machine with PCIS writes under way),
same (crossing off: cycle by cycle the circuit before the graft, frozen/), headers (the top built for other frequencies).
Groups with programs, on the whole CL with two clocks: those of cl-v4-exchange (cores = its 271 programs; rest = the others; or one by its name),
`shell reset` and `clock lost`; each at every frequency of --mhz.
--part: only a share, for machines that work together (.github/workflows/cl-v4-clock.yml). --save: writes results/NAME.txt.
--quick, for the faults: shorter benches, and it stops at the first thing that is wrong.
Before: as for cl-v4-exchange/run_tests.py. What it builds goes to $FNXK_BUILD, never in the repository."""
import argparse
import concurrent.futures
import os
import re
import shutil
import subprocess
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.dont_write_bytecode = True
sys.path[:0] = [os.path.join(HERE, 'bench')]
import bridge_tests  # noqa: E402
import clock_cores  # noqa: E402
import own_rtl  # noqa: E402

MAKE_CLOCK = os.path.join(own_rtl.make_rtl.SHELL, 'aws', 'make_clock.py')
RTL, BUILD = clock_cores.RTL, os.environ.get('FNXK_BUILD', '/tmp/cl-v4-clock')
ALONE = ('lint', 'fifo', 'crossing', 'control', 'wires', 'connections', 'constraints', 'bridge', 'reset', 'start', 'same', 'headers')
CORES = ('circuits', 'dense', 'crashes', 'starts', 'outputs', 'inputs', 'no rst')
MUST_FAIL = ('no rst', 'full no rst')
SAME = [('mirror', 0), ('mirror', 1), ('circuits', 0), ('circuits', 1), ('dense', 0), ('dense', 1), ('crashes', 0), ('crashes', 1), ('starts', 0), ('full', 0), ('full', 8), ('held', 0),
        ('commands', 0), ('commands', 1), ('stop', 0), ('crowded', 0)]
HEADERS = ('170', '187.5', '225', '250')
OUT, LINES = [], []


def say(good, name, note):
    OUT.append(good)
    LINES.append(f'{"ok   " if good else "WRONG"} {name}: {note}')
    print(LINES[-1], flush=True)


def tool(*cmd, env=None):
    r = subprocess.run([str(c) for c in cmd], capture_output=True, text=True, env=dict(os.environ, PYTHONDONTWRITEBYTECODE='1', **(env or {})))
    return r.returncode == 0, (r.stdout + (r.stderr[-900:] if r.returncode else '')).strip()


def alone_exe(name):
    """fifo_alone, crossing_alone or control_sweep, with the model of bits that arrive a cycle late"""
    to = os.path.join(BUILD, name)
    shutil.rmtree(to, ignore_errors=True)
    os.makedirs(to)
    files = dict(fifo_alone=('fnxk_cross.sv',), control_sweep=('fnxk_cross.sv', 'fnxk_control.sv')).get(name) or ('fnxk_cross.sv', 'fnxk_control.sv', 'fnxk_flush.sv', 'fnxk_crossing.sv')
    good, text = tool('verilator', '--cc', '--exe', '--build', '-j', 4, '-O3', '--x-assign', 'unique', '--x-initial', 'unique', '-Wno-fatal', '-DFNXK_JITTER', '--top-module', name, '-Mdir', to,
                      '-CFLAGS', '-O2', *(os.path.join(RTL, f) for f in files), os.path.join(HERE, 'bench', name + '.sv'), os.path.join(HERE, 'bench', name + '.cpp'))
    if not good:
        raise RuntimeError(f'{name} does not build: {text[-1500:]}')
    return os.path.join(to, 'V' + name)


def same_as_before(job):
    """the same program on the top with the crossing off and on the one before the graft (frozen/): every output of the top at every half cycle"""
    out = []
    for mode in ('wires', 'base'):
        good, text = tool(sys.executable, '-c', f'import sys; sys.path.insert(0, {os.path.join(HERE, "bench")!r}); import clock_cores; r = clock_cores.one({job!r}); print("TRACE", r[4] if not r[3] else "wrong: " + r[3][:300])',
                          env=dict(FNXK_MODE=mode))
        out.append(text.rpartition('TRACE ')[2].strip() if good and 'TRACE ' in text else 'does not run: ' + text[-300:])
    good = out[0] == out[1] and re.fullmatch(r'([0-9a-f]{16}/[1-9]\d*( |$))+', out[0])
    return bool(good), f'{job[0]} {job[1]}: ' + (f'{sum(int(x.split("/")[1]) for x in out[0].split())} cycles' if good else f'{out[0][:200]} and there {out[1][:200]}')


def other_header(mhz):
    d = os.path.join(BUILD, 'header-' + mhz)
    shutil.rmtree(d, ignore_errors=True)
    shutil.copytree(RTL, os.path.join(d, 'rtl'))
    good, text = tool(sys.executable, MAKE_CLOCK, '--mhz', mhz, '--out', os.path.join(d, 'rtl'))
    if good:
        good, text = tool(sys.executable, os.path.join(HERE, 'run_tests.py'), '--quick', '--processes', 1, '--mhz', mhz, 'shell reset:0', env=dict(FNXK_RTL=os.path.join(d, 'rtl'), FNXK_BUILD=d))
        text = next((x for x in text.splitlines() if x.startswith('WRONG' if not good else 'ok    ' + mhz)), text)
    return good, text


def alone(group, pool, k, n, quick):
    if group == 'lint' and k == 0:
        good, text = tool('bash', os.path.join(HERE, 'lint.sh'), RTL)
        say(good, 'lint', text[:900].replace('\n', '; '))
    elif group in ('wires', 'constraints') and k == 0:
        for args in [()] if quick or group == 'constraints' else [(), ('--faults',)]:
            good, text = tool(sys.executable, os.path.join(HERE, *(('bench', 'crossings.py') if group == 'wires' else ('aws', 'try_constraints.py'))), *args, *(['--rtl', RTL] if group == 'wires' else []))
            say(good, ' '.join([group, *args]), text.splitlines()[-1] if good else '; '.join([x for x in text.splitlines() if x.startswith(('WRONG', 'UNSEEN'))][:3]) or text[-600:])
    elif group == 'connections' and k == 0:
        good, text = tool(sys.executable, os.path.join(HERE, 'bench', 'top_wires.py'), '--rtl', RTL)
        say(good, group, text[-600:].replace('\n', '; '))
    elif group in ('fifo', 'crossing'):
        exe, seeds, cycles = alone_exe(group + '_alone'), 4 if quick else 16, 1000000 if quick else 8000000
        for good, text in pool.map(lambda s: tool(exe, s, cycles), range(seeds)[k::n]):
            say(good, group + ' alone', text[-900:].replace('\n', '; '))
    elif group == 'control' and k == 0:
        exe = alone_exe('control_sweep')
        for good, text in pool.map(lambda s: tool(exe, s, 4), range(4)):
            say(good, 'the clock lost at every cycle around a reset of the shell', text[-900:].replace('\n', '; '))
    elif group == 'bridge' and k == 0:
        good, text = bridge_tests.old_tests(('--caso', '1') if quick else ())
        say(good, 'the tests of core-v4-shell/prove_ponte.py on the bridge', text[-900:].replace('\n', '; '))
    elif group == 'reset':
        exe = bridge_tests.reset_exe()
        for good, text in pool.map(lambda s: bridge_tests.bench(exe, s, 3000000 if quick else 10000000), range(2 if quick else 8)[k::n]):
            say(good, 'register 0x30 and bit 4 of 0x08, the bridge alone', text)
    elif group == 'start':
        exe = bridge_tests.start_exe()
        for good, text in pool.map(lambda s: bridge_tests.bench(exe, s, 5000 if quick else 25000), range(4 if quick else 16)[k::n]):
            say(good, 'starts with PCIS writes under way', text)
    elif group == 'same':
        for good, text in pool.map(same_as_before, SAME[:1] if quick else SAME[k::n]):
            say(good, 'crossing off, as before the graft', text)
    elif group == 'headers':
        for good, text in pool.map(other_header, HEADERS[k::n]):
            say(good, 'the top built for another frequency', text[:600])


def program(job):
    os.environ['FNXK_MHZ'] = job[2]
    return job[2], clock_cores.one(job[:2])


def programs(jobs, pool, quick):
    total = {}
    for f in concurrent.futures.as_completed([pool.submit(program, j) for j in jobs]):
        mhz, (g, s, c, err, note) = f.result()
        v = total.setdefault((mhz, g), dict(n=0, skipped=0, wrong=0, cycles=0, lots=0))
        for name, key in (('n', 'programmi'), ('skipped', 'saltati'), ('cycles', 'cicli'), ('lots', 'lotti')):
            v[name] += c.get(key, 0)
        if err:
            v['wrong'] += 1
            say(False, f'{mhz} MHz, {g} {s}', err[:900])
            if quick:
                pool.shutdown(cancel_futures=True)
                return
    for (mhz, g), v in sorted(total.items()):
        what = f'{v["n"]} times seen, {v["wrong"]} not' if g in MUST_FAIL else f'{v["n"]} programs, {v["skipped"]} skipped (they do not compile for these sizes), {v["wrong"]} wrong, {v["cycles"]} cycles, {v["lots"]} lots with the host'
        say(v['n'] and not v['wrong'], f'{mhz} MHz, ' + ('fault, ' if g in MUST_FAIL else '') + g, what)


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--part', default='0/1')
    a.add_argument('--mhz', default='200')
    a.add_argument('--processes', type=int, default=4)
    a.add_argument('--save')
    a.add_argument('--quick', action='store_true')
    a.add_argument('groups', nargs='*')
    a = a.parse_args()
    k, n = (int(x) for x in a.part.split('/'))
    if not 0 <= k < n:
        sys.exit(f'no part {a.part}')
    names = [g for g, _n in clock_cores.CASES]
    groups = a.groups or [*ALONE, 'cores', 'rest']
    unknown = {g.split(':')[0] for g in groups} - {*names, *ALONE, 'cores', 'rest'}
    if unknown:
        sys.exit(f'no group {" ".join(sorted(unknown))}; groups: ' + ', '.join([*ALONE, 'cores', 'rest', *names]))
    t0 = time.time()
    bad = own_rtl.make_rtl.check()
    good, text = tool(sys.executable, MAKE_CLOCK, '--check')
    say(not bad and good, 'make_rtl.py --check, make_clock.py --check', '; '.join([*bad, text]))
    if not all(OUT):
        sys.exit(1)
    with concurrent.futures.ThreadPoolExecutor(a.processes) as pool:
        for g in ALONE:
            if g in groups:
                alone(g, pool, k, n, a.quick)
                if a.quick and not all(OUT):
                    sys.exit(1)
    wanted = [g for g in names if g in groups or 'cores' in groups and g in CORES or 'rest' in groups and g not in CORES]
    jobs = [(g, s) for g, m in clock_cores.CASES if g in wanted for s in range(m)] + [(g.split(':')[0], int(g.split(':')[1])) for g in groups if ':' in g]
    jobs = [(*j, f) for f in a.mhz.split(',') for j in jobs]
    jobs.sort(key=lambda x: x[0] != 'large')                         # the longest first, one for each machine
    if jobs[k::n]:
        with concurrent.futures.ProcessPoolExecutor(a.processes) as pool:
            programs(jobs[k::n], pool, a.quick)
    if len(OUT) == 1:
        say(False, 'nothing ran', 'no test of these groups in this part')
    LINES.append(f'{"ALL PASSED" if all(OUT) else "NOT PASSED"}, part {a.part}: {" ".join(groups)}, {time.time() - t0:.0f} s')
    print(LINES[-1])
    if a.save:
        with open(os.path.join(HERE, 'results', a.save + '.txt'), 'w', encoding='utf-8') as f:
            f.write('\n'.join(LINES) + '\n')
    sys.exit(not all(OUT))


if __name__ == '__main__':
    main()
