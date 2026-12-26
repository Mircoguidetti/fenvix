"""Proofs of `rich.py` and `measure.py` on random circuits of `../lane-compiler/circuits.py`.

    python tests.py [--count 60] [--processes 3]

plain    the cycles of `measure.py` for the instructions of today are those of the compiler `../multi-fpga`
rich     every finished schedule of the new instructions passes `check_schedule` and the loader, every fused program computes the same values
faults   a schedule with an instruction before one of its sources, two in the same cycle, a word of state written too early, a word of another FPGA read before its
         deadline or an end after the Vcycle is refused; a fused program with one step wrong does not compute the same
table    `normal` keeps the values of every LUT, and leaves d to a source that does not count
"""
import argparse
import collections
import concurrent.futures as cf
import copy
import io
import json
import multiprocessing
import os
import random
import sys
import tempfile
import types
from contextlib import redirect_stdout

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import rich  # noqa: E402  (first: the folders)
import measure  # noqa: E402
import anticipa  # noqa: E402
import catene_mux  # noqa: E402
import circuits  # noqa: E402
import compila4  # noqa: E402
import compile_multi as CM  # noqa: E402
import dividi_fpga  # noqa: E402
import fronte  # noqa: E402
import lane  # noqa: E402
import morti  # noqa: E402
import placement  # noqa: E402

F, lut = rich.F, rich.lut
MODELS = 12                                                 # random values for a planted fault: a wrong step is often hidden by what reads it


def options(r):
    NX, NY = r.choice([(2, 1), (2, 2), (3, 2), (4, 3)])
    return NX, NY, r.choice([1, 2]), r.choice([5, 5, 7]), r.choice([1, 20, 60, 150]), r.randrange(1, 9), r.choice([1, 3])


def case(seed):
    """one circuit through `measure.main`, and through the compiler of today"""
    r, seen, with_lane = random.Random(f'rich {seed}'), collections.Counter(), seed % 2 == 1
    f, n = circuits.circuit(seed), r.choice([1, 2, 3, 4])
    NX, NY, every, L, X, k, levels = options(r)
    try:
        alive = morti.togli(f)[0]
    except morti.ErroreMorti:
        return dict(skipped=1)
    with tempfile.TemporaryDirectory() as d:
        chip, split = os.path.join(d, 'chip.fnx'), os.path.join(d, 'split.json')
        with open(chip, 'w') as h:
            h.write(f.testo())
        fronte.salva_divisione(dividi_fpga.dividi_fpga(anticipa.anticipa(catene_mux.catene_mux(alive)[0])[0], n, seme=1), split)
        argv = [chip, '--partition', split, '--fpgas', str(n), '--torus', f'{NX}x{NY}', '--memories-every', str(every), '--seed', str(k), '--L', str(L),
                '--exchange', str(X), '--levels', str(levels), '--work', os.path.join(d, 'work'), *(['--lane'] if with_lane else [])]
        out, sys.argv = io.StringIO(), ['measure.py', *argv]
        with redirect_stdout(out):
            measure.main()
        rows = [x.split(None, 4) for x in out.getvalue().splitlines() if x.startswith('RESULT')]
        os.mkdir(os.path.join(d, 'other'))
        CM.emit_multi.Part, CM.finish = measure.ENCODED, measure.FINISH         # the compiler as it is
        try:
            o = CM.Options(NX, NY, every, [k], X, L, lane=with_lane, transport=2032, levels=levels)
            ours = CM.compile_chip(chip, n, o, partition=split, folder=os.path.join(d, 'other')).report['cycles']
        except CM.CompileError:
            ours = None
        finally:
            CM.emit_multi.Part, CM.finish = measure.Measured, measure.finish_here
    got = {x[1]: None if x[4].startswith('refused') else json.loads(x[4]) for x in rows}
    assert set(got) == {'plain', 'joined', 'rich'} | ({'rich-cores'} if with_lane else set()), got.keys()
    assert (got['plain'] and got['plain']['cycles']) == ours, (seed, got['plain'], ours)
    seen.update({f'{x} compiled' if v else f'{x} refused': 1 for x, v in got.items()})
    for x, v in got.items():
        if v:
            seen[f'cycles {x}'] += v['cycles']
            seen[f'{x}: new instructions in the lane'] += v['rich_in_lane']
    assert not got['joined'] or got['joined']['rich_in_lane'] == 0 and got['joined']['fuse']['instructions after'] <= got['joined']['fuse']['instructions before']
    if with_lane and got['rich-cores']:
        assert got['rich-cores']['rich_in_lane'] == 0
    seen.update((got['rich'] or {}).get('fuse', {}))
    seen['plain is the compiler of today'] += ours is not None
    seen.update(faults(seed, f, n, NX, NY, every, L, X, k, with_lane))
    return seen


