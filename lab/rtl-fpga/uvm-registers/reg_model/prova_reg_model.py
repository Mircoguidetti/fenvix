"""U3: the register model of UVM (uvm_reg, UVM_BACKDOOR) on the wrapper and on the chip in Verilator, with UVM 2017-1.0 and
2020.3.2: the same lines, and the same number of UVM_ERROR (the checks of `mirror` that must fail are in the bench). A write of a
memory must give a UVM_ERROR with the wrapper.
Usage: venv/bin/python -I prova_reg_model.py --gen DIR (genera.py --backdoor for chips/dev.v) --work DIR [--uvm 2017|2020]"""
import argparse
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
G1 = os.path.realpath(os.path.join(HERE, '..', '..', 'g1-g2'))
TOOLS = os.environ.get('FNX_STRUMENTI', '/home/claude/strumenti')
UVM = f'{TOOLS}/src-verilator/test_regress/t/uvm'
VERSIONS = {'2017': 'v2017_1_0', '2020': 'v2020_3_2'}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--gen', required=True, type=os.path.abspath)
    ap.add_argument('--work', required=True, type=os.path.abspath)
    ap.add_argument('--uvm', choices=VERSIONS)
    a = ap.parse_args()
    os.makedirs(a.work, exist_ok=True)
    chip, wrong, going = os.path.join(HERE, '..', 'chips', 'dev.v'), 0, {}
    vlt = os.path.join(a.work, 'names.vlt')         # the registers of the chip can be reached by name; not all of UVM
    with open(vlt, 'w') as fh:
        fh.write('`verilator_config\n' + ''.join(f'public_flat_rw -module "{m}" -var "*"\n' for m in ('dev', 'sub')))
    for v in [a.uvm] if a.uvm else VERSIONS:
        dpi = f'{UVM}/{VERSIONS[v]}/dpi'
        files = {'chip': [chip, vlt, '--vpi', f'{dpi}/uvm_dpi.cc'],
                 'wrapper': [f'{a.gen}/guscio_dev.sv', f'{G1}/fnx_uvm.sv', f'{a.gen}/guscio_dev.cpp', f'{G1}/uvm_dpi_fnx.cpp', '--vpi',      # for the command line in UVM's own C
                             f'{G1}/uvm_hdl_fnx.cpp', f'{G1}/guscio_comune.cpp', f'{G1}/nomi.cpp',
                             os.path.realpath(f'{G1}/../fase2/modello/motore.cpp'), '-CFLAGS', f'-I{G1}', '-CFLAGS', '-std=c++17']}
        for kind, x in files.items():
            d = os.path.join(a.work, f'{v}_{kind}')
            going[v, kind] = d, subprocess.Popen(
                ['verilator', '--binary', '--timing', '-j', '1', '-Wno-fatal', '-Wno-lint', '-Wno-style', '--x-assign', '0', '--x-initial', '0', '--top-module', 'tb',
                 '-CFLAGS', '-O0', '-CFLAGS', f'-I{dpi}', f'-I{UVM}/{VERSIONS[v]}', '-Mdir', d, f'{UVM}/uvm_pkg_all_{VERSIONS[v]}_dpi.svh', *x,
                 os.path.join(HERE, 'tb.sv')], stdout=open(d + '.log', 'w'), stderr=subprocess.STDOUT)
    out = {}
    for (v, kind), (d, p) in going.items():
        if p.wait():
            sys.exit(f'{v} {kind} does not build, see {d}.log')
        for more in ([], ['+MEMORY']):
            r = subprocess.run([f'{d}/Vtb', '+UVM_NO_RELNOTES', '+UVM_MAX_QUIT_COUNT=0', *more], capture_output=True, text=True, timeout=100)
            text = r.stdout + r.stderr
            out[v, kind, bool(more)] = [x for x in text.split('\n') if x.startswith('REG ')], int(re.search(r'UVM_ERROR :\s+(\d+)', text).group(1)), text
            with open(f'{d}{"_memory" if more else ""}.txt', 'w') as fh:
                fh.write(text)
    for v in sorted({x[0] for x in out}):
        (c, ce, _t), (w, we, wt) = out[v, 'chip', False], out[v, 'wrapper', False]
        ok = c == w and len(c) == 1200 and ce == we > 0 and 'FNX/HDL' not in wt
        print(f'UVM {v}: {"ok" if ok else "WRONG"}, {len(c)} and {len(w)} lines, {sum(x != y for x, y in zip(c, w))} different, UVM_ERROR of `mirror`: {ce} and {we}')
        _w, me, mt = out[v, 'wrapper', True]
        good = me == we + 1 and 'MEMORY UVM_NOT_OK' in mt and 'a memory cannot be written from outside' in mt
        print(f'UVM {v}, a memory written: {"ok" if good else "WRONG"}, one more UVM_ERROR, status not ok')
        wrong += (not ok) + (not good)
    sys.exit(bool(wrong))


if __name__ == '__main__':
    main()
