"""The slowest paths of one piece of the CL, start register by start register, estimated from the Yosys netlist with the clock model of
core-v4-shell/tempi_yosys.py (nothing here is a Vivado number: it says which path of a piece is longest, not the MHz).

stima_yosys.py prints only the worst path of each piece. To shorten a piece all the paths near the worst one must be seen, or the next one takes its place.

Usage: python3 paths.py PIECE [--cores N] [--stages L] [--dir FOLDER] [--rows R] [--columns C] [--lane]
    PIECE   collection, delivery, bridge (the whole 2 x 2 CL, the paths that start or end in fnx4_cl.sv), cl (the whole 2 x 2 CL, every class),
            node (tests/node_top.sv: one node of the torus between two rows of registers, with --columns), core and lane (one alone, as in the machine with 306 cores)
    --dir   take the files with the same name from FOLDER instead of the common ones (clock-250/rtl)
After the paths: the worst one with each of the three wire delays, and, for collection and delivery, how many cores one register reaches or gathers without another
register between: counted on the netlist, from the ports of each core (`cores_touched`).
"""
import argparse
import json
import os
import re
import shutil
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', 'core-v4-shell'))
import stima_yosys as S  # noqa: E402
import tempi_yosys as T  # noqa: E402

PIECES = {'collection': ('fnx4_raccolta', '-GN={n} -GDT=2'), 'delivery': ('fnx4_consegna', '-GN={n} -GDT=2'),
          'node': ('node_top', '-GNX={c} -GX=5 -GY=3'), 'cl': ('fnx_cl', '-GNX=2 -GNY=2 -GL={l}'), 'bridge': ('fnx_cl', '-GNX=2 -GNY=2 -GL={l}'),
          'core': ('fnx4_core', '-GL={l} -GLANE=306 -GXF=256'), 'lane': ('fnx5_lane', '-GLF=4')}


def base(reg):
    """the name of a register without its bit and without the index of a copy"""
    return re.sub(r'\[\d+\]', '[]', re.sub(r'(\[\d+\]|\.\d+)+$', '', T.detto(reg)))


def files(folder):
    """the files of the CL, with those of `folder` in place of the ones with the same name"""
    mine = {f: os.path.join(folder, f) for f in os.listdir(folder)} if folder else {}
    return [os.path.relpath(mine.get(os.path.basename(f), os.path.join(S.RADICE, f)), S.RADICE) for f in S.V4]


def netlist(piece, cores=64, stages=5, folder=None, columns=18, lane=''):
    module, par = PIECES[piece]
    work = tempfile.mkdtemp(prefix='clock250-')
    try:
        more = [os.path.relpath(os.path.join(HERE, 'tests', 'node_top.sv'), S.RADICE)] if piece == 'node' else []
        S.sintetizza(work, files(folder) + more, module, par.format(n=cores, l=stages, c=columns) + lane)
        with open(os.path.join(work, 'b.json')) as f:
            m = json.load(f)['modules'][module]
        return T.rete(os.path.join(work, 'b.json'), module), S.conta(open(os.path.join(work, 'b.stat')).read()), m
    finally:
        shutil.rmtree(work, ignore_errors=True)


def rows(net, wire=0.3, file=''):
    """[(ns, levels, from, to)], worst first: one row for each pair of (register it starts from, register it ends in); with `file`, only if one of the two is of that file"""
    worst = T.peggiori(net, wire, lambda chi: (base(chi), chi[2].endswith(file)), lambda a, b: (a, b))
    return sorted(((ns, lv, x, y) for ((x, mine), (y, too)), (ns, lv, _a, _b) in worst.items() if mine or too), reverse=True)


def count_cores(near, step):
    """near: {register: cores whose ports it is joined to}; step: {register: the registers next to it}. {register: cores}, only where there is at least one: first the registers
    that are of one core, from the ports inwards; then, for every register, the cores of those next to it."""
    back = {}
    for r, near_r in step.items():
        for n in near_r:
            back.setdefault(n, set()).add(r)
    mine = {}                                                        # register -> its only core
    todo = [r for r, cs in near.items()]
    while todo:
        r = todo.pop()
        if r in mine:
            continue
        around = step.get(r, ())
        if all(n in mine for n in around):
            cs = near.get(r, set()) | {mine[n] for n in around}
            if len(cs) == 1:
                mine[r] = next(iter(cs))
                todo += back.get(r, ())
    out = {}
    for r in {*near, *step}:
        cs = near.get(r, set()) | {mine[n] for n in step.get(r, ()) if n in mine}
        if cs:
            out[r] = cs
    return out


