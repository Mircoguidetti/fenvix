"""K0: builds, tests and measures cocotb in front of PicoRV32, chip in Verilator and chip behind the hand-written shell of
g0-u0.

Usage (Python of the environment with cocotb 2.0.1; rerun.sh prepares it):
  python k0.py build WORK PINNED    PINNED = copy of the branch at commit 7e39d9e0
  python k0.py test WORK            P1-P10 of docs/rtl-fpga/cocotb-k0/PIANO.md; exits with 1 if one is not as expected
  python k0.py measure WORK         timed runs, one at a time: WORK/measures.csv; exits with 3 if they are scattered
WORK is already prepared by g0-u0/guscio/prepara_pico.py. cocotb, Verilator and the shell are used as they are.
"""
import concurrent.futures
import csv
import json
import os
import pickle
import subprocess
import sys
import time
import xml.etree.ElementTree as ET

from cocotb_tools.runner import get_runner

import bench

ALL_BITS = '05a0b1b32028b015'        # g0-u0/risultati/traccia.txt: chip in Verilator, SystemVerilog bench
ALL_BITS_INSTR = 'b642092267ecad95'  # same file, shell with a wrong mem_instr
SUBTLE = 'cc24953d101cd4ef'          # g0-u0/risultati/prove_rotte.txt: shell with a wrong mem_valid
# same file, shell with late outputs: it stops at the limit after making these accesses, not because of a dead chip
BROKEN = 'no trap in 1000000 cycles; accesses 326412, writes 683, fingerprint 7b7be821e2cf026e'
CHANGES = 307385                     # cycles in which mem_valid changes (reviews of the plan, round 1)
SHELLS = {'shell': None, 'broken': 'GUSCIO_ROTTO', 'subtle': 'GUSCIO_SOTTILE', 'instr': 'GUSCIO_ISTR'}
WARNINGS = ['-Wno-fatal', '-Wno-lint', '-Wno-style']  # as in costruisci.sh
# variant -> (executable, cocotb test or None for the SystemVerilog bench, repetitions)
MEASURES = {'rtl-plain': ('rtl', None, 5), 'rtl-base': ('rtl', None, 5), 'rtl-bench': ('rtl', 'bench', 5),
            'rtl-falling': ('rtl', 'bench_falling', 5), 'rtl-clock_only': ('rtl', 'clock_only', 5),
            'rtl-empty': ('rtl', 'empty', 5), 'pure': (None, None, 5), 'rtl-bench_ts0': ('rtl', 'bench', 3),
            'shell-base': ('shell', None, 3), 'shell-bench': ('shell', 'bench', 3), 'shell-clock_only': ('shell', 'clock_only', 3)}


def build(work, pinned):
    g0 = os.path.join(pinned, 'lab/rtl-fpga/g0-u0')
    pico = os.path.join(os.environ['FNX_STRUMENTI'], 'src-picorv32/picorv32.v')
    shell = os.path.join(g0, 'guscio/guscio_pico.sv')
    # libmotore.so and the SystemVerilog bench without the options of cocotb: the script of G0 as it is
    subprocess.run(['bash', os.path.join(g0, 'costruisci.sh'), work, 'rtl-base'], check=True)
    c_shell = [os.path.join(g0, 'guscio/guscio_pico.cpp'), '-CFLAGS', f'-I{work}', '-LDFLAGS', f'-L{work}',
               '-LDFLAGS', '-lmotore', '-LDFLAGS', f'-Wl,-rpath,{work}']
    # same bench, with the options that cocotb adds (runner.py, class Verilator)
    for name, chip, c in (('rtl', pico, []), ('shell', shell, c_shell)):
        cmd = ['verilator', *WARNINGS, '--binary', '-j', str(os.cpu_count()), '--vpi', '--public-flat-rw',
               '--top-module', 'tb', '-Mdir', os.path.join(work, f'obj-vpi-{name}'),
               os.path.join(g0, 'uvm-pico/tb_base.sv'), chip, *c]
        with open(os.path.join(work, f'build-vpi-{name}.log'), 'w') as f:
            subprocess.run(cmd, check=True, stdout=f, stderr=subprocess.STDOUT)
    for name in ('rtl', *SHELLS):
        broken = ['-CFLAGS', f'-D{SHELLS[name]}'] if SHELLS.get(name) else []
        get_runner('verilator').build(
            sources=[pico if name == 'rtl' else shell], hdl_toplevel='picorv32', timescale=('1ns', '1ps'),
            build_args=WARNINGS + ([] if name == 'rtl' else c_shell + broken),
            build_dir=os.path.join(work, f'coco-{name}'), log_file=os.path.join(work, f'build-coco-{name}.log'))
        print(f'coco-{name}: built', flush=True)


