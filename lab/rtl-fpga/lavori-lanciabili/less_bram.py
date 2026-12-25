#!/usr/bin/env python3
# It no longer starts: the core it changes in its copies has already been changed. The same count, on the real files: python3 ../cl-v4-merge/space_large.py --fewer
"""324 cores need 92-95 % of the free block RAMs. What happens if the mailbox of every core goes in the LUTs too, and the queue of the XSENDs gets shorter?
Usage: python3 less_bram.py > less_bram.txt        some minutes (FNX_YOSYS: yowasp-yosys==0.72.0.0.post1310). Nothing is changed in the project: the changes are made in copies.
Yosys, not Vivado: an estimate. Two ways, that must agree within 5 % of the LUTs of a core: the core alone, and a quarter of what changes in the whole CL 2 x 2.
The starting point for 256-324 cores is cl-v4-merge/results/space_large.txt (first way; memory of 16,384 words in every core)."""
import concurrent.futures
import os
import re
import shutil
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.dont_write_bytecode = True
sys.path.insert(0, os.path.join(HERE, '..', 'core-v4-shell'))
import stima_yosys as Y  # noqa: E402

CORE = 'fnx4_core.sv'
BOX = (CORE, '  logic [15:0] cas [0:2*CP-1]', '  (* ram_style = "distributed" *) logic [15:0] cas [0:2*CP-1]')
FORMS = {'today': ('', ()), 'queue of 128': (' -GXF=128', ()), 'mailbox in the LUTs': ('', (BOX,)), 'mailbox in the LUTs, queue of 256': (' -GXF=256', (BOX,)),
         'mailbox in the LUTs, queue of 128': (' -GXF=128', (BOX,))}
AGREE = .05                                                         # of the LUTs of a core, as in space_large.py


def one(job):
    form, module, more = job
    d = tempfile.mkdtemp(prefix='less-bram-')
    try:
        Y.sintetizza(d, Y.V4, module, more + FORMS[form][0], *FORMS[form][1])
        v = Y.conta(open(os.path.join(d, 'b.stat'), encoding='utf-8').read())
    finally:
        shutil.rmtree(d, ignore_errors=True)
    return job, (v['LUT'] + v['LUTRAM'] + v['SRL'], v['BRAM36'])


def main():
    jobs = [(f, m, p) for f in FORMS for m, p in (('fnx4_core', ''), ('fnx_cl', '-GNX=2 -GNY=2'))]
    with concurrent.futures.ThreadPoolExecutor(2) as pool:
        said = dict(pool.map(one, jobs))
    text = open(os.path.join(HERE, '..', 'cl-v4-merge', 'results', 'space_large.txt'), encoding='utf-8').read()
    big = {int(n): (int(l), float(b)) for n, l, b in re.findall(r'^\d+ x \d+ = (\d+) cores, 16,384 words in every core .*?: LUT (\d+) = .*?BRAM36 ([\d.]+) ', text, re.M)}
    bad = 0
    for form in FORMS:
        core = [x - y for x, y in zip(said[form, 'fnx4_core', ''], said['today', 'fnx4_core', ''])]
        whole = [(x - y) / 4 for x, y in zip(said[form, 'fnx_cl', '-GNX=2 -GNY=2'], said['today', 'fnx_cl', '-GNX=2 -GNY=2'])]
        bad += abs(core[0] - whole[0]) > AGREE * said['today', 'fnx4_core', ''][0] or core[1] != whole[1]
        print(f'{form}: per core LUT {core[0]:+d} (in the CL 2 x 2 {whole[0]:+.0f}), BRAM36 {core[1]:+g} ({whole[1]:+g})')
        for n, (lut, bram) in sorted(big.items()):
            print(f'    {n} cores: BRAM36 {bram + n * core[1]:g} = {100 * (bram + n * core[1]) / Y.BRAM_LIBERE:.1f} %, LUT {lut + n * core[0]} = {100 * (lut + n * core[0]) / Y.LUT_LIBERE:.1f} %')
    print('the two ways agree' if not bad else f'THE TWO WAYS DO NOT AGREE in {bad} forms')
    return bool(bad)


if __name__ == '__main__':
    sys.exit(main())
