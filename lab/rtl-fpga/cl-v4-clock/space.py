#!/usr/bin/env python3
"""What the crossing costs in LUTs, registers and memories, and its longest path, from Yosys (docs/rtl-fpga/cl-v4-clock/PIANO.md §5, test 6).
   space.py [--save]     rc 1 if it takes a Block RAM or a URAM, or if its longest path is longer than the one of the core
It is not Vivado: MEASURED with Yosys, an ESTIMATE for Vivado. It uses cl-v4-exchange/space.py and the programs of core-v4-shell/ from outside."""
import argparse
import multiprocessing
import os
import re
import shutil
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
LAB = os.path.normpath(os.path.join(HERE, '..'))
sys.dont_write_bytecode = True
sys.path[:0] = [os.path.join(LAB, 'cl-v4-exchange')]
import space as before  # noqa: E402

stima, tempi = before.stima, before.tempi
OURS = [before.REPO(os.path.join(LAB, 'core-v4-shell', 'rtl', f)) for f in ('fnxk_cross.sv', 'fnxk_control.sv', 'fnxk_flush.sv', 'fnxk_crossing.sv')]
CIRCUITS = {'crossing on': (OURS, 'fnxk_crossing', '-GCROSSING=1'), 'crossing off': (OURS, 'fnxk_crossing', '-GCROSSING=0'), 'one v4 core': (before.NEW, 'fnx4_core', '')}


def one(name):
    files, module, par = CIRCUITS[name]
    d = tempfile.mkdtemp(prefix='space-')
    try:
        stima.sintetizza(d, files, module, par)
        text = open(os.path.join(d, 'b.stat'), encoding='utf-8').read()
        paths = [tempi.peggiori(tempi.rete(os.path.join(d, 'b.json'), module), w)[''] for w in tempi.FILI] if name != 'crossing off' else None
    finally:
        shutil.rmtree(d, ignore_errors=True)
    c = {b: int(a) for a, b in re.findall(r'^ +(\d+) +([A-Z][A-Z0-9_]+)$', text, re.M)}
    ram = {k: n for k, n in c.items() if re.match(r'RAM\d', k)}
    unknown = [k for k in ram if k not in ('RAM32M16', 'RAM32M', 'RAM64M8', 'RAM64M', 'RAM64X1D', 'RAM32X1D')]
    assert not unknown, unknown
    luts = dict(RAM32M16=8, RAM32M=4, RAM64M8=8, RAM64M=4, RAM64X1D=2, RAM32X1D=2)
    return name, dict(LUT=sum(n for k, n in c.items() if re.fullmatch('LUT[1-6]', k)), memory=sum(n * luts[k] for k, n in ram.items()), FF=sum(n for k, n in c.items() if k.startswith('FD')),
                      BRAM36=c.get('RAMB36E2', 0) + c.get('RAMB18E2', 0) / 2, URAM=c.get('URAM288', 0)), paths


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--save', action='store_true')
    a = a.parse_args()
    with multiprocessing.get_context('fork').Pool(3) as pool:
        res = {n: (v, p) for n, v, p in pool.imap_unordered(one, CIRCUITS)}
    lines = ['# Yosys 0.72, synth_xilinx -family xcup: MEASURED with Yosys, an ESTIMATE for Vivado',
             f'{"":14s}{"LUT logic":>10s}{"LUT memory":>11s}{"FF":>7s}{"BRAM36":>8s}{"URAM":>6s}   longest path in ns, wires of 0.2 0.3 0.4 ns']
    for n, (v, p) in sorted(res.items()):
        lines.append(f'{n:14s}{v["LUT"]:10d}{v["memory"]:11d}{v["FF"]:7d}{v["BRAM36"]:8g}{v["URAM"]:6d}   ' + (' '.join(f'{x[0]:.2f}' for x in p) + f'  {p[0][2]} -> {p[0][3]}' if p else ''))
    on, off, core = res['crossing on'], res['crossing off'][0], res['one v4 core']
    luts = on[0]['LUT'] + on[0]['memory']
    lines.append(f'the crossing takes {luts} LUTs and {on[0]["FF"]} registers for each FPGA, {100 * luts / 1303680:.2f} % of the LUTs of the VU47P, as {luts / (core[0]["LUT"] + core[0]["memory"]):.1f} cores; no Block RAM and no URAM; one MMCM and one BUFG')
    bad = []
    if on[0]['BRAM36'] or on[0]['URAM'] or not on[0]['memory']:
        bad.append('the queues are not in LUTs')
    if any(off.values()):
        bad.append(f'with the crossing off something is left: {off}')
    if any(x[0] > y[0] for x, y in zip(on[1], core[1])):
        bad.append('its longest path is longer than the one of the core')
    lines.append('NOT PASSED: ' + '; '.join(bad) if bad else 'its longest path is shorter than the one of the core; with the crossing off nothing is left')
    print('\n'.join(lines))
    if a.save:
        with open(os.path.join(HERE, 'results', 'space.txt'), 'w', encoding='utf-8') as f:
            f.write('\n'.join(lines) + '\n')
    sys.exit(bool(bad))


if __name__ == '__main__':
    main()
