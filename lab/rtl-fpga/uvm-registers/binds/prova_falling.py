"""U3 and U4 together: after a write from outside, an assertion on the ports and a clocking block see the new value at the next
rising edge (IEEE 1800: they sample before the time step of the edge, when the logic is settled). With one time unit after the write
the chip in Verilator and the wrapper must print the same lines. With nothing between the write and the edge Verilator computes the
chip again only at the edge, so it shows the old value there, and the wrapper the new one: the limit of the plan. The wrapper must
print the same lines in the two cases, and the chip must still be the one that changes, or the limit is out of date.
Usage: venv/bin/python -I prova_falling.py --gen DIR (genera.py --backdoor for binds/chip.sv) --work DIR"""
import argparse
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
UP = os.path.join(HERE, '..')
G1 = os.path.realpath(os.path.join(UP, '..', 'g1-g2'))
DPI = os.path.join(os.environ.get('FNX_STRUMENTI', '/home/claude/strumenti'), 'src-verilator/test_regress/t/uvm/v2020_3_2/dpi')


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--gen', required=True, type=os.path.abspath)
    ap.add_argument('--work', required=True, type=os.path.abspath)
    a = ap.parse_args()
    os.makedirs(a.work, exist_ok=True)
    files = {'chip': [os.path.join(HERE, 'chip.sv'), '--vpi', '--public-flat-rw', os.path.join(UP, 'uvm_hdl_chip.cpp'), '-CFLAGS', f'-I{DPI}'],
             'wrapper': [f'{a.gen}/guscio_chip.sv', f'{G1}/fnx_uvm.sv', f'{a.gen}/guscio_chip.cpp', f'{G1}/guscio_comune.cpp', f'{G1}/nomi.cpp',
                         f'{G1}/uvm_hdl_fnx.cpp', os.path.realpath(f'{G1}/../fase2/modello/motore.cpp'), '-CFLAGS', f'-I{G1}', '-CFLAGS', '-std=c++17']}
    going = {n: subprocess.Popen(['verilator', '--binary', '--timing', '--assert', '-Wno-fatal', '-Wno-lint', '-Wno-style', '-j', '2', '--top-module', 'tb',
                                  '-Mdir', os.path.join(a.work, n), os.path.join(UP, 'mini_uvm.sv'), *x, os.path.join(HERE, 'tb_falling.sv')],
                                 stdout=open(os.path.join(a.work, f'{n}.log'), 'w'), stderr=subprocess.STDOUT) for n, x in files.items()}
    for n, p in going.items():
        if p.wait():
            sys.exit(f'{n} does not build, see {a.work}/{n}.log')
    out = {}
    for n in files:
        for gap in 0, 1:
            r = subprocess.run([os.path.join(a.work, n, 'Vtb'), f'+GAP={gap}'], capture_output=True, text=True, timeout=60)
            out[n, gap] = [x for x in r.stdout.split('\n') if x and not x.startswith(('- ', 'guscio '))]
    said = '\n'.join(out['wrapper', 1])
    rows = [('one time unit after the write: the same lines', out['chip', 1] == out['wrapper', 1] and 'end 0' in said),
            ('the assertions and the clocking block see the writes', 'q is large' in said and 'odd' in said and 'clocking q 97' in said),
            ('the wrapper prints the same lines without the time unit', out['wrapper', 0] == out['wrapper', 1]),
            ('the limit: without it the chip in Verilator prints others', out['chip', 0] != out['chip', 1])]
    for text, ok in rows:
        print(f'{"ok" if ok else "WRONG"}: {text}')
    print(f'{sum(not ok for _t, ok in rows)} wrong')
    sys.exit(not all(ok for _t, ok in rows))


if __name__ == '__main__':
    main()
