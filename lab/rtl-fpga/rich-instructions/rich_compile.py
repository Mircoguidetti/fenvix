#!/usr/bin/env python3
"""Compiler for the instructions with a field step: `../multi-fpga/compile_multi.py`, used from outside, on the instructions after `rich.fused`.

    python rich_compile.py CHIP.fnx --fpgas 8 --torus 18x17 --lane --L 5 --exchange 1919 ... --out NAME [--today] [--more-aims]

The options are those of `compile_multi.py`; `--today` leaves the instructions as they are; `--more-aims` looks longer for the deadlines (`more_aims`). It writes NAME.fnxp.json, .fnxr.bin and, with the lane, .fnxc.bin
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
CHOOSE = CM.choose_deadlines
FIRST_STEP, LAST_STEP, PARTS = 4, 64, (-.1, -.05, .05, .1)   # `more_aims`: a quarter of the distance, then down to 1/64 of the aim; the parts around the best one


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


def more_aims(team, o, placed, count):
    """`choose_deadlines`, then longer aims. That one takes the deadlines from the shortest Vcycle that the dependencies allow: when the schedule cannot be that
    short they are too early for the words that arrive and too late for those that leave, and one FPGA alone can make the program long. Here the aim goes towards the
    length that was found, by steps that get shorter while nothing is better; then the part of the way is tried again around the best"""
    deadline, best, tried = CHOOSE(team, o, placed, count)
    with_aim = [t for t in tried if t['part'] is not None and t['cycles'] is not None]
    if not with_aim or best <= with_aim[0]['aim']:
        return deadline, best, tried
    live, first = sorted(placed), with_aim[0]['aim']
    behinds = [placed[p].behind for p in live]
    owner = {w: p for p, b in zip(live, behinds) for _i, w in b.leaving}
    part = min(with_aim, key=lambda t: t['cycles'])['part']
    seen = {(t['aim'], t['part']): t['cycles'] for t in with_aim}

    def attempt(aim, part):
        nonlocal deadline, best
        if (aim, part) not in seen:
            late = CM.deadlines.latest(behinds, aim)[0]
            some = CM.deadlines.between(CM.deadlines.earliest(behinds, aim, late), late, owner, part, count)
            cycles = list(team.run(CM.length, [(p, (o, placed[p], some)) for p in live]))
            seen[aim, part] = worst = None if None in cycles else max(cycles)
            tried.append(dict(part=part, aim=aim, cycles=worst, per_fpga=cycles))
            if worst is not None and worst < best:
                deadline, best = some, worst
        return seen[aim, part] or float('inf')
    aim, end = (first + best) // 2, best
    step = max(1, (best - first) // FIRST_STEP)
    while True:
        now = attempt(aim, part)
        better = min((a for a in (aim - step, aim + step) if first <= a <= end), key=lambda a: attempt(a, part), default=aim)
        if attempt(better, part) < now:
            aim = better
        elif step == 1 or step * LAST_STEP <= first:
            break
        else:
            step = max(1, step // 2)
    for d in PARTS:
        if 0 <= part + d <= 1:
            attempt(aim, round(part + d, 2))
    return deadline, best, tried


def steps(on):
    """with the steps, or the instructions of today"""
    CM.front_end, CM.saved_front = (front_end, saved_front) if on else (FRONT_END, SAVED_FRONT)


steps(True)


def main(argv):
    a = argparse.ArgumentParser(add_help=False, allow_abbrev=False)
    a.add_argument('--today', action='store_true')
    a.add_argument('--more-aims', action='store_true')
    x, rest = a.parse_known_args(argv)
    a.add_argument('--L', type=int, default=rich_model.CORE)
    if a.parse_known_args(argv)[0].L < rich_model.CORE:
        a.error(f'--L: a machine with steps has at least {rich_model.CORE} stages')
    CM.__doc__ = __doc__                                    # what --help says
    steps(not x.today)
    CM.choose_deadlines = more_aims if x.more_aims else CHOOSE
    return CM.main(rest)


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
