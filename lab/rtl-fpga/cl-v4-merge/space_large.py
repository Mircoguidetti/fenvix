#!/usr/bin/env python3
"""K1: do 256, 266 and 324 cores fit in the FPGA? LUTs, block RAMs and URAMs, counted in two ways. Yosys, not Vivado: only an estimate.
   space_large.py [--save] [--processes 3]        about 10 minutes; rc 1 if the two ways do not agree
First way: every piece synthesized alone at its true size (the collection and the delivery with N cores, not 64), times how many there are, plus what is
left of the whole CL 2 x 2 when its pieces are taken away. Second way: only whole CLs, 2 x 2, 4 x 4 and 6 x 6; the straight line through the two larger ones
goes on up to N cores. It must also give back the smaller one. The exchange is outside the CL: it is added to both.
The memories do not depend on the way Yosys chooses the LUTs, so there the two ways must be equal."""
import argparse
import multiprocessing
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.dont_write_bytecode = True
sys.path.insert(0, os.path.join(HERE, '..', 'core-v4-shell'))
import stima_yosys as stima  # noqa: E402

SIZES = ((16, 16), (19, 14), (18, 18))                              # 256, 266, 324 cores
# name: (words for each core, one core out of ... has its memory)
MEMORY = {'16,384 words in every core': (16384, 1), '16,384 words in 1 core of 4': (16384, 4), '32,768 words in 1 core of 4': (32768, 4)}
CHIP = dict(LUT=stima.LUT_CHIP, BRAM36=stima.BRAM_LIBERE, URAM=stima.URAM_LIBERE)      # BRAMs and URAMs: those that the shell of AWS leaves free
ASKED = 0.92                                                        # block RAMs with 324 cores: the estimate that the assignment asks to redo
AGREE = 0.05                                                        # how far the two ways may be on the LUTs
V4 = stima.V4
P = {'core': (V4, 'fnx4_core', ''), 'core, 32,768 words': (V4, 'fnx4_core', '-GW=32768'), 'core without memory': (V4, 'fnx4_core', '-GMEM=0'),
     'exchange': (V4, 'exchange_shell', ''), 'pass 2 x 2': (V4, 'fnx4_passo', '-GDP=3 -GHMAX=2')}
for x, y in ((2, 2), (4, 4), (6, 6)):
    P[f'CL {x} x {y}'] = (V4, 'fnx_cl', f'-GNX={x} -GNY={y}')
for x, y in ((2, 2), *SIZES):
    P[f'node of {x}'] = (V4, 'fnx_nodo', f'-GNX={x}')
    P[f'pass {x} x {y}'] = (V4, 'fnx4_passo', f'-GDP=3 -GHMAX={x + y - 2}')
    P[f'collection {x * y}'] = (V4, 'fnx4_raccolta', f'-GN={x * y} -GDT=2')
    P[f'delivery {x * y}'] = (V4, 'fnx4_consegna', f'-GN={x * y} -GDT=2')


def one(name):
    import shutil
    import tempfile
    d = tempfile.mkdtemp(prefix='space-large-')
    try:
        stima.sintetizza(d, *P[name])
        v = stima.conta(open(os.path.join(d, 'b.stat'), encoding='utf-8').read())
    finally:
        shutil.rmtree(d, ignore_errors=True)
    return name, dict(LUT=v['LUT'] + v['LUTRAM'] + v['SRL'], BRAM36=v['BRAM36'], URAM=v['URAM'])