def refused(f, *a):
    """why `f` refuses, or nothing"""
    try:
        f(*a)
    except rich.Wrong as e:
        return str(e)
    return ''


def faults(seed, f, n, NX, NY, every, L, X, k, with_lane):
    r, seen = random.Random(f'faults {seed}'), collections.Counter()
    o = CM.Options(NX, NY, every, [k], X, L, lane=with_lane)
    try:
        front = CM.front_end(f, n, o, False, None)
    except CM.CompileError:
        return seen
    for part in front.parts.parts:
        if part is None:
            continue
        before = part.W
        again, _n = rich.joined(before)
        assert F.same(before, again, range(MODELS)) and not any(rich.rich(d) for d in again.istr), 'joined: other values, or a new instruction'
        seen['joined: instructions taken away'] += len(before.istr) - len(again.istr)
        part.W, _n = rich.fused(before)
        assert F.same(before, part.W, range(3)), 'fused: other values'
        with_step = [j for j, d in enumerate(part.W.istr) if 'fld' in d]
        for j in r.sample(with_step, min(3, len(with_step))):
            broken = copy.copy(part.W)
            broken.istr = list(part.W.istr)
            c, (lo, w, pos) = broken.istr[j]['fld']
            broken.istr[j] = dict(broken.istr[j], fld=(c, ((lo + 1) % 16, w, pos)))
            seen['wrong steps seen' if not F.same(before, broken, range(MODELS)) else 'wrong steps hidden by who reads them'] += 1
        placed = placement.place(part, o, k)
        if isinstance(placed, str):
            continue
        s = placement.Search(part, compila4.senza_non_lette(part), placed.div, o, X, {})
        graph = s.graph(placed.fast)
        result = lane.schedule(graph, 2, o.depth)
        rich.check_schedule(graph, result)
        # one node too early for one of its sources, in a cycle where its core issues nothing
        links = [(z, q, c) for z in graph.nodes for q, c in graph.succ[z.n] if c > 1]
        busy = collections.Counter((z.core, z.t) for z in graph.nodes)
        for z, q, c in r.sample(links, min(6, len(links))):
            y = graph.nodes[q]
            old, t = y.t, z.t + c - 1
            if y.core == graph.lane or not busy[y.core, t]:
                y.t = t
                seen['late sources seen' if refused(rich.check_schedule, graph, result) else 'LATE SOURCES NOT SEEN'] += 1
                y.t = old
        state = {z.x: z for z in graph.nodes if z.tipo == 'scrivi'}
        for z in graph.nodes:
            for x in z.legge if z.tipo == 'op' and z.k is not None else ():
                w = state.get(x)
                if w is not None and w.core == z.core != graph.lane and w.t + graph.pipe(w.core) > z.t >= graph.pipe(w.core):
                    old, w.t = w.t, z.t - graph.pipe(w.core)          # the new value is there when the old one is read
                    seen['state written too early seen' if refused(rich.check_schedule, graph, result) else 'EARLY STATE NOT SEEN'] += 1
                    w.t = old
                    break
            else:
                continue
            break
        same_core = [z for z in graph.nodes if z.core != graph.lane]
        pairs = [(a, b) for a, b in zip(same_core, same_core[1:]) if a.core == b.core]
        for y, z in r.sample(pairs, min(2, len(pairs))):
            old, z.t = z.t, y.t
            seen['two in a cycle seen' if refused(rich.check_schedule, graph, result) else 'TWO IN A CYCLE NOT SEEN'] += 1
            z.t = old
        arrivals = [z for z in graph.nodes if graph.arrives(z)]
        for z in arrivals[:2]:
            graph.deadline = {part.arrivi[z.scrive]: z.t + 1}
            seen['a word before its deadline seen' if refused(rich.check_schedule, graph, result) else 'DEADLINE NOT SEEN'] += 1
            graph.deadline = {}
        if graph.nodes:
            z = r.choice(graph.nodes)
            old, z.t = z.t, result.vcpl + 1
            seen['an end after the Vcycle seen' if refused(rich.check_schedule, graph, result) else 'END NOT SEEN'] += 1
            z.t = old
        with_k = [z for z in graph.nodes if z.tipo == 'op' and z.k is not None]
        if len(with_k) > 1:
            y, z = r.sample(with_k, 2)
            for what, other, why in ('an instruction twice', y.k, 'twice'), ('a missing instruction', None, 'missing'):
                old, z.k = z.k, other
                seen[f'{what} seen' if why in refused(rich.check_schedule, graph, result) else f'{what} NOT SEEN'.upper()] += 1
                z.k = old
        fast = [z for z in graph.nodes if z.core == graph.lane]
        if len(fast) > 8:
            old = [z.t for z in fast]
            for z in fast[:9]:                              # after everything they read, and nine together
                z.t = result.vcpl - graph.L
            seen['nine in a cycle of the lane seen' if 'same place' in refused(rich.check_schedule, graph, result) else 'NINE NOT SEEN'] += 1
            for z, t in zip(fast, old):
                z.t = t
        copies = [z for z in graph.nodes if z.tipo in ('scrivi', 'copia')]
        if copies:
            z = r.choice(copies)
            graph.nodes.remove(z)
            seen['a new value that never comes seen' if 'does not arrive' in refused(rich.check_schedule, graph, result) else 'NEVER COMES NOT SEEN'] += 1
            graph.nodes.insert(z.n, z)
        rich.check_schedule(graph, result)
    return seen


