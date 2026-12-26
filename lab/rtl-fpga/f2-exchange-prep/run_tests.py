#!/usr/bin/env python3
"""Every test of f2-exchange-prep that runs without special hardware and without AWS (docs/rtl-fpga/f2-exchange-prep/PIANO.md).
   run_tests.py [--quick] [--processes 4] [group ...]          groups: lint aws platform peers replay sweep
Writes results/tests.txt when it runs all of them and without --quick.
Before: `source` the ambiente.sh of lab/rtl-fpga/installa.sh (Verilator); aws-fpga at commit c0671419 in $AWS_FPGA (SDK);
for the groups aws and sweep the real AWS CLI in $FNX_AWSCLI (aws/tests/bin/aws). What is built goes to $F2X_BUILD, never in the
repository. The test on real huge pages is tests/huge_pages.sh."""
import argparse
import concurrent.futures
import os
import re
import subprocess
import sys
import tempfile
import time

HERE = os.path.dirname(os.path.abspath(__file__))
LAB = os.path.normpath(os.path.join(HERE, '..'))
SHELL = os.path.join(LAB, 'exchange-shell')
EXCHANGE = os.path.join(LAB, 'scambio-pcim')
BUILD = os.environ.setdefault('F2X_BUILD', '/tmp/f2-exchange-prep')
HOST = os.environ.get('F2X_HOST', os.path.join(HERE, 'host'))            # run_faults.py: a copy with a fault in it
SDK = os.path.join(os.environ.get('AWS_FPGA', '/home/claude/ext/aws-fpga'), 'sdk', 'userspace')
TESTS = os.path.join(HERE, 'tests')
sys.path.insert(0, os.path.join(SHELL, 'tests'))
import patches  # noqa: E402

OURS = ('mixed_platform', 'peers', 'replay')
CASES = ('registers', 'wrong-address', 'bad-crc', 'old-session', 'bell-first', 'lost-credit', 'slow', 'off-halfway', 'fake-off', 'refusals')
QUICK_REPLAY = ('matrix circuit 1 2', 'matrix dense 3 3', 'matrix long 0 2', 'matrix many 0 8', 'sizes', 'faults 3 3', 'halfway 3 3', 'broken 1 4 0', 'broken 1 4 1', 'broken 22 2 3')
REPLAY = (*QUICK_REPLAY, 'stuck', 'matrix circuit 3 2', 'matrix dense 0 2', 'matrix dense 1 4', 'matrix dense 7 5', 'matrix dense 5 6', 'matrix dense 9 7', 'matrix dense 4 8', 'matrix dense 6 8',
          'faults 5 6', 'halfway 5 6', *(f'broken 32 3 {i}' for i in (0, 4, 5, 6)), *(f'broken 1 4 {i}' for i in (2, 3, *range(7, 14), 15, 16)), 'broken early 2 0', 'broken early 2 14', 'broken 22 2 12', 'broken 32 3 12',
          'broken 22 2 0', 'broken 22 2 1', *(f'broken {p} {i}' for p in ('3 3', '5 6') for i in (0, 1, 3)), 'matrix stop 0 2', 'far', 'broken stop 2 0', 'broken many 8 0', 'matrix pauses 0 2', 'matrix code 0 2', 'matrix host 0 8', *(f'matrix l-{x} 0 2' for x in ('lines', 'tables', 'lots', 'outputs', 'first', 'queue', 'agenda', 'long', 'code', 'index', 'period')), 'broken pauses 2 0', 'broken pauses 2 17', 'broken early 2 18', 'broken long 2 0', 'long 3 3 200', 'long 5 6 150')
GROUPS = ('lint', 'aws', 'platform', 'peers', 'replay', 'sweep')
STRICT = ['-Wall', '-Wextra', '-Werror']


def run(cmd, timeout=1500, **k):
    try:
        r = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout, **k)
        return r.returncode, r.stdout + r.stderr
    except subprocess.TimeoutExpired as e:
        return 1, f'{(e.stdout or b"")[-300:]} no end after {timeout} s'


def must(cmd, what):
    r, t = run(cmd)
    if r:
        raise SystemExit(f'{what} does not build:\n' + '\n'.join([x for x in t.splitlines() if 'rror' in x][:20] or t.splitlines()[-20:]))