def add(*terms):
    return {k: sum(n * v[k] for n, v in terms) for k in CHIP}


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--save', action='store_true')
    a.add_argument('--processes', type=int, default=3)
    a = a.parse_args()
    order = sorted(P, key=lambda n: ('CL 6' not in n, 'CL 4' not in n, 'collection' not in n and 'delivery' not in n))
    with multiprocessing.get_context('fork').Pool(a.processes) as pool:
        r = {}
        for n, v in pool.imap_unordered(one, order, chunksize=1):
            r[n] = v
            print(n, v, file=sys.stderr, flush=True)
    lines, bad = ['# Yosys 0.72: MEASURED with Yosys, an ESTIMATE for Vivado. LUT: also those used as memories and shift registers',
                  f'{"":24s}' + ''.join(f'{k:>10s}' for k in CHIP)], []
    row = lambda n, v: f'{n:24s}' + ''.join(f'{v[k]:10g}' for k in CHIP)
    lines += [row(n, r[n]) for n in P]
    pieces = lambda x, y: ((x * y, r[f'node of {x}']), (1, r[f'pass {x} x {y}']), (1, r[f'collection {x * y}']), (1, r[f'delivery {x * y}']))
    left = add((1, r['CL 2 x 2']), (-4, r['core']), *((-n, v) for n, v in pieces(2, 2)))
    slope = {k: (r['CL 6 x 6'][k] - r['CL 4 x 4'][k]) / 20 for k in CHIP}
    line = lambda n: {k: r['CL 4 x 4'][k] + slope[k] * (n - 16) for k in CHIP}
    lines += [row('what is left of the 2 x 2', left), row('one more core, whole CL', slope), '']
    back = line(4)
    off = back['LUT'] / r['CL 2 x 2']['LUT'] - 1
    lines.append(f'the line of the second way gives the CL 2 x 2 back: LUT {100 * off:+.1f} %, BRAM36 {back["BRAM36"]:g} instead of {r["CL 2 x 2"]["BRAM36"]:g}, URAM {back["URAM"]:g} instead of {r["CL 2 x 2"]["URAM"]:g}')
    if abs(off) > AGREE or any(back[k] != r['CL 2 x 2'][k] for k in ('BRAM36', 'URAM')):
        bad.append('the line does not give the CL 2 x 2 back')
    for x, y in SIZES:
        n = x * y
        for name, (words, every) in MEMORY.items():
            mem = -(-n // every) if every == 1 else n // every       # as dividi4.posti_memoria: N // every places
            with_mem = r['core' if words == 16384 else 'core, 32,768 words']
            change = add((mem, with_mem), (n - mem, r['core without memory']), (-n, r['core']))      # against memory in every core
            ways = add((n, r['core']), *pieces(x, y), (1, left), (1, r['exchange']), (1, change)), add((1, line(n)), (1, r['exchange']), (1, change))
            say = lambda v: ', '.join(f'{k} {v[k]:.0f} = {100 * v[k] / CHIP[k]:.1f} %' for k in CHIP)
            lines.append(f'{x} x {y} = {n} cores, {name} ({mem} cores): {say(ways[0])}; second way {say(ways[1])}')
            if abs(ways[0]['LUT'] / ways[1]['LUT'] - 1) > AGREE:
                bad.append(f'{n} cores, {name}: the two ways are {100 * (ways[0]["LUT"] / ways[1]["LUT"] - 1):+.1f} % apart on the LUTs')
            if any(abs(ways[0][k] - ways[1][k]) > 1e-9 for k in ('BRAM36', 'URAM')):
                bad.append(f'{n} cores, {name}: the two ways do not have the same memories')
            if n == 324 and every == 1:
                lines.append(f'  block RAMs: {100 * ways[0]["BRAM36"] / CHIP["BRAM36"]:.1f} % of the free ones; the estimate to redo was {100 * ASKED:.0f} %')
    lines.append(f'percentages: of the {CHIP["LUT"]} LUTs of the whole chip (the shell takes some of them: how many is not known here), of the {CHIP["BRAM36"]} block RAMs and {CHIP["URAM"]} URAMs that the shell leaves free')
    lines.append('NOT PASSED: ' + '; '.join(bad) if bad else f'the two ways agree: same memories, LUTs within {100 * AGREE:.0f} %')
    print('\n'.join(lines))
    if a.save:
        os.makedirs(os.path.join(HERE, 'results'), exist_ok=True)
        with open(os.path.join(HERE, 'results', 'space_large.txt'), 'w', encoding='utf-8') as f:
            f.write('\n'.join(lines) + '\n')
    sys.exit(bool(bad))


if __name__ == '__main__':
    main()