def lut_values(W, d, sources):
    t, out = W.tabella[d['f']], 0
    for i in range(16):
        out |= (t >> sum((sources[d[c]] >> i & 1) << j for j, c in enumerate(F.REGS)) & 1) << i
    return out


def table_case(seed):
    """`normal` on LUTs with any function: the same values, no more functions than before, and a source that does not count is d"""
    r, W = random.Random(f'table {seed}'), types.SimpleNamespace()
    few = lambda: (lambda t: t | t << 8)(r.getrandbits(8))
    W.tabella = [r.choice([few(), few() & 0x3333 | few() & 0xCCCC, r.getrandbits(16)]) for _ in range(r.randint(1, 5))]
    W.tabella += [lut.permuta(t, r.choice(lut.ORDINI)) for t in W.tabella]
    W.istr = [dict(nome='LUT', f=i, **{c: r.randrange(5) for c in F.REGS}) for i in r.choices(range(len(W.tabella)), k=12)]
    W1, sources = rich.normal(W), [r.getrandbits(16) for _ in range(5)]
    assert len(W1.tabella) == 32 and len({d['f'] for d in W1.istr}) <= len({d['f'] for d in W.istr})
    for old, new in zip(W.istr, W1.istr, strict=True):
        assert lut_values(W, old, sources) == lut_values(W1, new, sources), (seed, old, new)
        t = W.tabella[old['f']]
        free = any(all((t >> x & 1) == (t >> (x ^ 1 << i) & 1) for x in range(16)) for i in range(4))
        assert rich.d_is_free(W1.tabella[new['f']]) == free, (seed, old, new)
    return {'LUTs in normal form': 12}


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('--count', type=int, default=60)
    a.add_argument('--processes', type=int, default=3)
    x = a.parse_args()
    total = collections.Counter()
    for seed in range(300):
        total.update(table_case(seed))
    with cf.ProcessPoolExecutor(x.processes, mp_context=multiprocessing.get_context('spawn')) as pool:
        for c in pool.map(case, range(1, x.count + 1), chunksize=4):
            total.update(c)
    for k in sorted(total):
        print(f'{k}: {total[k]}')
    needed = ('plain is the compiler of today', 'rich compiled', 'rich-cores compiled', 'late sources seen', 'wrong steps seen', 'an end after the Vcycle seen', 'state written too early seen', 'two in a cycle seen', 'an instruction twice seen', 'a missing instruction seen', 'nine in a cycle of the lane seen', 'a new value that never comes seen', 'a word before its deadline seen', 'rich: new instructions in the lane')
    bad = [k for k in total if k.isupper()] + [k for k in needed if not total[k]]
    print('not passed: ' + ', '.join(bad) if bad else 'all passed')
    return bool(bad)


if __name__ == '__main__':
    sys.exit(main())
