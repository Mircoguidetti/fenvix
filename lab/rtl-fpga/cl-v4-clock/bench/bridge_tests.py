"""The bridge: the tests of cl-v4-exchange/bench/bridge.py, for the faults of this folder, and the starts with PCIS writes under way on two clocks
(start_pcis.cpp). The false machine is the one of core-v4-shell."""
import os
import re
import shutil
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..'))
LAB = os.path.normpath(os.path.join(ROOT, '..'))
RTL = os.environ.get('FNXK_RTL', os.path.join(LAB, 'core-v4-shell', 'rtl'))
BUILD = os.path.join(os.environ.get('FNXK_BUILD', '/tmp/cl-v4-clock'), 'bridge')
os.environ['XCL_BUILD'] = BUILD
os.environ.pop('XCL_RTL', None)
sys.path.insert(0, os.path.join(LAB, 'cl-v4-exchange', 'bench'))
import bridge  # noqa: E402


class Rtl:
    """in the place of cl-v4-exchange/make_rtl.py for bridge.py: the bridge of RTL"""
    file = staticmethod(lambda name, _rtl: os.path.join(RTL, name))


bridge.make_rtl = Rtl
bench, old_tests, reset_exe = bridge.bench, bridge.old_tests, bridge.reset_exe


def start_exe():
    to = os.path.join(BUILD, 'start')
    shutil.rmtree(to, ignore_errors=True)
    os.makedirs(to)
    ours = [os.path.join(RTL, f) for f in ('fnxk_cross.sv', 'fnxk_control.sv', 'fnxk_flush.sv', 'fnxk_crossing.sv', 'fnx4_cl.sv')]
    r = subprocess.run(['verilator', '--cc', '--exe', '--build', '-j', '4', '-Mdir', os.path.join(to, 'obj'), '--top-module', 'start_pcis', '-DFNXK_JITTER', '-Wno-fatal', '--x-assign', 'unique',
                        '--x-initial', 'unique', '-O3', '-CFLAGS', '-O2', *ours, os.path.join(LAB, 'exchange-shell', 'rtl', 'exchange_ocl_tap.sv'), os.path.join(LAB, 'core-v4-shell', 'banco', 'macchina_finta.sv'),
                        os.path.join(HERE, 'start_pcis.sv'), os.path.join(HERE, 'start_pcis.cpp')], capture_output=True, text=True)
    if r.returncode:
        raise RuntimeError('the bench of the starts does not build:\n' + re.sub(r'(?m)^%Warning[^\n]*\n', '', r.stderr)[-3000:])
    return os.path.join(to, 'obj', 'Vstart_pcis')
