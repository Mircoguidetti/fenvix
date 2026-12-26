"""The slowest paths of one piece of the CL, start register by start register, estimated from the Yosys netlist with the clock model of
core-v4-shell/tempi_yosys.py (nothing here is a Vivado number: it says which path of a piece is longest, not the MHz).

stima_yosys.py prints only the worst path of each piece. To shorten a piece all the paths near the worst one must be seen, or the next one takes its place.

Usage: python3 paths.py PIECE [--cores N] [--stages L] [--dir FOLDER] [--rows R]
    PIECE   collection, delivery, bridge (the whole 2 x 2 CL, paths of the host port), cl (the whole 2 x 2 CL, every class)
    --dir   take the files with the same name from FOLDER instead of the common ones (clock-250/rtl)
"""
import argparse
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
          'cl': ('fnx_cl', '-GNX=2 -GNY=2 -GL={l}'), 'bridge': ('fnx_cl', '-GNX=2 -GNY=2 -GL={l}')}


def base(reg):
    """the name of a register without its bit and without the index of a copy"""
    return re.sub(r'\[\d+\]', '[]', re.sub(r'(\[\d+\]|\.\d+)+$', '', T.detto(reg)))


def files(folder):
    """the files of the CL, with those of `folder` in place of the ones with the same name"""
    mine = {f: os.path.join(folder, f) for f in os.listdir(folder)} if folder else {}
    return [os.path.relpath(mine.get(os.path.basename(f), os.path.join(S.RADICE, f)), S.RADICE) for f in S.V4]


def netlist(piece, cores=64, stages=5, folder=None):
    module, par = PIECES[piece]
    work = tempfile.mkdtemp(prefix='clock250-')
    try:
        S.sintetizza(work, files(folder), module, par.format(n=cores, l=stages))
        return T.rete(os.path.join(work, 'b.json'), module), S.conta(open(os.path.join(work, 'b.stat')).read())
    finally:
        shutil.rmtree(work, ignore_errors=True)


def rows(net, wire=0.3):
    """[(ns, levels, from, to)], worst first: one row for each pair of (register it starts from, register it ends in)"""
    worst = T.peggiori(net, wire, base, lambda a, b: (a, b))
    return sorted(((ns, lv, *k) for k, (ns, lv, _a, _b) in worst.items()), reverse=True)


if __name__ == '__main__':
    p = argparse.ArgumentParser()
    p.add_argument('piece', choices=PIECES)
    p.add_argument('--cores', type=int, default=64)
    p.add_argument('--stages', type=int, default=5)
    p.add_argument('--dir')
    p.add_argument('--rows', type=int, default=30)
    a = p.parse_args()
    net, count = netlist(a.piece, a.cores, a.stages, a.dir)
    print(a.piece, a.cores, 'cores', count)
    for ns, lv, x, y in rows(net)[:a.rows]:
        print(f'{ns:5.2f} ns {lv:3d} levels  {x} -> {y}')