# ------------------------------------------------------------------ one function per group: a list of (name, passed, note)
def lint(pool, quick):
    out = []
    for name, cmd in (('C11', ['gcc', '-std=c11', '-x', 'c']), ('C++17', ['g++', '-std=c++17', '-x', 'c++'])):
        for h in ('mixed_platform.h', 'peers.h', 'replay.h'):
            r, t = run([*cmd, *STRICT, '-msse4.2', '-fsyntax-only', '-I', os.path.join(SDK, 'include'), os.path.join(HOST, h)])
            out.append((f'{h} in {name}', r == 0, t[-300:]))
    scripts = [os.path.join(d, n) for d in (os.path.join(HERE, 'aws'), os.path.join(HERE, 'aws', 'tests'), TESTS) for n in sorted(os.listdir(d)) if n.endswith('.sh')]
    bad = [os.path.basename(s) for s in scripts if run(['bash', '-n', s])[0]]
    out.append((f'{len(scripts)} shell scripts: syntax', not bad, ' '.join(bad)))
    r, t = run([sys.executable, os.path.join(HERE, 'aws', 'cost.py')])
    r2, t2 = run(['awk', '-F=', '-f', os.path.join(HERE, 'aws', 'cost.awk'), os.path.join(HERE, 'aws', 'limits.sh')])
    out.append(('the cost, computed in two ways', r == 0 and r2 == 0 and t == t2, t.strip().splitlines()[-1] if t else t2[-300:]))
    r, t = run(['bash', os.path.join(TESTS, 'huge_pages.sh'), os.path.normpath(os.path.join(SDK, '..', '..')), '--build-only'])
    out.append(('the test on real huge pages builds (it runs only on GitHub Actions)', r == 0, '' if r == 0 else t[-600:]))
    return out


def aws(pool, quick):
    script = os.path.join(HERE, 'aws', 'tests', 'test_aws.py')
    r, t = run([sys.executable, script])
    return [('the AWS commands and the brakes on the fake AWS', r == 0, t.strip().splitlines()[-1] if r == 0 else t[-1500:])]


def sweep(pool, quick):
    if quick:
        return []
    r, t = run([sys.executable, os.path.join(HERE, 'aws', 'tests', 'test_aws.py'), '--sweep'], timeout=9000)
    return [('one error of AWS at every call of every command, before and after it takes effect', r == 0, t.strip().splitlines()[-1] if r == 0 else t[-1500:])]


def platform(pool, quick):
    to = os.path.join(BUILD, 'platform')
    os.makedirs(to, exist_ok=True)
    cc = ['gcc', '-g', '-O1', '-msse4.2', '-fsanitize=address,undefined', '-fno-sanitize-recover=undefined', '-I', os.path.join(SDK, 'include')]
    red, st = ['-include', os.path.join(SHELL, 'tests', 'redirect.h')], os.path.join(SHELL, 'tests')
    pci, objects, jobs = os.path.join(SDK, 'fpga_libs', 'fpga_pci'), [], []
    for n, more, src in (('sysfs', [*red, '-w', '-I', pci], os.path.join(pci, 'fpga_pci_sysfs.c')), ('log', ['-w'], os.path.join(SDK, 'utils', 'log.c')),
                         ('io', ['-w'], os.path.join(SDK, 'utils', 'io.c')), ('fake', STRICT, os.path.join(st, 'fake_sdk.c')),
                         ('xs', ['-std=c11', *red, *STRICT], os.path.join(SHELL, 'host', 'exchange_platform.c')),
                         *((n, ['-std=c11', *red, *STRICT], os.path.join(HOST, n + '.c')) for n in OURS),
                         ('test', ['-std=c11', *red, *STRICT, '-I', st, '-I', HOST], os.path.join(TESTS, 'platform_test.c'))):
        objects.append(os.path.join(to, n + '.o'))
        jobs.append(pool.submit(must, [*cc, *more, '-c', src, '-o', objects[-1]], 'platform test: ' + n))
    for j in jobs:
        j.result()
    exe = os.path.join(to, 'platform_test')
    must(['gcc', '-fsanitize=address,undefined', '-Wl,--wrap=fpga_dma_mem_map,--wrap=fpga_dma_mem_unmap', *objects, '-lpthread', '-o', exe], 'platform test: link')
    names = re.findall(r'CASE\((\w+)\)', re.sub('#define.*', '', open(os.path.join(TESTS, 'platform_test.c')).read()))

    def one(n):
        with tempfile.TemporaryDirectory() as d:
            r, t = run([exe, d, n], timeout=200)
        return n, r == 0 and f'ok    platform: {n}' in t, t[-600:]
    res = list(pool.map(one, names))
    return [(f'the platform with one listed FPGA and 1-7 fakes on the fake SDK, {len(names)} cases, with ASan and UBSan', all(p for _n, p, _t in res),
             '; '.join(f'{n}: {t}' for n, p, t in res if not p))]


