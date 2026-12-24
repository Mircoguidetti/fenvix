#!/usr/bin/env python3
"""Every test of the exchange behind the F2 shell that runs without special hardware (docs/rtl-fpga/exchange-shell/PIANO.md §4).
   run_tests.py [--quick] [--first] [--processes 4] [group ...]     groups: lint skid tap cl host bench duration plain cores
--first: the exchange bench stops at the first wrong run (for run_faults.py). Writes results/tests.txt and results/duration.txt when it runs all of them and without --quick.
Before: `bash lab/rtl-fpga/installa.sh`, `source` its ambiente.sh, `bash lab/rtl-fpga/fase3/f2/prendi_aws_cl.sh`, and the SDK sources of aws-fpga
(commit c0671419) in $AWS_FPGA. What it builds goes to $XS_BUILD, never in the repository. The test on real huge pages is tests/huge_pages.sh."""
import argparse
import concurrent.futures
import glob
import os
import re
import shutil
import signal
import subprocess
import sys
import tempfile
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, 'tests'))
import patches  # noqa: E402

BUILD = os.environ.get('XS_BUILD', '/tmp/exchange-shell')
RTL = os.environ.get('XS_RTL', os.path.join(HERE, 'rtl'))
HOST = os.environ.get('XS_HOST', os.path.join(HERE, 'host'))
SDK = os.path.join(os.environ.get('AWS_FPGA', '/home/claude/ext/aws-fpga'), 'sdk', 'userspace')
AWS_CL = os.environ.get('AWS_FPGA_CL', '/home/claude/ext/aws-fpga-f3')
TESTS = os.path.join(HERE, 'tests')
EX_RTL = os.path.join(patches.EXCHANGE, 'rtl')
EXCHANGE = [os.path.join(EX_RTL, f'fnxs_{n}.sv') for n in ('exchange', 'send', 'receive')]
OURS = [os.path.join(RTL, f'exchange_{n}.sv') for n in ('shell', 'ocl_tap', 'skid')]
F3 = os.path.join(patches.LAB, 'fase3')
CL = [os.path.join(F3, 'rtl', 'fnx.vlt'), os.path.join(patches.LAB, 'n4-memoria', 'banco-diviso', 'rf_diviso_rete256_lutram.v'),
      *(os.path.join(F3, 'rtl', f'fnx_{n}.sv') for n in ('nodo', 'core', 'macchina', 'cl'))]
GROUPS = ('lint', 'skid', 'tap', 'cl', 'host', 'bench', 'duration', 'plain', 'cores')
os.environ['FNXS_BUILD'] = os.path.join(BUILD, 'cores')              # before anybody imports real_cores.py


def run(cmd, **k):
    r = subprocess.run(cmd, capture_output=True, text=True, **k)
    return r.returncode, r.stdout + r.stderr


def verilate(name, top, sources, main, *more):
    to = os.path.join(BUILD, name)
    shutil.rmtree(to, ignore_errors=True)
    os.makedirs(BUILD, exist_ok=True)
    r, t = run(['verilator', '--cc', '--exe', '--build', '-j', '2', '--x-assign', 'unique', '--x-initial', 'unique', '-Wno-fatal', '-O3', '--top-module', top, '--Mdir', to,
                *more, *sources, main, '-o', 'bench'])
    if r:
        raise SystemExit(f'{name} does not build:\n' + '\n'.join([x for x in t.splitlines() if 'rror' in x][:20]))
    return os.path.join(to, 'bench')


