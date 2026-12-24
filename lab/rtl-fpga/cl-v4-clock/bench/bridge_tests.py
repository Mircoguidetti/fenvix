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
os.environ.update(XCL_RTL=RTL, XCL_BUILD=BUILD)
sys.path.insert(0, os.path.join(LAB, 'cl-v4-exchange', 'bench'))
import bridge  # noqa: E402

ZERO = ('    Vfnx_cl d;\n', '    Vfnx_cl d;\n    d.write_ahead = 0;\n')
_copy = bridge.copy


def copy(to):
    _copy(to)
    p = os.path.join(to, 'banco', 'banco_ponte.cpp')
    text = bridge.make_rtl.change(open(p, encoding='utf-8').read(), [ZERO], 'banco_ponte.cpp')
    with open(p, 'w', encoding='utf-8') as f:
        f.write(text)
    # the bench of register 0x30 is taken from the folder of the module: a copy with the same change
    text = bridge.make_rtl.change(open(os.path.join(LAB, 'cl-v4-exchange', 'bench', 'reset_bench.cpp'), encoding='utf-8').read(), [(ZERO[0][2:], ZERO[1][2:].replace('\n    d.', '\n  d.'))], 'reset_bench.cpp')
    with open(os.path.join(to, 'reset_bench.cpp'), 'w', encoding='utf-8') as f:
        f.write(text)


bridge.copy = copy
old_tests, bench = bridge.old_tests, bridge.bench


def reset_exe():
    bridge.HERE = os.path.join(BUILD, 'reset')                       # where reset_exe looks for reset_bench.cpp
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
