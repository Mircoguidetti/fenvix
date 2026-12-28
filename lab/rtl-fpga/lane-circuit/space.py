#!/usr/bin/env python3
"""Do 306 cores (18 x 17) with 5 stages and the lane fit in the FPGA? LUTs, block RAMs and URAMs, counted in two ways (PIANO.md §4). Yosys, not Vivado: ESTIMATED.
   space.py [--save] [--processes 3]           about 15 minutes; rc 1 if the two ways do not agree or no form is below 90 % of what is free
(until the step on a source every form had to be: docs/rtl-fpga/clock-250/PIANO-3.md §1 asks for one)
The two ways are those of cl-v4-merge/space_large.py. First way: every piece alone, times how many there are, plus what is left of the whole CL 2 x 2
when its pieces are taken away; collection and delivery go on along the line through 64 and 128 cores. Second way: only whole CLs with the lane; the line through
3 x 3 and 5 x 5 goes on up to 306 cores, and must give back 2 x 2 and 4 x 4. Exchange and clock crossing are outside the CL and are added to both.
Two forms: as in fnx4_sizes.vh today, and with the mailbox in LUTs and a queue of 256 places."""
import argparse
import multiprocessing
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.dont_write_bytecode = True
sys.path[:0] = [os.path.join(HERE, '..', 'cl-v4-merge'), os.path.join(HERE, '..', 'core-v4-shell'), os.path.join(HERE, '..', 'core-v4-shell', 'aws')]
import space_large as S  # noqa: E402

NX, NY = 18, 17
N = NX * NY
ROOM, AGREE, CHIP, LINE = 0.90, S.AGREE, S.CHIP, S.LINE
FORMS = {'mailbox in block RAM, queue of 512': '-GXF=512', 'mailbox in LUTs, queue of 256': '-GXF=256 -GCAS_STYLE="distributed"'}
FEW, MANY, BACK = (3, 3), (5, 5), ((2, 2), (4, 4))
P = {'exchange': ('exchange_shell', ''), 'clock crossing': ('fnxk_crossing', '-GCROSSING=1'), 'lane': ('fnx5_lane', f'-GNX={NX} -GDP=3')}
for x, y in ((2, 2), (NX, NY)):
    P[f'node of {x}'] = ('fnx_nodo', f'-GNX={x}')
    P[f'pass {x} x {y}'] = ('fnx4_passo', f'-GDP=3 -GHMAX={x + y - 2}')
    P[f'cores to lane, {x * y}'] = ('fnx5_to_lane', f'-GN={x * y}')
    P[f'lane to cores, {x} x {y}'] = ('fnx5_from_lane', f'-GNX={x} -GNY={y}')
for n in LINE:
    P[f'collection {n}'], P[f'delivery {n}'] = ('fnx4_raccolta', f'-GN={n} -GDT=2'), ('fnx4_consegna', f'-GN={n} -GDT=2')
P['collection 5'], P['delivery 4'] = ('fnx4_raccolta', '-GN=5 -GDT=2'), ('fnx4_consegna', '-GN=4 -GDT=2')
for i, form in enumerate(FORMS.values()):
    P[f'core, form {i}'] = ('fnx4_core', f'-GL=5 -GLANE={N} {form}')
    for x, y in sorted((FEW, MANY, *BACK)):
        P[f'CL {x} x {y}, form {i}'] = ('fnx_cl', f'-GL=5 -GNX={x} -GNY={y} -GLANE=1 {form}')
S.P = {name: (S.V4, *p) for name, p in P.items()}