# ------------------------------------------------------------------ one function per group: a list of (name, passed, note)
def lint(pool, quick):
    out = []
    r, t = run(['verilator', '--lint-only', '-Wall', '-I' + EX_RTL, '--top-module', 'exchange_shell', *OURS, *EXCHANGE])
    out.append(('verilator --lint-only -Wall on exchange_shell', r == 0 and '%Warning' not in t, t[-400:] if r else 'no warnings'))
    top = os.path.join(BUILD, 'integration_top.sv')
    os.makedirs(BUILD, exist_ok=True)
    r, t = run([sys.executable, os.path.join(TESTS, 'integration_top.py'), top])
    if r == 0:
        r, t = run(['verilator', '--lint-only', '-Wno-fatal', '--top-module', 'fnx_cl_f2', '-I' + EX_RTL, *(f'-I{os.path.join(AWS_CL, *d.split("/"))}' for d in (
            'hdk/common/shell_stable/design/interfaces', 'hdk/cl/examples/CL_TEMPLATE/design')), '-I' + os.path.join(F3, 'f2'), *CL, *EXCHANGE, *OURS,
            os.path.join(AWS_CL, 'hdk/common/shell_stable/design/sh_ddr/sh_ddr.stub.sv'), top])
    ours = [x for x in t.splitlines() if re.match('%(Warning|Error)', x) and not re.search('sh_ddr.stub.sv|cl_ports.vh|n4-memoria', x)]
    out.append(('the F2 top of phase 3 with the exchange in it, on the cl_ports.vh of AWS', r == 0 and not ours, '; '.join(ours[:3]) or 'no warnings in our files'))
    for name, cmd in (('C11', ['gcc', '-std=c11', '-x', 'c']), ('C++17', ['g++', '-std=c++17', '-x', 'c++'])):
        r, t = run([*cmd, '-Wall', '-Wextra', '-Werror', '-fsyntax-only', os.path.join(HOST, 'exchange_platform.h')])
        out.append((f'exchange_platform.h in {name}', r == 0, t[-300:]))
    r, t = run(['bash', '-n', os.path.join(HOST, 'prepare_machine.sh')])
    out.append(('prepare_machine.sh: syntax', r == 0, t))
    return out


def seeds(pool, exe, label, first, total, step):
    jobs = [(s, min(step, first + total - s)) for s in range(first, first + total, step)]
    return pool.map(lambda j: run([exe, *label, str(j[0]), str(j[1])]), jobs)


def small(name, exe, jobs):
    bad = [x for r, t in jobs for x in t.splitlines() if x.startswith('FAIL')] + [t for r, t in jobs if r and 'FAIL' not in t]
    v = [[int(x) for x in re.findall(r'\d+', t.splitlines()[-1])] for r, t in jobs if t]
    return [(name, not bad, bad[0] if bad else v)]


def skid(pool, quick):
    exe = verilate('skid', 'exchange_skid', [OURS[2]], os.path.join(TESTS, 'skid_bench.cpp'), '-GW=16', '-CFLAGS', '-O2 -std=c++17')
    r = small('exchange_skid', exe, list(seeds(pool, exe, [], 0, 100 if quick else 1000, 250)))
    return [(n, p, v if not p else f'{sum(x[0] for x in v)} runs, {sum(x[2] for x in v)} beats') for n, p, v in r]


def tap(pool, quick):
    exe = verilate('tap', 'exchange_ocl_tap', [OURS[1]], os.path.join(TESTS, 'tap_bench.cpp'), '-CFLAGS', '-O2 -std=c++17')
    r = small('exchange_ocl_tap', exe, list(seeds(pool, exe, [], 0, 200 if quick else 4000, 50 if quick else 1000)))
    return [(n, p, v if not p else f'{sum(x[0] for x in v)} runs, {sum(x[2] for x in v)} writes, {sum(x[3] for x in v)} reads; a read under a flood of writes '
             f'waits at most {max(x[4] for x in v)} cycles') for n, p, v in r]


def cl(pool, quick):
    exe = verilate('cl', 'cl_top', [*CL, *EXCHANGE, *OURS, os.path.join(TESTS, 'cl_top.sv')], os.path.join(TESTS, 'cl_bench.cpp'), '-I' + EX_RTL, '-CFLAGS', '-O2 -std=c++17')
    r = small('the phase 3 CL behind exchange_shell, against the CL alone', exe, list(pool.map(lambda s: run([exe, str(s), '20000']), range(1, 2 if quick else 5))))
    return [(n, p, v if not p else f'{sum(x[0] for x in v)} accesses, 0 different') for n, p, v in r]