def check_count():
    """a source that feeds two groups of three cores, and a chain of two registers for each core: counted by hand"""
    step = {'source': {'g0', 'g1'}, 'g0': {'a0', 'a1', 'a2'}, 'g1': {'a3', 'a4', 'a5'}, **{f'a{n}': {f'b{n}'} for n in range(6)}, 'wide': {f'a{n}' for n in range(6)}, 'one': {'a4'}}
    got = {r: len(cs) for r, cs in count_cores({f'b{n}': {n} for n in range(6)}, step).items()}
    want = {**{f'{x}{n}': 1 for x in 'ab' for n in range(6)}, 'g0': 3, 'g1': 3, 'wide': 6, 'one': 1}      # `source` touches no register of a core: it is not there
    assert got == want, got


def cores_touched(net, m, cores):
    """({register: cores it reaches}, {register: cores it gathers}), with only logic between. A register is of a core when it is joined to the ports of that core alone (cw_*, x_togli,
    x_testa), or to registers of that core alone: a chain that travels towards one core is one core, wherever it is. What reaches, or gathers, more than one is counted."""
    start, comes, ends = net
    inside, ports = {}, {}                                           # a pin of the module -> the net inside of its buffer; a net -> the core of the port
    for c in m['cells'].values():
        if c['type'] in ('IBUF', 'OBUF'):
            i, o = c['connections']['I'][0], c['connections']['O'][0]
            inside[i if c['type'] == 'IBUF' else o] = o if c['type'] == 'IBUF' else i
    for name in ('cw_v', 'cw_a', 'cw_d', 'x_togli', 'x_testa'):
        if name in m['ports']:
            bits = m['ports'][name]['bits']
            wide = len(bits) // cores
            assert len(bits) == wide * cores
            # an array `x [N]` has its place 0 in the highest bits, a vector `x [N-1:0]` in the lowest
            ports.update((inside.get(b, b), k // wide if name in ('cw_v', 'x_togli') else cores - 1 - k // wide) for k, b in enumerate(bits) if isinstance(b, int))

    def before(bits):
        """the registers, and the ports of the cores, that these nets depend on through logic only"""
        regs, cs, seen, todo = set(), set(), set(), list(bits)
        while todo:
            x = todo.pop()
            if x not in seen:
                seen.add(x)
                if x in start:
                    regs.add(start[x][1])
                elif x in ports:
                    cs.add(ports[x])
                todo += [i for i, *_ in comes.get(x, ())]
        return regs, cs
    pins = {}
    for b, chi in ends:
        pins.setdefault(chi, []).append(b)
    froms = {chi: before(bits) for chi, bits in pins.items()}
    goes = {}
    for chi, (regs, _cs) in froms.items():
        for r in regs - {chi}:
            goes.setdefault(r, set()).add(chi)
    out = {chi: {ports[b]} for b, (_ns, chi) in start.items() if b in ports}                       # next to the ports of a core
    into = {chi: set(cs) for chi, (_r, cs) in froms.items() if cs}
    names = lambda x: {T.detto(chi): v for chi, v in x.items()}
    if len(set().union(*out.values(), *into.values())) != cores:
        raise SystemExit('not every core has a register next to its ports')
    reached, gathered = count_cores(out, goes), count_cores(into, {chi: regs - {chi} for chi, (regs, _cs) in froms.items()})
    return names(reached), names(gathered)


if __name__ == '__main__':
    p = argparse.ArgumentParser()
    p.add_argument('piece', choices=PIECES)
    p.add_argument('--cores', type=int, default=64)
    p.add_argument('--stages', type=int, default=5)
    p.add_argument('--dir')
    p.add_argument('--rows', type=int, default=30)
    p.add_argument('--columns', type=int, default=18)
    p.add_argument('--lane', action='store_true', help='cl and bridge: the machine with the lane')
    a = p.parse_args()
    check_count()
    net, count, m = netlist(a.piece, a.cores, a.stages, a.dir, a.columns, ' -GLANE=1' * a.lane)
    size = f'{a.columns} columns' if a.piece == 'node' else 'alone' if a.piece in ('core', 'lane') else f'{4 if a.piece in ("bridge", "cl") else a.cores} cores'
    print(a.piece, size, count)
    file = 'fnx4_cl.sv' if a.piece == 'bridge' else ''
    for ns, lv, x, y in rows(net, file=file)[:a.rows]:
        print(f'{ns:5.2f} ns {lv:3d} levels  {x} -> {y}')
    print('worst path with 0.2, 0.3 and 0.4 ns of wire for each step:', ' / '.join(f'{rows(net, w, file)[0][0]:.2f}' for w in T.FILI), 'ns')
    if a.piece in ('collection', 'delivery'):
        for what, x in zip(('reaches', 'gathers'), cores_touched(net, m, a.cores)):
            most = max(x, key=lambda r: len(x[r]), default=None)
            if most is None:                                         # the collection gathers from the cores, the delivery does not
                continue
            print(f'the register that {what} the most cores: {len(x[most])}, {most}; {sum(len(v) > 16 for v in x.values())} registers with more than 16')
