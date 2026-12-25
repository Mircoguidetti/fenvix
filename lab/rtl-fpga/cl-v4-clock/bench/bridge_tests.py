"""The bridge: the tests of cl-v4-exchange/bench/bridge.py on ours (its two new ports: one not looked at, the other 0), and the starts with PCIS
writes under way on two clocks (start_pcis.cpp). The false machine is the one of core-v4-shell, with the changes of bridge.py."""
import os
import re
import shutil
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..'))
LAB = os.path.normpath(os.path.join(ROOT, '..'))
RTL = os.environ.get('FNXK_RTL', os.path.join(ROOT, 'rtl'))
BUILD = os.path.join(os.environ.get('FNXK_BUILD', '/tmp/cl-v4-clock'), 'bridge')
os.environ['XCL_BUILD'] = BUILD
os.environ.pop('XCL_RTL', None)
sys.path.insert(0, os.path.join(LAB, 'cl-v4-exchange', 'bench'))
import bridge  # noqa: E402

ZERO = ('    Vfnx_cl d;\n', '    Vfnx_cl d;\n    d.write_ahead = 0;\n')
PHASE3 = ("FASE3 = os.path.join(QUI, '..', 'fase3')", f'FASE3 = {os.path.join(LAB, "fase3")!r}')
_change = bridge.make_rtl.change


class Rtl:
    """in the place of cl-v4-exchange/make_rtl.py for bridge.py: the bridge of this CL"""
    file = staticmethod(lambda name, _rtl: os.path.join(RTL, name))


def copy(to):
    """what the tests of the bridge use, in `to`, with the new input at 0"""
    shell = os.path.join(LAB, 'core-v4-shell')
    os.makedirs(os.path.join(to, 'banco'), exist_ok=True)
    for old, new, changes in ((os.path.join(shell, 'prove_ponte.py'), 'prove_ponte.py', [PHASE3]), (os.path.join(shell, 'banco', 'macchina_finta.sv'), 'banco/macchina_finta.sv', []),
                              (os.path.join(shell, 'banco', 'banco_ponte.cpp'), 'banco/banco_ponte.cpp', [ZERO]),
                              (os.path.join(LAB, 'cl-v4-exchange', 'bench', 'reset_bench.cpp'), 'reset_bench.cpp', [tuple(re.sub('(?m)^    ', '  ', x) for x in ZERO)])):
        with open(os.path.join(to, new), 'w', encoding='utf-8') as f:
            f.write(_change(open(old, encoding='utf-8').read(), changes, old))


bridge.make_rtl = Rtl
bench = bridge.bench


def old_tests(args=()):
    bridge.SHELL = os.path.join(BUILD, 'bridge')
    copy(bridge.SHELL)
    os.environ['FNX4CL_RTL'] = RTL
    return bridge.old_tests(args)


def reset_exe():
    bridge.HERE = bridge.SHELL = os.path.join(BUILD, 'reset')        # where reset_exe looks for reset_bench.cpp and for the false machine
    copy(bridge.HERE)
    return bridge.reset_exe()


def start_exe():
    to = os.path.join(BUILD, 'start')
    shutil.rmtree(to, ignore_errors=True)
    copy(to)
    ours = [os.path.join(RTL, f) for f in ('fnxk_cross.sv', 'fnxk_control.sv', 'fnxk_flush.sv', 'fnxk_crossing.sv', 'fnx4_cl.sv')]
    r = subprocess.run(['verilator', '--cc', '--exe', '--build', '-j', '4', '-Mdir', os.path.join(to, 'obj'), '--top-module', 'start_pcis', '-DFNXK_JITTER', '-Wno-fatal', '--x-assign', 'unique',
                        '--x-initial', 'unique', '-O3', '-CFLAGS', '-O2', *ours, os.path.join(LAB, 'exchange-shell', 'rtl', 'exchange_ocl_tap.sv'), os.path.join(to, 'banco', 'macchina_finta.sv'),
                        os.path.join(HERE, 'start_pcis.sv'), os.path.join(HERE, 'start_pcis.cpp')], capture_output=True, text=True)
    if r.returncode:
        raise RuntimeError('the bench of the starts does not build:\n' + re.sub(r'(?m)^%Warning[^\n]*\n', '', r.stderr)[-3000:])
    return os.path.join(to, 'obj', 'Vstart_pcis')
