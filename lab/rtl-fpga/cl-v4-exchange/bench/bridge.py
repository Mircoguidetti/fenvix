"""The bridge alone: `core-v4-shell/prove_ponte.py`, the random bench of register 0x30, and the host port of the machine (`core-v4-shell/banco/`)."""
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..'))
LAB = os.path.normpath(os.path.join(ROOT, '..'))
sys.path[:0] = [ROOT, HERE]
import make_rtl  # noqa: E402

RTL = os.environ.get('XCL_RTL')                                       # a folder whose files take the place of the real ones, for the faults
SHELL = os.path.join(LAB, 'core-v4-shell')
BUILD = os.environ.get('XCL_BUILD', '/tmp/cl-v4-exchange')


def old_tests(args=()):
    """(passed, last lines)"""
    env = dict(os.environ, PYTHONDONTWRITEBYTECODE='1', FNX4CL_RTL=os.path.dirname(make_rtl.file('fnx4_cl.sv', RTL)))
    r = subprocess.run([sys.executable, os.path.join(SHELL, 'prove_ponte.py'), *args], capture_output=True, text=True, env=env)
    return r.returncode == 0, (r.stdout + (r.stderr if r.returncode else '')).strip()


def port_exe():
    """the host port of the machine (core-v4-shell/banco/banco_porta.cpp)"""
    to = os.path.join(BUILD, 'port')
    os.makedirs(to, exist_ok=True)
    sv = [x for x in make_rtl.cl_files(RTL) if not re.search('fnx4_cl.sv|fnx_cl_f2.sv|exchange_|fnxs_', x)]
    r = subprocess.run(['verilator', '--cc', '--exe', '--build', '-j', '2', '--Mdir', os.path.join(to, 'obj'), '--top-module', 'fnx_macchina', '-Wno-fatal', '--x-assign', 'unique', '--x-initial', 'unique',
                        '-GNX=1', '-GNY=1', '-GL=4', '-GW=64', *sv, os.path.join(SHELL, 'banco', 'banco_porta.cpp')], capture_output=True, text=True)
    if r.returncode:
        raise RuntimeError('the bench of the host port does not build:\n' + r.stderr[-3000:])
    return os.path.join(to, 'obj', 'Vfnx_macchina')


def reset_exe():
    to = os.path.join(BUILD, 'reset')
    os.makedirs(to, exist_ok=True)
    r = subprocess.run(['verilator', '--cc', '--exe', '--build', '-j', '2', '--Mdir', os.path.join(to, 'obj'), '--top-module', 'fnx_cl', '-GNX=1', '-GNY=1', '-Wno-fatal', '--x-assign', 'unique',
                        '--x-initial', 'unique', '-O3', '-CFLAGS', '-O2', os.path.join(SHELL, 'banco', 'macchina_finta.sv'), make_rtl.file('fnx4_cl.sv', RTL), os.path.join(HERE, 'reset_bench.cpp')],
                       capture_output=True, text=True)
    if r.returncode:
        raise RuntimeError('the bench of register 0x30 does not build:\n' + r.stderr[-3000:])
    return os.path.join(to, 'obj', 'Vfnx_cl')


def bench(exe, seed, cycles):
    r = subprocess.run([exe, str(seed), str(cycles)], capture_output=True, text=True)
    return r.returncode == 0, r.stdout.strip() or f'rc {r.returncode}'


if __name__ == '__main__':
    if sys.argv[1:2] == ['reset']:
        e = reset_exe()
        ok = [bench(e, s, int(sys.argv[2])) for s in range(int(sys.argv[3]))]
        print('\n'.join(x for _o, x in ok))
        sys.exit(not all(o for o, _x in ok))
    good, text = old_tests(sys.argv[1:])
    print(re.sub(r'(?m)^', '  ', text))
    sys.exit(not good)
