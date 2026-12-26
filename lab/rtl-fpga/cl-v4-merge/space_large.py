#!/usr/bin/env python3
"""K1: do 256, 266, 306 and 324 cores fit in the FPGA? LUTs, block RAMs and URAMs, counted in two ways. Yosys, not Vivado: only an estimate.
   space_large.py [--save] [--processes 3] [--fewer 256] [--stages 5]        about 20 minutes; rc 1 if the two ways do not agree
--fewer: the form with the mailbox in LUTs and a queue of 256 or 512 places (fnx4_sizes.vh). With 324 cores it must stay below 90 % of LUTs and block RAMs, both ways.
--stages: the stages of a core; without it, the ones of the parameters in the files.
First way: every piece synthesized alone, times how many there are, plus what is left of the whole CL 2 x 2 when its pieces are taken away. The collection
and the delivery grow with the cores: they are measured with 64 and 128, and the straight line goes on (it must give back the delivery with 32 and the
collection with 256; Yosys has no memory left for the delivery with 256). Second way: only whole CLs; the straight line through 3 x 3 and 5 x 5 goes on up to N cores. It
must also give back 2 x 2 and 4 x 4. A larger CL does not go through Yosys, which has 4 GB (6 x 6 stops). The exchange and the
crossing between the clocks are outside the CL: they are added to both.
The memories do not depend on the way Yosys chooses the LUTs, so there the two ways must be equal."""
import argparse
import functools
import multiprocessing
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.dont_write_bytecode = True
sys.path[:0] = [os.path.join(HERE, '..', 'core-v4-shell'), os.path.join(HERE, '..', 'core-v4-shell', 'aws')]
import fai_aws  # noqa: E402
import stima_yosys as stima  # noqa: E402

SIZES = ((16, 16), (19, 14), (18, 17), (18, 18))                    # 256, 266, 306, 324 cores
# name: (words for each core, one core out of ... has its memory)
MEMORY = {'16,384 words in every core': (16384, 1), '16,384 words in 1 core of 4': (16384, 4), '32,768 words in 1 core of 4': (32768, 4)}
CHIP = dict(LUT=stima.LUT_LIBERE, BRAM36=stima.BRAM_LIBERE, URAM=stima.URAM_LIBERE, LUTMEM=474024)      # those that the shell of AWS leaves free; LUTMEM: the LUTs that can
# be a memory or a shift register, counted by Vivado on 24/12 (lavori-lanciabili/synthesis_numbers.csv). They are in LUT too
ROOM = 0.90                                                         # of LUTs and block RAMs, with 324 cores and --fewer
ASKED = 0.92                                                        # block RAMs with 324 cores: the estimate that the assignment asks to redo
VIVADO = 32                                                         # block RAMs of collection and delivery together, counted by Vivado on 24/12 (32 + 32 halves)
LAUNCH = 0.02                                                       # how far the LUTs that `lancia.sh` counts may be from the second way
AGREE = 0.05                                                        # how far the two ways may be on the LUTs
V4 = stima.V4
P = {'core': (V4, 'fnx4_core', ''), 'core, queue of 256': (V4, 'fnx4_core', '-GXF=256'), 'core, 32,768 words': (V4, 'fnx4_core', '-GW=32768'), 'core without memory': (V4, 'fnx4_core', '-GMEM=0'),
     'exchange': (V4, 'exchange_shell', ''), 'crossing': (V4, 'fnxk_crossing', '-GCROSSING=1'), 'pass 2 x 2': (V4, 'fnx4_passo', '-GDP=3 -GHMAX=2')}
FEW, MANY, BACK = (3, 3), (5, 5), ((2, 2), (4, 4))                  # whole CLs: the two of the line, and those that it must give back
for x, y in sorted((FEW, MANY, *BACK)):
    P[f'CL {x} x {y}'] = (V4, 'fnx_cl', f'-GNX={x} -GNY={y}')
