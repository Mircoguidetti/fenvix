#!/usr/bin/env python3
"""Do the cores with the field step fit in the FPGA? 306 with the lane, and 324 without. Yosys, not Vivado: ESTIMATED. The rule is in docs/.../rich-instructions/SPAZIO.md.
   space.py REPO [--processes 2] [--save FILE]            rc 1 if the two ways do not agree or no form fits
   space.py REPO --lr10 SPACE.txt [--save FILE]           from what the first command saved: the same machines with the memories that lr10 wants, 32,768 words in one core
                                                          out of 4 and none in the others (the first command has 16,384 words in every core), and with a queue of 512 places
REPO: the repository with the circuit of the lane, this one: it is only read.
Pieces and the two ways of counting are those of lane-circuit/space.py. The numbers of 26/12 are of the core and the lane that `circuit.write_machine` made then; since
28/12 the step is in the circuit of REPO (clock-250/space_step.py)."""
import argparse
import multiprocessing
import os
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.dont_write_bytecode = True
sys.path.insert(0, HERE)
import circuit  # noqa: E402

FORMS = {'mailbox in block RAM, queue of 256': '-GXF=256', 'mailbox in LUTs, queue of 256': '-GXF=256 -GCAS_STYLE="distributed"'}
SHAPES = {1: (18, 17), 0: (18, 18)}                         # with the lane, without
MEMORIES = {'16,384 words': '', '32,768 words': '-GW=32768', 'no memory': '-GMEM=0'}
FEW, MANY, BACK = (3, 3), (5, 5), ((2, 2), (4, 4))


def pieces_of(files):
    P = {'exchange': ('exchange_shell', ''), 'clock crossing': ('fnxk_crossing', '-GCROSSING=1'), 'lane': ('fnx5_lane', '-GNX=18 -GDP=3 -GXF=256'), 'node of 2': ('fnx_nodo', '-GNX=2'),
         'node of 18': ('fnx_nodo', '-GNX=18'), 'pass 2 x 2': ('fnx4_passo', '-GDP=3 -GHMAX=2'), 'collection 5': ('fnx4_raccolta', '-GN=5 -GDT=2'),
         'collection 4': ('fnx4_raccolta', '-GN=4 -GDT=2'), 'delivery 4': ('fnx4_consegna', '-GN=4 -GDT=2')}
    for x, y in SHAPES.values():
        P[f'pass {x} x {y}'] = ('fnx4_passo', f'-GDP=3 -GHMAX={x + y - 2}')
    for x, y in ((2, 2), SHAPES[1]):
        P[f'cores to lane, {x * y}'], P[f'lane to cores, {x} x {y}'] = ('fnx5_to_lane', f'-GN={x * y}'), ('fnx5_from_lane', f'-GNX={x} -GNY={y}')
    for n in (64, 128):
        P[f'collection {n}'], P[f'delivery {n}'] = ('fnx4_raccolta', f'-GN={n} -GDT=2'), ('fnx4_consegna', f'-GN={n} -GDT=2')
    for i, form in enumerate(FORMS.values()):
        for lane, (x, y) in SHAPES.items():
            P[f'core, form {i}, lane {lane}'] = ('fnx4_core', f'-GL=5 -GLANE={x * y * lane} {form}')
            for a, b in (FEW, MANY, *BACK):
                P[f'CL {a} x {b}, form {i}, lane {lane}'] = ('fnx_cl', f'-GL=5 -GNX={a} -GNY={b} -GLANE={lane} {form}')
    return {name: (files, *p) for name, p in P.items()}


