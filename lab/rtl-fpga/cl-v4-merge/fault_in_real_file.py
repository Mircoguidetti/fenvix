#!/usr/bin/env python3
"""Do the tests look at the circuit in the real folders, or at a copy of it?   fault_in_real_file.py [--processes 2] [--save] [case ...]
In a copy of the repository, outside it, a fault goes in the REAL file and the list of hashes is written again. Then every test that reads that file
runs alone, one at a time: each must fail by itself and say what the circuit did wrong, because if one was enough another could still be reading a
frozen copy. The same tests must pass on a copy with no fault.   --save writes results/faults.txt. About 15 minutes."""
import argparse
import concurrent.futures
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
CL = 'lab/rtl-fpga/cl-v4-exchange'
sys.dont_write_bytecode = True
sys.path.insert(0, os.path.join(ROOT, CL))
import run_faults  # noqa: E402

CORE, SHELL = 'lab/rtl-fpga/core-v4/rtl/fnx4_core.sv', 'lab/rtl-fpga/core-v4-shell/rtl/'
QUICK = ['run_tests.py', '--quick', '--processes', '2']
# case: (real file, text, faulty text, what it is, tests). A test is a group of run_tests.py, or `space`, or `faults`: run_faults.py, whose copy with
# nothing changed must fail too, because it is made from the real files
CASES = {
    'core': (CORE, '[16*q +: 16] <= m_wd', '[16*(3-q) +: 16] <= m_wd', 'the quarters of a row upside down in the writes', ('model', 'pair', 'pair-e2', 'pair-k1', 'pair-k1-256', 'sizes:0', 'faults')),
    'core, queue': (CORE, 'x_testa <= xf[x_rn[XB-1:0]]', 'x_testa <= xf[x_rn[XB-1:0]] ^ 16\'d1', 'a bit of the queue of the XSENDs wrong', ('model', 'pair-e2', 'pair-k1', 'pair-k1-256')),
    'core, mailbox': (CORE, '(* ram_style = CAS_STYLE *) ', '', 'the mailbox goes where the tool wants', ('form', 'space')),
    'core, mailbox value': (CORE, 'cas_q <= cas[k_ra]', 'cas_q <= k_we && k_wa == k_ra ? (attivo ? cw_d : h_wd[15:0]) : cas[k_ra]', 'the mailbox gives the value written in that cycle', ('mailbox', 'pair-k1')),
    'core, 32,768 words': (CORE, 'RIGHE = (W + 3) / 4', 'RIGHE = W > 16384 ? 4096 : (W + 3) / 4', 'only 16,384 words, one URAM', ('wide-memory:0',)),
    'sizes': (SHELL + 'fnx4_sizes.vh', '`define FNX4_NX 8', '`define FNX4_NX 7', 'another number of cores', ('large:0',)),
    'core, memory': (CORE, '(* ram_style = "ultra" *) logic [63:0] mem [', 'logic [63:0] mem [', 'the data are not sent to the URAMs', ('space',)),
    'top, queue': (SHELL + 'fnx_cl_f2.sv', 'XF = `FNX4_XF', 'XF = 512', 'the top does not look at the length of the queue', ('form',)),
    'bridge': (SHELL + 'fnx4_cl.sv', "OCL_RST_CORE = 32'h30", "OCL_RST_CORE = 32'h2C", 'the reset of the cores at another address', ('bridge', 'reset', 'full:8')),
    'machine': (SHELL + 'fnx4_per_cl.sv', 'n_wd <= h_wd;', 'n_wd <= {h_wd[31:0], h_wd[63:32]};', 'the halves of a word exchanged', ('port', 'mirror:0')),
    'top': (SHELL + 'fnx_cl_f2.sv', 'logic [7:0]   tx_a, tx_riga', 'logic [6:0]   tx_a, tx_riga', 'a wire of the exchange too narrow', ('lint', 'mirror:0')),
}


def copy(to):
    """what git would save, as it is now"""
    names = subprocess.run(['git', '-C', ROOT, 'ls-files', '-co', '--exclude-standard', '-z', 'lab', 'docs/rtl-fpga'], capture_output=True, check=True).stdout.split(b'\0')
    names = [n for n in names if n and os.path.exists(os.path.join(ROOT.encode(), n))]
    with subprocess.Popen(['tar', 'cf', '-', '-C', ROOT, '--null', '-T', '-'], stdin=subprocess.PIPE, stdout=subprocess.PIPE) as tar, subprocess.Popen(['tar', 'xf', '-', '-C', to], stdin=tar.stdout) as out:
        tar.stdin.write(b'\0'.join(names))
        tar.stdin.close()
        assert not tar.wait() and not out.wait(), 'the copy of the repository'