for x, y in ((2, 2), *SIZES):
    P[f'node of {x}'] = (V4, 'fnx_nodo', f'-GNX={x}')
    P[f'pass {x} x {y}'] = (V4, 'fnx4_passo', f'-GDP=3 -GHMAX={x + y - 2}')
# the same CL with the memory in one core only: the first way must give it back, because the second takes the memories that are missing from the first
MASKED = {f'CL 2 x 2, {w} words in 1 core': w for w in (16384, 32768)}
for name, w in MASKED.items():
    P[name] = (V4, 'fnx_cl', f"-GNX=2 -GNY=2 -GW={w} -GMEM_MASK=2048'h1")
CENTRAL = {'collection': 'fnx4_raccolta', 'delivery': 'fnx4_consegna'}
LINE, KNOWN = (64, 128), (('delivery', 32), ('collection', 256))    # cores: the two of the line, and what it must give back
for piece, module in CENTRAL.items():
    for n in (4, *LINE, *(n for p, n in KNOWN if p == piece)):
        P[f'{piece} {n}'] = (V4, module, f'-GN={n} -GDT=2')


def one(name, form=''):
    import shutil
    import tempfile
    d = tempfile.mkdtemp(prefix='space-large-')
    try:
        files, module, par = P[name]
        stima.sintetizza(d, files, module, f'{par} {form}' if module in ('fnx4_core', 'fnx_cl') and '-GXF' not in par else par)
        v = stima.conta(open(os.path.join(d, 'b.stat'), encoding='utf-8').read())
    finally:
        shutil.rmtree(d, ignore_errors=True)
    return name, dict(LUT=v['LUT'] + v['LUTRAM'] + v['SRL'], BRAM36=v['BRAM36'], URAM=v['URAM'], LUTMEM=v['LUTRAM'] + v['SRL'])