def with_the_memories_of_lr10(r, saved, CHIP, S, say):
    """what changes in the cores, added to the two ways of the file: `fewer` of `cl-v4-merge/space_large.py`"""
    with open(saved, encoding='utf-8') as f:
        text, lines, fits = f.read(), ['# one core alone, and what changes in the two ways of space.txt: CALCULATED from there, no group of cores with these memories has been synthesized'], []
    lines += [f'core, lane {lane}, {form.replace("256", str(q))}, {m}: ' + ', '.join(f'{k} {v[k]:g}' for k in CHIP) for (lane, form, q, m), v in r.items()]
    for lane, (NX, NY) in SHAPES.items():
        n, some = NX * NY, NX * NY // 4
        for form in FORMS:
            what = f'{n} cores{" and the lane" if lane else ""}, {form}'
            first, second = [x.split('way: ')[1] for x in text.split(what + '\n')[1].split('\n\n')[0].split('\n') if ' way: ' in x]
            for queue in (256, 512):
                new = S.add((some, r[lane, form, queue, '32,768 words']), (n - some, r[lane, form, queue, 'no memory']), (-n, r[lane, form, 256, '16,384 words']))
                lines += ['', f'{what.replace("256", str(queue))}, 32,768 words in {some} cores']
                over = set()
                for name, way in ('first', first), ('second', second):
                    v = {k: float(x.split()[1]) + new[k] for k, x in zip(CHIP, way.split(', '))}
                    over |= {k for k in CHIP if v[k] > S.ROOM * CHIP[k]}
                    lines.append(f'  {name} way: ' + ', '.join(f'{k} {v[k]:.0f} = {100 * v[k] / CHIP[k]:.1f} %' for k in CHIP))
                lines.append(f'  above 90 % of {", ".join(sorted(over))}' if over else '  below 90 % of everything')
                if lane and queue == 256:                     # the rule: 306 cores and the lane, the queue that the contract asks
                    fits.append(not over)
    say(lines)
    return not any(fits)