def count(r, i):
    """the two ways, for a form"""
    def line(piece, n):
        a, b = (r[f'{piece} {x}'] for x in LINE)
        return {k: a[k] + (b[k] - a[k]) * (n - LINE[0]) / (LINE[1] - LINE[0]) for k in CHIP}

    def pieces(x, y):
        n = x * y
        small = n == 4
        return [(n, r[f'core, form {i}']), (n, r[f'node of {x}']), (1, r[f'pass {x} x {y}']), (1, r['lane']), (1, r[f'cores to lane, {n}']), (1, r[f'lane to cores, {x} x {y}']),
                (1, r['collection 5'] if small else line('collection', n + 1)), (1, r['delivery 4'] if small else line('delivery', n))]      # the lane is one more queue for the collection
    outside = [(1, r['exchange']), (1, r['clock crossing'])]
    left = S.add((1, r[f'CL 2 x 2, form {i}']), *((-n, v) for n, v in pieces(2, 2)))
    whole = lambda size: r[f'CL {size[0]} x {size[1]}, form {i}']
    few, many = FEW[0] * FEW[1], MANY[0] * MANY[1]
    slope = {k: (whole(MANY)[k] - whole(FEW)[k]) / (many - few) for k in CHIP}
    on = lambda n: {k: whole(FEW)[k] + slope[k] * (n - few) for k in CHIP}
    return S.add(*pieces(NX, NY), (1, left), *outside), S.add((1, on(N)), *outside), left, slope, {size: (on(size[0] * size[1]), whole(size)) for size in BACK}


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--save', action='store_true')
    a.add_argument('--processes', type=int, default=3)
    a = a.parse_args()
    order = sorted(P, key=lambda n: ('CL 5' not in n, 'CL 4' not in n, 'collection' not in n and 'delivery' not in n))
    r = {}
    with multiprocessing.get_context('fork').Pool(a.processes) as pool:
        for n, v in pool.imap_unordered(S.one, order, chunksize=1):
            r[n] = v
            print(n, v, file=sys.stderr, flush=True)
    row = lambda n, v: f'{n:28s}' + ''.join(f'{v[k]:10g}' for k in CHIP)
    lines = ['# Yosys 0.72: MEASURED with Yosys, an ESTIMATE for Vivado. LUT: also those used as memories and shift registers, which LUTMEM counts apart',
             f'{"":28s}' + ''.join(f'{k:>10s}' for k in CHIP), *(row(n, r[n]) for n in P)]
    bad, above = [], {}
    for i, name in enumerate(FORMS):
        one, two, left, slope, back = count(r, i)
        lines += ['', f'form {i}: {name}', row('what is left of the 2 x 2', left), row('one more core, whole CL', slope)]
        for (x, y), (said, true) in back.items():
            off = said['LUT'] / true['LUT'] - 1
            lines.append(f'the line of the second way gives the CL {x} x {y} back: LUT {100 * off:+.1f} %, BRAM36 {said["BRAM36"]:g} instead of {true["BRAM36"]:g}, URAM {said["URAM"]:g} instead of {true["URAM"]:g}')
            if abs(off) > AGREE or any(abs(said[k] - true[k]) > 1e-9 for k in ('BRAM36', 'URAM')):
                bad.append(f'{name}: the line does not give the CL {x} x {y} back')
        for way, v in (('first', one), ('second', two)):
            lines.append(f'{NX} x {NY} = {N} cores and the lane, {way} way: ' + ', '.join(f'{k} {v[k]:.0f} = {100 * v[k] / CHIP[k]:.1f} %' for k in CHIP))
            above.setdefault(name, []).extend(f'{name}, {way} way: {k} above {100 * ROOM:.0f} %' for k in CHIP if v[k] > ROOM * CHIP[k])
        off = one['LUT'] / two['LUT'] - 1
        lines.append(f'the two ways: LUT {100 * off:+.1f} % apart, BRAM36 and URAM ' + ('equal' if all(abs(one[k] - two[k]) < 1e-9 for k in ('BRAM36', 'URAM')) else 'DIFFERENT'))
        if abs(off) > AGREE or any(abs(one[k] - two[k]) > 1e-9 for k in ('BRAM36', 'URAM')):
            bad.append(f'{name}: the two ways do not agree')
    over = [x for some in above.values() for x in some]
    if all(above.values()):
        bad += over
    extra = S.add((1, r['lane']), (1, r[f'cores to lane, {N}']), (1, r[f'lane to cores, {NX} x {NY}']))
    lines += ['', row('lane and its crossings', extra) + '   ' + ', '.join(f'{k} {100 * extra[k] / CHIP[k]:.1f} %' for k in CHIP) + ' of what is free',
              f'percentages: of the {CHIP["LUT"]} LUTs, {CHIP["BRAM36"]} block RAMs, {CHIP["URAM"]} URAMs and {CHIP["LUTMEM"]} LUTs for memories that the shell leaves free, counted by Vivado on 24/12',
              'NOT PASSED: ' + '; '.join(bad) if bad else f'it fits, both ways, below {100 * ROOM:.0f} % of everything: ' + '; '.join(n for n in FORMS if not above[n]) + ''.join(f' (NOT: {x})' for x in over)]
    print('\n'.join(lines))
    if a.save:
        os.makedirs(os.path.join(HERE, 'results'), exist_ok=True)
        with open(os.path.join(HERE, 'results', 'space.txt'), 'w', encoding='utf-8') as f:
            f.write('\n'.join(lines) + '\n')
    sys.exit(bool(bad))


if __name__ == '__main__':
    main()