def run(work, executable, test, name=None, fnxm=True, inertial='1'):
    """One cocotb test in its own process. Returns seconds, error (None = passed), outcome written by the test, log.

    The judgement comes from results.xml read here: get_results also counts the tests left out by the filter.
    """
    d = os.path.join(work, 'runs', name or f'{executable}-{test}')
    os.makedirs(d, exist_ok=True)
    f_outcome, f_xml, f_log = (os.path.join(d, x) for x in ('outcome.json', 'results.xml', 'run.log'))
    for f in (f_outcome, f_xml, f_log):
        if os.path.exists(f):
            os.remove(f)
    environment = {'K0_OUTCOME': f_outcome, 'K0_FIRMWARE': os.path.join(work, 'firmware.hex'),
                   'K0_RECORDED': os.path.join(work, 'recorded.pkl'), 'COCOTB_TRUST_INERTIAL_WRITES': inertial,
                   'K0_CLOCK': 'gpi' if inertial == '1' else 'py'}
    code = (
        'import sys; from cocotb_tools.runner import get_runner; get_runner("verilator").test('
        'test_module="test_pico", hdl_toplevel="picorv32", hdl_toplevel_lang="verilog", build_dir=sys.argv[1], '
        'test_dir=sys.argv[2], results_xml=sys.argv[3], log_file=sys.argv[4], test_filter=sys.argv[5], '
        'plusargs=sys.argv[6:])')
    cmd = [sys.executable, '-c', code, os.path.join(work, f'coco-{executable}'), d, f_xml, f_log, rf'\.{test}$']
    if fnxm:
        cmd.append(f'+FNXM={work}/pico.fnxm')
    here = os.path.dirname(os.path.abspath(__file__))
    t0 = time.perf_counter()
    p = subprocess.run(cmd, env={**os.environ, **environment, 'PYTHONPATH': here}, capture_output=True, text=True)
    seconds = time.perf_counter() - t0
    log = open(f_log).read() if os.path.exists(f_log) else ''
    outcome = json.load(open(f_outcome)) if os.path.exists(f_outcome) else {}
    return seconds, judge(f_xml, test, p.returncode), outcome, log + p.stdout + p.stderr


def judge(f_xml, test, code):
    if not os.path.exists(f_xml):
        return f'no results.xml, exit code {code}'
    try:
        cases = [c for c in ET.parse(f_xml).iter('testcase') if c.find('skipped') is None]
    except ET.ParseError as e:
        return f'results.xml is not readable: {e}'
    if [c.get('name') for c in cases] != [test]:
        return f'tests run {[c.get("name") for c in cases]}, asked for {test}'
    for kind in ('failure', 'error'):
        x = cases[0].find(kind)
        if x is not None:
            return ' '.join([x.get('error_type') or '', x.get('error_msg') or x.get('message') or '', x.text or '']).strip()
    return f'exit code {code}' if code else None


def test_all(work):
    right = bench.EXPECTED
    runs = {(e, t): {} for e in ('rtl', 'shell') for t in ('bench', 'bench_falling', 'trace', 'probe', 'probe_late')}
    runs.update({('broken', 'bench'): {}, ('subtle', 'bench'): {}, ('instr', 'trace'): {}, ('rtl', 'count_clock'): {},
                 ('rtl', 'no_such_test'): {}, ('rtl', 'record'): {},
                 ('shell', 'bench', 'ts0'): {'name': 'shell-bench_ts0', 'inertial': '0'},
                 ('shell', 'empty'): {'name': 'shell-without_fnxm', 'fnxm': False},
                 ('rtl', 'empty'): {'name': 'rtl-without_fnxm', 'fnxm': False}})
    # the runs are independent and nothing is timed here: one per core
    with concurrent.futures.ThreadPoolExecutor(os.cpu_count()) as ex:
        done = {c: ex.submit(run, work, *c[:2], **options) for c, options in runs.items()}
        res = {c: f.result() for c, f in done.items()}
    lines, everything = [], True

    def check(name, ok, text):
        nonlocal everything
        everything &= bool(ok)
        lines.append(f'{name}: {"OK" if ok else "NOT AS EXPECTED"}; {text}')

    def passes(*c, **expected):
        _, error, outcome, _ = res[c]
        expected = {**right, **expected}
        ok = error is None and all(outcome.get(n) == v for n, v in expected.items())
        return ok, f'{" ".join(c)}: {error or "passed"}; ' + ', '.join(f'{n} {outcome.get(n)!r}' for n in expected)

    for p, e in (('P1', 'rtl'), ('P2', 'shell')):
        for t in ('bench', 'bench_falling'):
            check(p, *passes(e, t))
    check('P2', *passes('shell', 'bench', 'ts0', clock='py'))
    error = res['broken', 'bench'][1]
    check('P3', error and BROKEN in error, f'broken bench: {error}')
    error, outcome = res['subtle', 'bench'][1:3]
    only = {**right, 'fingerprint': SUBTLE}
    check('P4', error and 'K0 ERROR: fingerprint' in error and all(outcome.get(n) == v for n, v in only.items()),
          f'subtle bench: {error.splitlines()[0] if error else "passed"}')
    check('P5', *passes('rtl', 'trace', all_bits=ALL_BITS))
    check('P5', *passes('shell', 'trace', all_bits=ALL_BITS))
    check('P6', *passes('instr', 'trace', all_bits=ALL_BITS_INSTR))
    for e in ('rtl', 'shell'):
        check('P7', *passes(e, 'probe', old=CHANGES, new=0))
        check('P7', *passes(e, 'probe_late', old=0, new=CHANGES))
    error = res['rtl', 'no_such_test'][1]
    check('P8', error and 'tests run []' in error, f'rtl no_such_test: {error}')
    _, error, _, log = res['shell', 'empty']
    check('P9', error and 'guscio: manca +FNXM=programma.fnxm' in log, f'shell without +FNXM: {error}')
    error = res['rtl', 'empty'][1]
    check('P9', error is None, f'rtl without +FNXM: {error or "passed"}')
    # the same for the two executables with the SystemVerilog bench, which are used only by the measurement
    error = run_base(work, 'shell-base', 'shell', fnxm=False)[1]
    check('P9', error and 'guscio: manca +FNXM=programma.fnxm' in error, 'shell-base without +FNXM: it stops')
    error = run_base(work, 'rtl-base', 'rtl', fnxm=False)[1]
    check('P9', error is None, f'rtl-base without +FNXM: {error or "passed"}')
    _, error, outcome, _ = res['rtl', 'count_clock']
    check('P10', error is None and outcome.get('edges') == right['cycles'], f'rtl count_clock: {error or "passed"}; {outcome}')
    check('record', *passes('rtl', 'record'))
    lines.append('ALL TESTS ARE AS EXPECTED' if everything else 'SOMETHING IS NOT AS EXPECTED')
    text = '\n'.join(lines) + '\n'
    open(os.path.join(work, 'tests.txt'), 'w').write(text)
    print(text, end='')
    return 0 if everything else 1