def add(*terms):
    return {k: sum(n * v[k] for n, v in terms) for k in CHIP}


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--save', action='store_true')
    a.add_argument('--processes', type=int, default=3)
    a.add_argument('--fewer', type=int, choices=(256, 512), help='places in the queue; and the mailbox in LUTs')
    a.add_argument('--stages', type=int, choices=range(3, 15), help='stages of a core')
    a = a.parse_args()
    form = ' '.join([f'-GXF={a.fewer} -GCAS_STYLE="distributed"'] * bool(a.fewer) + [f'-GL={a.stages}'] * bool(a.stages))
    order = sorted(P, key=lambda n: ('CL 5' not in n, 'CL 4' not in n, 'collection' not in n and 'delivery' not in n))
    with multiprocessing.get_context('fork').Pool(a.processes) as pool:
        r = {}
        for n, v in pool.imap_unordered(functools.partial(one, form=form), order, chunksize=1):
            r[n] = v
            print(n, v, file=sys.stderr, flush=True)
    lines, bad = ['# Yosys 0.72: MEASURED with Yosys, an ESTIMATE for Vivado. LUT: also those used as memories and shift registers, which LUTMEM counts apart' + f'. Mailbox in LUTs, queue of {a.fewer}' * bool(a.fewer) + f'. {a.stages} stages' * bool(a.stages),
                  f'{"":24s}' + ''.join(f'{k:>10s}' for k in CHIP)], []
    row = lambda n, v: f'{n:24s}' + ''.join(f'{v[k]:10g}' for k in CHIP)
    lines += [row(n, r[n]) for n in P]

    def central(piece, n):
        a, b = (r[f'{piece} {x}'] for x in LINE)
        return {k: a[k] + (b[k] - a[k]) * (n - LINE[0]) / (LINE[1] - LINE[0]) for k in CHIP}
    lines.append('')
    for piece, n in KNOWN:
        back, true = central(piece, n), r[f'{piece} {n}']
        off = back['LUT'] / true['LUT'] - 1
        lines.append(f'the line of the {piece} gives the one with {n} cores back: LUT {100 * off:+.1f} %, BRAM36 {back["BRAM36"]:g} instead of {true["BRAM36"]:g}')
        if abs(off) > AGREE or any(abs(back[k] - true[k]) > 1e-9 for k in ('BRAM36', 'URAM')):
            bad.append(f'the line does not give the {piece} with {n} cores back')
    outside = (1, r['exchange']), (1, r['crossing'])
    pieces = lambda x, y: ((x * y, r[f'node of {x}']), (1, r[f'pass {x} x {y}']), *((1, r[f'{p} {x * y}'] if x * y == 4 else central(p, x * y)) for p in CENTRAL))
    left = add((1, r['CL 2 x 2']), (-4, r['core']), *((-n, v) for n, v in pieces(2, 2)))
    whole = lambda size: r[f'CL {size[0]} x {size[1]}']
    few = FEW[0] * FEW[1]
    slope = {k: (whole(MANY)[k] - whole(FEW)[k]) / (MANY[0] * MANY[1] - few) for k in CHIP}
    line = lambda n: {k: whole(FEW)[k] + slope[k] * (n - few) for k in CHIP}
    lines += [row('what is left of the 2 x 2', left), row('one more core, whole CL', slope), '']
    for size in BACK:
        n, back, true = f'CL {size[0]} x {size[1]}', line(size[0] * size[1]), whole(size)
        off = back['LUT'] / true['LUT'] - 1
        lines.append(f'the line of the second way gives the {n} back: LUT {100 * off:+.1f} %, BRAM36 {back["BRAM36"]:g} instead of {true["BRAM36"]:g}, URAM {back["URAM"]:g} instead of {true["URAM"]:g}')
        if abs(off) > AGREE or any(abs(back[k] - true[k]) > 1e-9 for k in ('BRAM36', 'URAM')):
            bad.append(f'the line does not give the {n} back')

    def fewer(n, mem, words):
        """the difference from n cores with 16,384 words when only `mem` of them have a memory, of so many words"""
        return add((mem, r['core' if words == 16384 else 'core, 32,768 words']), (n - mem, r['core without memory']), (-n, r['core']))
    for name, words in MASKED.items():
        back, true = add((1, r['CL 2 x 2']), (1, fewer(4, 1, words))), r[name]
        off = back['LUT'] / true['LUT'] - 1
        lines.append(f'the pieces give the {name} back: LUT {100 * off:+.1f} %, BRAM36 {back["BRAM36"]:g} instead of {true["BRAM36"]:g}, URAM {back["URAM"]:g} instead of {true["URAM"]:g}')
        if abs(off) > AGREE or any(abs(back[k] - true[k]) > 1e-9 for k in ('BRAM36', 'URAM')):
            bad.append(f'the pieces do not give the {name} back')
    for x, y in SIZES:
        n = x * y
        for name, (words, every) in MEMORY.items():
            mem = -(-n // every) if every == 1 else n // every       # as dividi4.posti_memoria: N // every places
            change = fewer(n, mem, words)
            ways = add((n, r['core']), *pieces(x, y), (1, left), *outside, (1, change)), add((1, line(n)), *outside, (1, change))
            say = lambda v: ', '.join(f'{k} {v[k]:.0f} = {100 * v[k] / CHIP[k]:.1f} %' for k in CHIP)
            lines.append(f'{x} x {y} = {n} cores, {name} ({mem} cores): {say(ways[0])}; second way {say(ways[1])}')
            if abs(ways[0]['LUT'] / ways[1]['LUT'] - 1) > AGREE:
                bad.append(f'{n} cores, {name}: the two ways are {100 * (ways[0]["LUT"] / ways[1]["LUT"] - 1):+.1f} % apart on the LUTs')
            if any(abs(ways[0][k] - ways[1][k]) > 1e-9 for k in ('BRAM36', 'URAM')):
                bad.append(f'{n} cores, {name}: the two ways do not have the same memories')
            if n == 324 and a.fewer and any(w[k] > ROOM * CHIP[k] for w in ways for k in ('LUT', 'BRAM36')):
                bad.append(f'{n} cores, {name}: more than {100 * ROOM:.0f} % of LUTs or block RAMs')
            if n == 324 and every == 1 and not a.fewer:
                smaller = ways[0]['BRAM36'] - sum(central(p, n)['BRAM36'] for p in CENTRAL) + VIVADO
                lines.append(f'  block RAMs: {100 * ways[0]["BRAM36"] / CHIP["BRAM36"]:.1f} % of the free ones; {100 * smaller / CHIP["BRAM36"]:.1f} % if collection and delivery take '
                             f'{VIVADO}, as in Vivado on 24/12; the estimate to redo was {100 * ASKED:.0f} %')
                if abs(smaller / CHIP['BRAM36'] - ASKED) > 0.01:
                    bad.append(f'the {100 * ASKED:.0f} % of the assignment is not found again')
    # what `lancia.sh` counts
    queue, mailbox = (str(a.fewer), 'lut') if a.fewer else ('512', 'bram')
    launch = lambda n: dict(BRAM36=fai_aws.BRAM_CORE[mailbox] * n + fai_aws.BRAM_FISSE, LUT=fai_aws.LUT_CORE[queue, mailbox] * n + fai_aws.LUT_FISSE)
    most = max(n for n in range(1, 2049) if all(launch(n)[k] <= CHIP[k] for k in ('BRAM36', 'LUT')))
    there = add((1, line(most)), *outside)
    lines.append(f'the largest that fits, {most} cores: second way {", ".join(f"{k} {there[k]:.0f} = {100 * there[k] / CHIP[k]:.1f} %" for k in CHIP)}')
    whole_line = lambda n: add((1, line(n)), *outside)
    if any(abs(whole_line(n)['BRAM36'] - launch(n)['BRAM36']) > 1e-9 for n in (4, 256, most)) or CHIP['LUT'] != fai_aws.LUT_LIBERE:
        bad.append('the count of `lancia.sh` is not this one')
    off = [100 * (launch(n)['LUT'] / whole_line(n)['LUT'] - 1) for n in (256, 324, most)]
    lines.append('LUTs that `lancia.sh` counts, against the second way, with 256, 324 and that many cores: ' + ', '.join(f'{x:+.1f} %' for x in off))
    if any(abs(x) > 100 * LAUNCH for x in off):
        bad.append('the LUTs of `lancia.sh` are not these')
    if not a.fewer:                                                 # the form that no other run of this program measures: a queue of 256 with the mailbox in a block RAM
        less, said = r['core, queue of 256']['LUT'] - r['core']['LUT'], fai_aws.LUT_CORE['256', 'bram'] - fai_aws.LUT_CORE['512', 'bram']
        lines.append(f'a queue of 256 in place of 512: {less} LUTs for each core; `lancia.sh` counts {said}')
        if abs(less - said) > 20:
            bad.append('the LUTs of `lancia.sh` with a queue of 256 and the mailbox in a block RAM are not these')
    lines.append(f'percentages: of the {CHIP["LUT"]} LUTs, {CHIP["BRAM36"]} block RAMs, {CHIP["URAM"]} URAMs and {CHIP["LUTMEM"]} LUTs for memories that the shell leaves free, counted by Vivado on 24/12')
    lines.append('NOT PASSED: ' + '; '.join(bad) if bad else f'the two ways agree: same memories, LUTs within {100 * AGREE:.0f} %')
    print('\n'.join(lines))
    if a.save:
        os.makedirs(os.path.join(HERE, 'results'), exist_ok=True)
        with open(os.path.join(HERE, 'results', f'space_large{f"_fewer_{a.fewer}" if a.fewer else ""}{f"_stages_{a.stages}" if a.stages else ""}.txt'), 'w', encoding='utf-8') as f:
            f.write('\n'.join(lines) + '\n')
    sys.exit(bool(bad))


if __name__ == '__main__':
    main()