def host(pool, quick):
    to = os.path.join(BUILD, 'host')
    shutil.rmtree(to, ignore_errors=True)
    os.makedirs(to)
    cc = ['gcc', '-g', '-O1', '-fsanitize=address,undefined', '-fno-sanitize-recover=undefined', '-I', os.path.join(SDK, 'include')]
    red = ['-include', os.path.join(TESTS, 'redirect.h')]
    strict = ['-Wall', '-Wextra', '-Werror']
    pci = os.path.join(SDK, 'fpga_libs', 'fpga_pci')
    out = []
    for n, cmd in (('sysfs', [*red, '-w', '-I', pci, os.path.join(pci, 'fpga_pci_sysfs.c')]), ('log', ['-w', os.path.join(SDK, 'utils', 'log.c')]),
                   ('io', ['-w', os.path.join(SDK, 'utils', 'io.c')]), ('platform', ['-std=c11', *red, *strict, os.path.join(HOST, 'exchange_platform.c')]),
                   ('fake', [*strict, os.path.join(TESTS, 'fake_sdk.c')]), ('test', [*red, *strict, '-I', HOST, os.path.join(TESTS, 'host_test.c')])):
        r, t = run([*cc, *cmd, '-c', '-o', os.path.join(to, n + '.o')])
        if r:
            return [('host test: build of ' + n, False, t[-800:])]
    exe = os.path.join(to, 'host_test')
    r, t = run(['gcc', '-fsanitize=address,undefined', *glob.glob(to + '/*.o'), '-lpthread', '-o', exe])
    if r:
        return [('host test: link', False, t[-800:])]
    names = re.findall(r'CASE\((\w+)\)', re.sub('#define.*', '', open(os.path.join(TESTS, 'host_test.c')).read()))

    def one(n):
        with tempfile.TemporaryDirectory() as d:
            p = subprocess.Popen([exe, d, n], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, start_new_session=True)
            try:
                t, r = p.communicate(timeout=120)[0], p.returncode
            except subprocess.TimeoutExpired:
                os.killpg(p.pid, signal.SIGKILL)       # the programs it started too: they hold the pipe
                t, r = p.communicate()[0] + 'no end after 120 s', 1
            return n, r == 0 and f'ok    host: {n}' in t, '' if r == 0 else t[-600:]
    res = list(pool.map(one, names))
    out.append((f'exchange_platform.c on the fake machine, {len(names)} cases, with ASan and UBSan', all(p for _n, p, _t in res),
                '; '.join(f'{n}: {t}' for n, p, t in res if not p)))
    # the whole real SDK, nothing fake: it builds, it links, and on a machine without FPGAs it says so
    main = os.path.join(to, 'main.c')
    patches.write(main, '#include "exchange_platform.h"\n#include <stdio.h>\nint main(void) { struct xs_machine m; struct xs_config c = {.fpgas = 1, '
                  f'.lock_path = "{to}/link.lock"' '}; int r = xs_open(&m, &c); puts(m.error); return r != -1; }\n')
    real = [x for d in ('fpga_libs/fpga_mgmt', 'fpga_libs/fpga_pci', 'fpga_libs/fpga_dma', 'fpga_libs/fpga_clkgen', 'utils')
            for x in glob.glob(os.path.join(SDK, d, '*.c')) if not re.search('sh_dpi|kmsg', x)]
    r, t = run(['gcc', '-w', '-I', os.path.join(SDK, 'include'), *(f'-I{os.path.join(SDK, "fpga_libs", d)}' for d in ('fpga_mgmt', 'fpga_pci', 'fpga_clkgen')), '-I', HOST,
                main, os.path.join(HOST, 'exchange_platform.c'), *real, '-lrt', '-lpthread', '-o', os.path.join(to, 'real')])
    if r == 0:
        r, t = run([os.path.join(to, 'real')])
    out.append(('exchange_platform.c with the whole real SDK, on a machine without FPGAs', r == 0 and 'cannot list the FPGAs' in t, t.strip().splitlines()[-1] if t else ''))
    return out