def run_base(work, variant, executable, fnxm=True):
    """The SystemVerilog bench of G0, which checks all the values by itself and writes "G0 base: OK"."""
    d = 'obj-rtl-base' if variant == 'rtl-plain' else f'obj-vpi-{executable}'
    cmd = [os.path.join(work, d, 'Vtb'), f'+FIRMWARE={work}/firmware.hex']
    if fnxm:
        cmd.append(f'+FNXM={work}/pico.fnxm')
    t0 = time.perf_counter()
    p = subprocess.run(cmd, capture_output=True, text=True)
    seconds = time.perf_counter() - t0
    return seconds, None if p.returncode == 0 and 'G0 base: OK' in p.stdout else p.stdout + p.stderr


def run_pure(work):
    """Our Python by itself: bench.py with the recorded outputs, without cocotb and without a simulator."""
    with open(os.path.join(work, 'recorded.pkl'), 'rb') as f:
        outputs = pickle.load(f)
    memory = bench.read_firmware(os.path.join(work, 'firmware.hex'))
    t0 = time.perf_counter()
    b = bench.replay(outputs, memory)
    seconds = time.perf_counter() - t0
    return seconds, '; '.join(b.errors()) or None


def wait_for_free_machine():
    for _ in range(60):
        if os.getloadavg()[0] < 0.5:
            return
        time.sleep(5)
    sys.exit(f'machine busy for 5 minutes (load {os.getloadavg()[0]:.2f}): measurement not started')


def measure(work):
    wait_for_free_machine()
    times = {v: [] for v in MEASURES}
    with open(os.path.join(work, 'measures.csv'), 'w', newline='') as f:
        w = csv.writer(f, lineterminator='\n')
        w.writerow(['variant', 'repetition', 'seconds', 'inside', 'clock', 'load'])
        for r in range(1, max(n for _, _, n in MEASURES.values()) + 1):
            turn = [v for v, (_, _, n) in MEASURES.items() if r <= n]
            for v in turn if r % 2 else reversed(turn):
                executable, test, _ = MEASURES[v]
                load, inside, clock = os.getloadavg()[0], '', ''
                if v == 'pure':
                    seconds, error = run_pure(work)
                elif test is None:
                    seconds, error = run_base(work, v, executable)
                else:
                    seconds, error, outcome, _ = run(work, executable, test, name=f'measure-{v}',
                                                     inertial='0' if v.endswith('ts0') else '1')
                    inside, clock = f'{outcome.get("inside", 0):.4f}', outcome.get('clock', '')
                if error:
                    sys.exit(f'{v}, repetition {r}: the run did not pass, measurement stopped: {error}')
                times[v].append(seconds)
                w.writerow([v, r, f'{seconds:.4f}', inside, clock, f'{load:.2f}'])
                f.flush()
                print(f'{v} {r}: {seconds:.3f} s', flush=True)
    scattered = [v for v, t in times.items() if min(t) > 1 and max(t) > 1.15 * min(t)]
    if scattered:
        print('runs scattered by more than 15%:', ', '.join(f'{v} {min(times[v]):.2f}-{max(times[v]):.2f} s' for v in scattered))
    return 3 if scattered else 0


if __name__ == '__main__':
    command, folder = sys.argv[1], os.path.abspath(sys.argv[2])
    if command == 'build':
        build(folder, os.path.abspath(sys.argv[3]))
    elif command in ('test', 'measure'):
        sys.exit({'test': test_all, 'measure': measure}[command](folder))
    else:
        sys.exit(__doc__)