def test(root, name):
    """(passed, the line that says what is wrong)"""
    env = {k: v for k, v in os.environ.items() if k != 'XCL_RTL'} | dict(XCL_BUILD=os.path.join(root, 'build', name.replace(':', '-')), PYTHONDONTWRITEBYTECODE='1')
    first = next(i for i, f in enumerate(run_faults.FAULTS) if f[0] == 'core')
    args = {'space': ['space.py'], 'faults': ['run_faults.py', str(first)]}.get(name, [*QUICK, name])
    r = subprocess.run([sys.executable, *args], cwd=os.path.join(root, CL), capture_output=True, text=True, env=env, timeout=5400)       # space.py: 12 minutes alone, more than 25 on a busy machine
    said = [x for x in r.stdout.splitlines() if x.startswith({'space': 'NOT PASSED', 'faults': 'WRONG  nothing changed'}.get(name, 'WRONG'))]
    if r.returncode and not said:
        raise RuntimeError(f'{name} stops: {(r.stdout + r.stderr)[-600:]}')
    return r.returncode == 0, re.sub(r'\s+', ' ', said[0]) if said else ''


def proof(name):
    """what a test must say, so that a circuit that does not build is not a fault seen"""
    if name == 'space':
        return r'\bcore(, fewer BRAMs)?: over the limits'
    if name == 'mailbox':
        return r'WRONG at cycle \d+, \d+ meetings before'
    return run_faults.PROOF['model'] if name == 'faults' else run_faults.PROOF.get(name, run_faults.PROOF['other'])


def case(name, build):
    """[(test, good, note)]; name None: no fault, every test must pass"""
    root = os.path.join(build, (name or 'clean').replace(' ', '-').replace(',', ''))
    os.makedirs(root)
    copy(root)
    tests = CASES[name][-1] if name else [t for t in dict.fromkeys(t for c in CASES.values() for t in c[-1])]
    if name:
        path, old, new = CASES[name][:3]
        with open(os.path.join(root, path), encoding='utf-8') as f:
            text = f.read()
        assert text.count(old) == 1, f'{name}: the text to change is there {text.count(old)} times'
        with open(os.path.join(root, path), 'w', encoding='utf-8') as f:
            f.write(text.replace(old, new))
        hashes = [sys.executable, os.path.join(root, CL, 'make_rtl.py')]
        assert subprocess.run([*hashes, '--check'], capture_output=True).returncode, f'{name}: make_rtl.py --check does not see that the real file has changed'
        subprocess.run(hashes, check=True, capture_output=True)
    out = []
    for t in tests:
        passed, said = test(root, t)
        seen = re.search(proof(t), said)
        note = said if len(said) < 260 or not seen else said[:60] + ' ... ' + said[max(60, seen.start() - 60):seen.end() + 140]
        out.append((t, passed if not name else not passed and bool(seen), note[:320] or 'passes'))
    shutil.rmtree(root)
    return out


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--processes', type=int, default=2)
    a.add_argument('--save', action='store_true')
    a.add_argument('which', nargs='*', help='clean, or ' + ', '.join(CASES))
    a = a.parse_args()
    which = [None if w == 'clean' else w for w in a.which] or [None, *CASES]
    t0, lines, good = time.time(), [], True
    with tempfile.TemporaryDirectory(prefix='cl-v4-merge-') as build, concurrent.futures.ThreadPoolExecutor(a.processes) as pool:
        for name, res in zip(which, pool.map(lambda n: case(n, build), which)):
            lines.append(f'fault in {CASES[name][0]}: {CASES[name][3]}' if name else 'no fault: every test must pass')
            lines += [f'  {"ok   " if ok else "WRONG"} {t}: {note}' for t, ok, note in res]
            good &= all(ok for _t, ok, _n in res)
            print('\n'.join(lines[-1 - len(res):]), flush=True)
    lines.append(f'{"every test sees the fault in the real file, alone" if good else "NOT PASSED"}, {time.time() - t0:.0f} s')
    print(lines[-1])
    if a.save:
        os.makedirs(os.path.join(HERE, 'results'), exist_ok=True)
        with open(os.path.join(HERE, 'results', 'faults.txt'), 'w', encoding='utf-8') as f:
            f.write('\n'.join(lines) + '\n')
    sys.exit(not good)


if __name__ == '__main__':
    main()