def exchange_bench(pool):
    copy = os.path.join(BUILD, 'bench-source')
    patches.exchange_bench(copy)
    build = lambda x: verilate('bench-' + x[0], 'bench_top', [*EXCHANGE, *OURS, os.path.join(TESTS, 'bench_top.sv')], os.path.join(copy, 'bench', 'bench.cpp'),
                               f"-GPOS0=24'h{x[1]}", '-I' + EX_RTL, '-CFLAGS', f'-O2 -std=c++17 -msse4.2 -DPOS0=0x{x[1]} -I{TESTS}')
    return dict(zip('np', pool.map(build, (('n', '000000'), ('p', 'FFFE00')))))


def bench(pool, quick):
    """the families and the 43 direct cases of scambio-pcim/all_tests.py, same seeds and numbers"""
    sys.path.insert(0, patches.EXCHANGE)
    import all_tests
    exe = exchange_bench(pool)
    jobs = [(c, 'direct', n, 1) for c in 'np' for n in range(1, all_tests.N_DIRECT + 1)]
    jobs += [(c, f, s, min(q, s0 + n - s)) for c, f, s0, n, q in all_tests.RANDOM for n in [max(q, n // 10) if quick else n] for s in range(s0, s0 + n, q)]
    total, bad, wrong = {}, {}, []

    def one(x):
        if FIRST and wrong:
            return None
        r, t = run([exe[x[0]], x[1], str(x[2]), str(x[3])])
        if r:
            wrong.append(x)
        return r, t
    for (c, f, s, n), done in zip(jobs, pool.map(one, jobs)):
        if done is None:
            continue
        r, t = done
        m = re.search(r'(\d+) runs, (\d+) wrong, (\d+) cycles, (\d+) lots, (\d+) credits, (\d+) rereads', t)
        v = [int(x) for x in m.groups()] if m else [n, n, 0, 0, 0, 0]
        k = ('direct cases' if f == 'direct' else f) + (', positions about to wrap' if c == 'p' else '')
        total[k] = [x + y for x, y in zip(total.get(k, [0] * 6), v)]
        bad.setdefault(k, []).extend(x for x in t.splitlines() if x.startswith('FAIL') or not m)
    return [(f'exchange bench through exchange_shell, {k}', v[1] == 0, f'{v[0]} runs, {v[1]} wrong, {v[2]} cycles, {v[3]} lots, {v[4]} credits, {v[5]} rereads'
             + ''.join('\n    ' + x for x in bad[k][:3])) for k, v in total.items()]


def duration(pool, quick):
    """scambio-pcim's `duration` with and without exchange_shell: same seeds, same latencies"""
    sys.path.insert(0, patches.EXCHANGE)
    import all_tests
    exe = os.path.join(BUILD, 'bench-n', 'bench')
    if not os.path.exists(exe):
        exe = exchange_bench(pool)['n']
    plain = os.path.join(BUILD, 'without')
    r, t = run(['bash', os.path.join(patches.EXCHANGE, 'build.sh'), plain])
    if r:
        return [('duration: build', False, t)]
    lines, ok = [], True
    with tempfile.TemporaryDirectory() as d:
        jobs = []
        for name, path in (('Rocket, 64 cores, k 96 (A2-k96-a-a0.txt)', all_tests.A2), ('lr10 (compila-10x10-senza-morti-k266.txt)', all_tests.LR10)):
            f = os.path.join(d, os.path.basename(path))
            with open(f, 'w') as g:
                g.write('\n'.join(x.split(' ', 1)[1].strip() for x in open(path) if x.startswith('coppie_da_')))
            jobs += [(name, w, k, x, f) for k, x in (('1', '0'), ('1.5', '101')) for w in ('without', 'with')]
        rows = {}
        for (name, w, k, x, _f), (r, t) in zip(jobs, pool.map(lambda j: run([exe if j[1] == 'with' else os.path.join(plain, 'bench'), 'duration', j[2], j[3], j[4], '3' if quick else '10']), jobs)):
            ok &= r == 0 and 'FAIL' not in t
            lines += [f'# {name}, {w} exchange_shell', *t.splitlines()]
            for y in t.splitlines():
                m = re.match(r'(.+?)\s+total\s+(\d+)-\s*(\d+) \(mean\s+(\d+)\)', y)
                if m:
                    rows.setdefault((name.split(',')[0].split(' ')[0], k, m[1]), {})[w] = [int(m[i]) for i in (2, 3, 4)]
    out = [(f'duration: {n}, k {k}: {what}', len(v) == 2, ' -> '.join(f'{v[w][0]}-{v[w][1]} (mean {v[w][2]})' for w in ('without', 'with') if w in v) + ' cycles')
           for (n, k, what), v in rows.items() if 'FPGA' in what]
    if not quick:
        global DURATION
        DURATION = lines
    return out + [('duration: every run right', ok, '')]


DURATION, FIRST = [], False


def real_cores(shell, quick, processes):
    import cores
    sys.path.insert(0, patches.EXCHANGE)
    import all_tests
    jobs = [(shell, q, s) for q, n in all_tests.REAL for s in range(max(4, n // 10) if quick else n)]
    total, bad = {}, []
    with concurrent.futures.ProcessPoolExecutor(processes) as e:
        for q, s, c, err in e.map(cores.one, jobs):
            v = total.setdefault(q, [0] * 6)
            for i, x in enumerate((c.get('programmi', 0), c.get('saltati', 0), err is not None, c.get('cicli', 0), c.get('lotti', 0), c.get('rereads', 0))):
                v[i] += x
            if err:
                bad.append(f'{q} {s}: {err}')
    what = 'v4 cores (HR = 1, DT = 2) ' + ('through exchange_shell and exchange_platform.c' if shell else 'on the exchange alone')
    names = {'circuits': 'circuits', 'dense': 'dense', 'crashes': 'host crashes', 'starts': 'starts', 'outputs': 'outputs', 'inputs': 'inputs'}
    out = [(f'{what}, {names[q]}', v[2] == 0, f'{v[0]} programs, {v[1]} skipped (they do not compile for these sizes), {v[2]} wrong, {v[3]} cycles, {v[4]} lots with the host, {v[5]} rereads')
           for q, v in total.items() if q in names]
    v = total['no rst']
    out.append((f'{what}: the fault "no core reset after a crash"', v[2] == 0, f'seen {v[0]} times of {v[0] + v[2]}'))
    n = [sum(v[i] for q, v in total.items() if q in names) for i in range(3)]
    return out + [(f'{what}, in all', not bad, f'{n[0]} programs, {n[2]} wrong, {n[1]} skipped' + ''.join('\n    ' + x for x in bad[:4]))]


def main():
    p = argparse.ArgumentParser()
    p.add_argument('--quick', action='store_true')
    p.add_argument('--first', action='store_true')
    p.add_argument('--processes', type=int, default=4)
    p.add_argument('groups', nargs='*')
    a = p.parse_args()
    if set(a.groups) - set(GROUPS):
        p.error('groups: ' + ' '.join(GROUPS))
    global FIRST
    FIRST = a.first
    t0, lines, failed = time.time(), [], 0

    def say(x):
        lines.append(x)
        print(x, flush=True)
    with concurrent.futures.ThreadPoolExecutor(a.processes) as pool:
        for g in GROUPS:
            if a.groups and g not in a.groups:
                continue
            t1 = time.time()
            res = real_cores(g == 'cores', a.quick, a.processes) if g in ('plain', 'cores') else globals()[g](pool, a.quick)
            for name, passed, note in res:
                failed += not passed
                say(f'{"ok  " if passed else "FAIL"}  {name}' + (f': {note}' if note else ''))
            say(f'      [{g}: {time.time() - t1:.0f} s]')
    say(f'{"FAILED: " + str(failed) if failed else "ALL PASSED"} in {time.time() - t0:.0f} s with {a.processes} processes')
    if not a.groups and not a.quick and not a.first:
        os.makedirs(os.path.join(HERE, 'results'), exist_ok=True)
        open(os.path.join(HERE, 'results', 'tests.txt'), 'w').write('\n'.join(lines) + '\n')
        open(os.path.join(HERE, 'results', 'duration.txt'), 'w').write('\n'.join(DURATION) + '\n')
    return failed != 0


if __name__ == '__main__':
    raise SystemExit(main())