def peers(pool, quick):
    copy = os.path.join(BUILD, 'bench-source')
    patches.exchange_bench(copy)
    ex = [os.path.join(EXCHANGE, 'rtl', f'fnxs_{n}.sv') for n in ('exchange', 'send', 'receive')]
    shell = [*(os.path.join(SHELL, 'rtl', f'exchange_{n}.sv') for n in ('shell', 'ocl_tap', 'skid')), os.path.join(SHELL, 'tests', 'bench_top.sv')]
    os.makedirs(BUILD, exist_ok=True)
    obj = os.path.join(BUILD, 'peers.o')
    must(['gcc', '-std=c11', '-O2', '-msse4.2', *STRICT, '-c', os.path.join(HOST, 'peers.c'), '-o', obj], 'peers.c')

    def build(x):
        through, pos0 = x
        to = os.path.join(BUILD, f'peers-{"shell" if through else "direct"}-{pos0}')
        inc = [os.path.join(copy, 'bench'), os.path.join(SHELL, 'tests')] if through else [os.path.join(EXCHANGE, 'bench')]
        must(['verilator', '--cc', '--exe', '--build', '-j', '2', '--x-assign', 'unique', '--x-initial', 'unique', '-Wno-fatal', '-O3', f"-GPOS0=24'h{pos0}",
              '-I' + os.path.join(EXCHANGE, 'rtl'), '--top-module', 'bench_top' if through else 'fnxs_exchange', '--Mdir', to, '-CFLAGS',
              f'-O2 -std=c++17 -msse4.2 -DPOS0=0x{pos0} {"-DSHELL " if through else ""}' + ' '.join('-I' + i for i in (*inc, HOST)),
              *ex, *(shell if through else []), os.path.join(HERE, 'bench', 'peers_bench.cpp'), obj, '-o', 'bench'], f'peers bench {x}')
        return os.path.join(to, 'bench')
    kinds = [(False, '000000'), (True, 'FFFE00')] if quick else [(s, p) for s in (False, True) for p in ('000000', 'FFFE00')]
    exe = dict(zip(kinds, pool.map(build, kinds)))
    out, each, parts = [], 10 if quick else 60, 1 if quick else 4
    for k in kinds:
        where = ('through exchange_shell' if k[0] else 'the exchange module alone') + (', counters about to wrap' if k[1] != '000000' else '')
        a = [pool.submit(run, [exe[k], 'random', str(i * each), str(each)]) for i in range(parts)]
        b = [(c, pool.submit(run, [exe[k], 'case', c])) for c in CASES]
        texts = [x.result() for x in a]
        n = [re.search(r'(\d+) runs, (\d+) failed, (\d+) lots, (\d+) credits, (\d+) rereads', t) for _r, t in texts]
        good = all(n) and not any(r for r, _t in texts)
        total = [sum(int(x[i]) for x in n) for i in range(1, 6)] if all(n) else []
        out.append((f'1 real and 1-7 fakes, {where}, random', good, '%d runs, %d failed, %d lots, %d credits, %d rereads' % tuple(total) if good else ' '.join(t for r, t in texts if r)[-900:]))
        res = [(c, *x.result()) for c, x in b]
        out.append((f'the same, {len(CASES)} cases of faults and registers', not any(r for _c, r, _t in res), ' '.join(t for _c, r, t in res if r)[-900:]))
    return out


def replay(pool, quick):
    jobs = QUICK_REPLAY if quick else REPLAY
    res = list(pool.map(lambda j: (j, *run([sys.executable, os.path.join(TESTS, 'replay_tests.py'), *j.split()])), jobs))
    return [('recorded and played again: ' + j, r == 0 and t.strip().splitlines()[-1].startswith('ok '), (t.strip().splitlines() or ['nothing'])[-1][:900].replace('ok    ', '')) for j, r, t in res]


def main():
    p = argparse.ArgumentParser()
    p.add_argument('--quick', action='store_true')
    p.add_argument('--processes', type=int, default=4)
    p.add_argument('groups', nargs='*')
    a = p.parse_args()
    if set(a.groups) - set(GROUPS):
        p.error('groups: ' + ' '.join(GROUPS))
    t0, lines, failed = time.time(), [], 0

    def say(x):
        lines.append(x)
        print(x, flush=True)
    with concurrent.futures.ThreadPoolExecutor(a.processes) as pool:
        for g in GROUPS:
            if a.groups and g not in a.groups:
                continue
            t1 = time.time()
            for name, passed, note in globals()[g](pool, a.quick):
                failed += not passed
                say(f'{"ok  " if passed else "FAIL"}  {name}' + (f': {note}' if note else ''))
            say(f'      [{g}: {time.time() - t1:.0f} s]')
    say(f'{"FAILED: " + str(failed) if failed else "ALL PASSED"} in {time.time() - t0:.0f} s with {a.processes} processes')
    if not a.groups and not a.quick:
        os.makedirs(os.path.join(HERE, 'results'), exist_ok=True)
        open(os.path.join(HERE, 'results', 'tests.txt'), 'w').write('\n'.join(lines) + '\n')
    return failed != 0


if __name__ == '__main__':
    raise SystemExit(main())