def main():
    a = argparse.ArgumentParser()
    a.add_argument('repo')
    a.add_argument('--processes', type=int, default=2)
    a.add_argument('--save')
    a.add_argument('--lr10', metavar='SPACE.txt')
    a = a.parse_args()
    lab = os.path.join(os.path.abspath(a.repo), 'lab', 'rtl-fpga')
    sys.path[:0] = [os.path.join(lab, x) for x in ('cl-v4-merge', 'core-v4-shell', os.path.join('core-v4-shell', 'aws'))]
    import space_large as S
    CHIP, add = S.CHIP, S.add
    with tempfile.TemporaryDirectory() as made:
        circuit.write_machine(made, os.path.join(lab, 'core-v4', 'rtl'), os.path.join(lab, 'lane-circuit', 'rtl', 'fnx5_lane.sv'))
        ours = {f: os.path.join(made, f) for f in os.listdir(made)}
        P = S.P = pieces_of([ours.pop(os.path.basename(f), f) for f in S.V4])
        if ours:
            raise SystemExit(f'not in the list of the sources: {sorted(ours)}')
        if a.lr10:
            files = P['node of 2'][0]
            P.clear()
            P.update({(lane, form, queue, memory): (files, 'fnx4_core', f'-GL=5 -GLANE={lane * SHAPES[lane][0] * SHAPES[lane][1]} {FORMS[form].replace("256", str(queue))} {given}')
                      for lane in SHAPES for form in FORMS for queue in (256, 512) for memory, given in MEMORIES.items()})
        order = sorted(P, key=lambda n: a.lr10 or ('CL 5' not in n, 'CL 4' not in n, 'collection' not in n and 'delivery' not in n))
        r = {}
        with multiprocessing.get_context('fork').Pool(a.processes) as pool:
            for n, v in pool.imap_unordered(S.one, order, chunksize=1):
                r[n] = v
                print(n, v, file=sys.stderr, flush=True)
    say = lambda lines: print('\n'.join(lines)) or a.save and open(a.save, 'w', encoding='utf-8').write('\n'.join(lines) + '\n')
    if a.lr10:
        return with_the_memories_of_lr10(r, a.lr10, CHIP, S, say)
    row = lambda n, v: f'{n:28s}' + ''.join(f'{v[k]:10g}' for k in CHIP)
    lines = ['# Yosys 0.72: MEASURED with Yosys, an ESTIMATE for Vivado. Core and lane with the field step. LUT: also memories and shift registers, which LUTMEM counts apart',
             f'{"":28s}' + ''.join(f'{k:>10s}' for k in CHIP), *(row(n, r[n]) for n in P)]
    bad, fits = [], {}
    line = lambda piece, n: {k: r[f'{piece} 64'][k] + (r[f'{piece} 128'][k] - r[f'{piece} 64'][k]) * (n - 64) / 64 for k in CHIP}
    for lane, (NX, NY) in SHAPES.items():
        N = NX * NY
        for i, form in enumerate(FORMS):
            def pieces(x, y):
                n = x * y
                small = n == 4
                p = [(n, r[f'core, form {i}, lane {lane}']), (n, r[f'node of {x}']), (1, r[f'pass {x} x {y}']), (1, r[f'collection {n + lane}'] if small else line('collection', n + lane)),
                     (1, r['delivery 4'] if small else line('delivery', n))]
                return p + ([(1, r['lane']), (1, r[f'cores to lane, {n}']), (1, r[f'lane to cores, {x} x {y}'])] if lane else [])
            whole = lambda size: r[f'CL {size[0]} x {size[1]}, form {i}, lane {lane}']
            outside = [(1, r['exchange']), (1, r['clock crossing'])]
            left = add((1, whole((2, 2))), *((-n, v) for n, v in pieces(2, 2)))
            few, many = FEW[0] * FEW[1], MANY[0] * MANY[1]
            on = lambda n: {k: whole(FEW)[k] + (whole(MANY)[k] - whole(FEW)[k]) / (many - few) * (n - few) for k in CHIP}
            ways = add(*pieces(NX, NY), (1, left), *outside), add((1, on(N)), *outside)
            what = f'{N} cores{" and the lane" if lane else ""}, {form}'
            lines += ['', what]
            for size in BACK:
                said, true = on(size[0] * size[1]), whole(size)
                off = said['LUT'] / true['LUT'] - 1
                lines.append(f'  the line gives the CL {size[0]} x {size[1]} back: LUT {100 * off:+.1f} %')
                if abs(off) > S.AGREE or any(abs(said[k] - true[k]) > 1e-9 for k in ('BRAM36', 'URAM')):
                    bad.append(f'{what}: the line does not give the CL {size[0]} x {size[1]} back')
            for name, v in zip(('first', 'second'), ways):
                lines.append(f'  {name} way: ' + ', '.join(f'{k} {v[k]:.0f} = {100 * v[k] / CHIP[k]:.1f} %' for k in CHIP))
            if abs(ways[0]['LUT'] / ways[1]['LUT'] - 1) > S.AGREE or any(abs(ways[0][k] - ways[1][k]) > 1e-9 for k in ('BRAM36', 'URAM')):
                bad.append(f'{what}: the two ways do not agree')
            over = sorted({k for v in ways for k in CHIP if v[k] > S.ROOM * CHIP[k]})
            fits.setdefault(lane, []).append(not over)
            lines.append(f'  {"above" if over else "below"} {100 * S.ROOM:.0f} %' + (f' of {", ".join(over)}' if over else ' of everything'))
    lines += ['', f'percentages: of the {CHIP["LUT"]} LUTs, {CHIP["BRAM36"]} block RAMs, {CHIP["URAM"]} URAMs and {CHIP["LUTMEM"]} LUTs for memories that the shell leaves free, counted by Vivado on 24/12',
              *(f'{SHAPES[k][0] * SHAPES[k][1]} cores{" and the lane" if k else ""}: {"it fits" if any(v) else "IT DOES NOT FIT"}' for k, v in fits.items()), *(['NOT PASSED: ' + '; '.join(bad)] if bad else ['the two ways agree'])]
    say(lines)
    return bool(bad) or not any(fits[1])


if __name__ == '__main__':
    sys.exit(main())
