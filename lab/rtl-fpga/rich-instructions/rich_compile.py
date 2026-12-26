#!/usr/bin/env python3
"""Compiler for the instructions with a field step: `../multi-fpga/compile_multi.py`, used from outside, on the instructions after `rich.fused`.

    python rich_compile.py CHIP.fnx --fpgas 8 --torus 18x17 --lane --L 5 --exchange 1919 ... --out NAME [--today]

The options are those of `compile_multi.py`; `--today` leaves the instructions as they are. It writes NAME.fnxp.json, .fnxr.bin and, with the lane, .fnxc.bin
(docs/rtl-fpga/rich-instructions/CONTRATTO.md), to be read by `rich_model.py`; nothing is written unless every check passes:
- the fused instructions of each FPGA give the values of those before on random states (`fuse.same`);
- the contract, with queues of 256 places;
- `verify_multi.py` with the names of `rich_names.py`, against the instructions BEFORE `rich.fused`.
"""
import argparse
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
if HERE not in sys.path:
    sys.path.insert(0, HERE)
import rich  # noqa: E402  (first: the folders)
import rich_model  # noqa: E402
import rich_names  # noqa: E402
import compile_multi as CM  # noqa: E402
import work_folder as WF  # noqa: E402
from lane import compile_lane, emit_v5  # noqa: E402

SEEDS_OF_VALUES = range(12)
rich_names.install()
FIELDS, FINISH, FRONT_END, SAVED_FRONT, CHECK = emit_v5._fields, CM.finish, CM.front_end, CM.saved_front, CM.verify_multi.check


def fields(graph, reg, z, memory_base):
    """a step alone is a SHR of 0 with a step; a LUT with a step has no source d: its function does not look at it (`rich.fused`)"""
    name, v = FIELDS(graph, reg, z, memory_base)
    if name == 'FLD':
        return 'SHR', dict(v, k=0)
    if name == 'LUT' and 'fld' in v:
        del v['d']
    if v.get('bit') == 0:                                   # `fuse` writes it
        del v['bit']
    return name, v


def finish(*a):
    """for the processes of `Team`: they load this file, and with it the words, because this function is here"""
    return FINISH(*a)


def fuse(part, name):
    """the FPGA after `rich.fused`: itself, or (`name` of its file, hash)"""
    W, _numbers = rich.fused(part.W)
    if not rich.F.same(part.W, W, SEEDS_OF_VALUES):
        raise compile_lane.CheckFailed(f'FPGA {part.p}: the fused program does not compute the same')
    part.W = W
    return (name, WF._write(name, part)) if name else part


class Fused(WF.Parts):
    """`before`: the FPGAs as they come from the front end"""


def fused(front, folder, processes):
    if processes == 1 and not folder:                       # `fuse` changes the FPGA it is given
        before = WF.Parts([q and rich.F.copy.copy(q) for q in front.parts.parts])
    else:
        before = front.parts
    live, made = front.parts.live(), [None] * len(front.parts.parts)
    names = [folder and os.path.join(os.path.abspath(folder), f'fused{p}.pkl') for p in live]
    for p, q in zip(live, CM.Team(front.parts, processes).run(fuse, [(p, (n,)) for p, n in zip(live, names)])):
        made[p] = q
    front.parts = Fused(made)
    front.parts.before = before
    return front


def front_end(f, F, o, *rest, **more):
    return fused(FRONT_END(f, F, o, *rest, **more), None, 1)


def saved_front(chip, F, o, keep_dead_state, partition, folder, processes):
    return fused(SAVED_FRONT(chip, F, o, keep_dead_state, partition, folder, processes), folder, processes)


def check(doc, words, data, parts, first, every):
    return CHECK(doc, words, data, getattr(parts, 'before', parts), first, every)


def write_files(name, p):
    """all or nothing, the document last"""
    files = {**rich_model.contents(p.doc, p.words, p.data), '.report.json': CM.json.dumps(dict(p.report, isa=rich_model.RICH), indent=1).encode()}
    try:
        for suffix, content in files.items():
            with open(name + suffix + '.tmp', 'wb') as f:
                f.write(content)
        for suffix in sorted(files, key='.fnxp.json'.__eq__):
            os.replace(name + suffix + '.tmp', name + suffix)
    except OSError:
        compile_lane.remove_old(name)
        raise


emit_v5._fields, CM.finish, CM.verify_multi.check, compile_lane.write_files = fields, finish, check, write_files
compile_lane.SUFFIXES = (*compile_lane.SUFFIXES, '.fnxr.bin')


def steps(on):
    """with the steps, or the instructions of today"""
    CM.front_end, CM.saved_front = (front_end, saved_front) if on else (FRONT_END, SAVED_FRONT)


steps(True)


def main(argv):
    a = argparse.ArgumentParser(add_help=False, allow_abbrev=False)
    a.add_argument('--today', action='store_true')
    x, rest = a.parse_known_args(argv)
    a.add_argument('--L', type=int, default=rich_model.SHORTEST)
    if a.parse_known_args(argv)[0].L < rich_model.SHORTEST:
        a.error(f'--L: a machine with steps has at least {rich_model.SHORTEST} stages')
    CM.__doc__ = __doc__                                    # what --help says
    steps(not x.today)
    return CM.main(rest)


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
