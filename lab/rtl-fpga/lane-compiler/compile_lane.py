"""Compiler with the lane: from an FNX-IR chip to an `isa` = 5 program (docs/rtl-fpga/corsia-v4/CORSIA-v4.md), or `isa` = 4 without lane.

    python compile_lane.py CHIP.fnx --torus 8x8 --memories-every 4 --seeds 1 2 3 [--no-lane] [--keep-dead-state] --out NAME

It writes NAME.fnxp.json, NAME.fnxp.bin, NAME.fnxc.bin (only with the lane) and NAME.report.json. One FPGA only. Each seed is one placement
of the chip in the cores; the seed with the shortest program that fits wins. Nothing is written unless every check passes, and files left by an
earlier run under the same name are removed first. Exit code: 0 done, 1 refused, with the reason; 2 wrong command line, nothing touched.
"""
import argparse
import hashlib
import json
import os
import sys
import time

import paths
import dividi4
import emit_v5
import fnx
import fronte
import lane_registers
import modello_v5
import morti
import program_images
import registri4
import search
import split_memories
import verify_program
from calendario import ErroreCalendario
from dividi import ErroreDividi
from graph import Chains, GraphError
from legalizza import ErroreLegalizza
from schedule import DEPTH, ScheduleStuck

SUFFIXES = ('.fnxp.json', '.fnxp.bin', '.fnxc.bin', '.report.json')
L, LF, SC = 14, 4, 4                    # latencies of the built circuit (CORSIA-v4.md §1)
CORES = 2047                            # normal cores, at most (CORSIA-v4.md, K1)
LONGEST = 65535                         # cycles of a program: the longest wait that a NOP can say (ISA-v4.md)


class CompileError(Exception):
    """the chip cannot be compiled with these options; the text says why"""


class CheckFailed(Exception):
    """the compiler made a wrong program: a defect to fix, never written to a file"""


class Program:
    """`doc`, `words`, `data`: the program. `W`: its FNX-W. `candidate`: schedule and graph. `machine`: the program as the reference machine
    reads it. `counts`: instructions and carries. `report`: numbers for people."""


def front_end(f, F=1, keep_dead_state=False):
    """-> (FNX-W, names of the state removed because no output needs it)"""
    if F != 1:
        raise CompileError(f'{F} FPGAs: this compiler does only one; more need the second part of the compiler v4')
    removed = []
    if not keep_dead_state:
        try:
            f, removed = morti.togli(f)
        except morti.ErroreMorti:
            raise CompileError('no output depends on a register or a memory: use --keep-dead-state') from None
    try:
        return fronte.prepara(f, 1, split=True).fpga[0].W, removed
    except (ErroreLegalizza, fronte.ErroreFronte) as e:
        raise CompileError(str(e)) from None


def finish(candidate, every, depth):
    """registers, words and document of a schedule -> (document, words, lane file); raises when a register bank is too small"""
    graph = candidate.graph
    if candidate.vcpl > LONGEST:
        raise CompileError(f'{candidate.vcpl} cycles, more than the {LONGEST} of a program')
    # the allocator of the normal cores also sees the lane as if it were one more core: that verdict means nothing, `allocate` does the lane
    outside = [c for c in registri4.scegli(graph.plan, graph.W, emit_v5.R, emit_v5.RN) if c != graph.lane]
    if outside:
        raise CompileError(f'registers: core {outside[0]} needs {graph.plan.parti[outside[0]]} (pipeline, network, constants)')
    lane = lane_registers.allocate(graph, candidate.result, depth)
    doc, words, data = emit_v5.emit(graph, candidate.result, lane, emit_v5.memory_words(graph.W, every))
    longest = max([len(w) for w in words.values()] + [n for x in doc.get('corsie', ()) for _first, n in x['posti']], default=0)
    if longest > emit_v5.P:
        raise CompileError(f'a program of {longest} words, more than the {emit_v5.P} of a core')
    if len(graph.slots) > doc['vcpl']:                       # many outputs in a short program: the collector may need more cycles than the cores
        doc['vcpl'] = max(doc['vcpl'], len(load(dict(doc, vcpl=LONGEST), words, data)[1].raccolta[0]))
    return doc, words, data


def load(doc, words, data):
    """-> (the program as the reference machine reads it, the loader of the built core); every check of the contract is in here. A right program
    that is too big for the core we built is a `CompileError`: another schedule or another seed can do better"""
    try:
        if doc['isa'] == 5:
            p = modello_v5.Programma(doc, words, data)
            return p, modello_v5.Limiti(p)
        return paths.MODEL4.Programma(doc, words), paths.LOADER4.Caricatore(doc, words)
    except (modello_v5.NonAdatto, paths.LOADER4.NonAdatto) as e:
        raise CompileError(f'too big for the core we built: {e}') from None
    except (paths.MODEL4.ErroreV4, modello_v5.ErroreV4, modello_v5.Errore, paths.LOADER4.MV.ErroreV4) as e:
        raise CheckFailed(f'the contract refuses the program: {e}') from None


def check(doc, words, data, W, every):
    """the checks of the contract, then the one that follows the values. -> (the program as the reference machine reads it, counts)"""
    p, _loader = load(doc, words, data)
    if not p.reattivo:
        raise CheckFailed('a test bench that answers to the outputs would block the machine')
    errors, counts = verify_program.check(doc, words, data, W, every)
    if errors:
        raise CheckFailed(f'the program does not compute the chip: {errors}')
    return p, counts


def whole_memories(p, f, images, removed):
    """puts together the pieces of the memories bigger than a core and the first contents of the memories, in a program already checked piece by piece, and
    reads it back. One FPGA: no read is moved ahead"""
    try:
        cut = {n: x for n, x in split_memories.big(f).items() if n not in removed}
        if cut:
            p.doc = dict(p.doc, memorie=split_memories.join(p.doc['memorie'], cut))
            p.machine = modello_v5.Programma(p.doc, p.words, p.data) if p.doc['isa'] == 5 else paths.MODEL4.Programma(p.doc, p.words)
        p.doc = program_images.attach(p.doc, images, [])
        program_images.check(p.doc, f, images, {})
        if 'immagini' in p.doc:
            p.machine = modello_v5.Programma(p.doc, p.words, p.data, images=True) if p.doc['isa'] == 105 else paths.MODEL4.Programma(p.doc, p.words, images=True)
    except (split_memories.SplitError, program_images.ImagesError, paths.MODEL4.ErroreV4, modello_v5.ErroreV4, modello_v5.Errore) as e:
        raise CheckFailed(f'first contents of the memories: {e}') from None


def shortest_that_fit(candidates, every, depth, enough, refused):
    """-> {is there a lane: checked Program}: of each kind the shortest that fits in the built core. It stops at the first program with fewer than
    `enough` cycles that does not wait for the collector of the outputs. The next schedules found are longer; a smaller part of the best lane, tried
    last, is now and then shorter, and is not looked for. `refused` gets [cycles, instructions of the chip put in the lane, why] of those that do not fit"""
    found = {}
    for candidate in candidates:
        kind = bool(candidate.instructions)
        if kind in found and candidate.vcpl >= found[kind].doc['vcpl']:
            continue
        try:
            p = Program()
            p.candidate, p.W = candidate, candidate.graph.W
            p.doc, p.words, p.data = finish(candidate, every, depth)
            p.machine, p.counts = check(p.doc, p.words, p.data, p.W, every)
        except (CompileError, lane_registers.LaneFull) as e:
            refused.append([candidate.vcpl, len(candidate.instructions), str(e)])
            continue
        if kind not in found or p.doc['vcpl'] < found[kind].doc['vcpl']:
            found[kind] = p
        if p.doc['vcpl'] == candidate.vcpl < enough:
            break
    return found


def compile_chip(f, NX, NY, every=1, seeds=(1,), lane=True, keep_dead_state=False, passes=2, L=L, Lf=LF, Sc=SC, depth=DEPTH,
                 options=search.DEFAULTS, tell=lambda *_: None):
    """-> Program. `f`: FNX-IR read by `fnx`. `depth`: registers used in a lane bank, less than 256 only in the proofs.

    In the report, `vcpl_without_lane` and `vcpl_with_lane` are cycles of whole programs of the seed that wins, both checked; when
    one is None, `why_none` says why. In its rows, one for each seed, `schedule_...` are cycles of the best schedules, before asking whether they fit."""
    t0 = time.time()
    if NX * NY > CORES:
        raise CompileError(f'{NX * NY} cores, more than the {CORES} that a program can name')
    f, images = f.take_images()                              # they come back in the program at the end
    W, removed = front_end(f, keep_dead_state=keep_dead_state)
    chains = Chains(W)
    made, rows = [], []
    for seed in sorted(set(seeds)):
        row, refused = dict(seed=seed), []
        rows.append(row)
        try:
            div = dividi4.dividi(W, {}, NX, NY, every, seed, passes)
        except ErroreDividi as e:
            row['refused'] = str(e)
            continue
        s = search.Search(W, div, L, Lf, Sc, depth, options, chains)
        try:
            plain = s.without_lane()
            row['schedule_without_lane'] = plain.vcpl
            fast = s.with_lane(plain)
            row.update(schedule_with_lane=fast.vcpl, steps=s.steps)
            found = shortest_that_fit(s.from_best(fast) if lane else [plain], every, depth, plain.vcpl, refused)
            if refused:
                row['do_not_fit'] = refused
            if not found:
                raise CompileError(refused[0][2])
        except (ErroreCalendario, ScheduleStuck, GraphError, CompileError) as e:
            row['refused'] = str(e)
            continue
        finally:
            row['carry_links_checked'] = s.links_checked
            tell(json.dumps(row))
        p = min(found.values(), key=lambda p: (p.doc['vcpl'], len(p.candidate.instructions)))
        row.update(vcpl=p.doc['vcpl'], lane_instructions=p.counts['in_the_lane'])
        made.append((p.doc['vcpl'], seed, p, found, [plain] if lane else s.from_best(fast), plain.vcpl, refused))
    if not made:
        raise CompileError('no seed fits: ' + '; '.join(f'seed {r["seed"]}: {r["refused"]}' for r in rows))
    vcpl, seed, p, found, others, enough, refused = min(made, key=lambda x: x[:2])
    p.removed = removed
    whole_memories(p, f, images, removed)
    if len(found) == 1:                                      # the same seed the other way, to say what the lane gives
        found = shortest_that_fit(others, every, depth, enough, refused) | found
    cycles = {kind: q.doc['vcpl'] for kind, q in found.items()}
    p.report = dict(isa=p.doc['isa'], vcpl=vcpl, seed=seed, vcpl_without_lane=cycles.get(False), vcpl_with_lane=cycles.get(True),
                    lane_instructions=p.counts['in_the_lane'], instructions=p.counts['instructions'], carries=p.counts['carries'],
                    dead_state_removed=removed, torus=[NX, NY], memories_every=every, latencies=dict(L=L, Lf=Lf, Sc=Sc), seeds=rows,
                    seconds=round(time.time() - t0, 1))
    if len(cycles) == 1:
        missing = next(way for way in (False, True) if way not in cycles)
        p.report['why_none'] = next((why for _v, n, why in refused if bool(n) == missing), 'the search found no schedule with the lane')
    return p


def write_files(name, p):
    """all or nothing: the check has already passed, every file goes in place with a rename, the document last; after an error none is left"""
    doc, flat = json.loads(json.dumps(p.doc)), []
    for k in doc['core']:
        w = p.words[k['fpga'], k['core']]
        k['inizio'], k['lunghezza'] = len(flat), len(w)
        flat += w
    binary = b''.join(w.to_bytes(8, 'little') for w in flat)
    doc['bin_sha256'] = hashlib.sha256(binary).hexdigest()
    files = {'.fnxp.bin': binary, '.report.json': json.dumps(p.report, indent=1).encode(), '.fnxp.json': json.dumps(doc).encode()}
    if doc['isa'] % 100 == 5:
        files['.fnxc.bin'] = p.data
    try:
        for suffix, content in files.items():
            with open(name + suffix + '.tmp', 'wb') as f:
                f.write(content)
        for suffix in sorted(files, key='.fnxp.json'.__eq__):
            os.replace(name + suffix + '.tmp', name + suffix)
    except OSError:
        remove_old(name)
        raise


def remove_old(name):
    for suffix in SUFFIXES:
        for file in (name + suffix, name + suffix + '.tmp'):
            if os.path.exists(file):
                os.remove(file)


def main(argv=None):
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('chip')
    a.add_argument('--torus', required=True, metavar='NXxNY')
    a.add_argument('--memories-every', type=int, default=1, metavar='N', help='memories only in one core out of N')
    a.add_argument('--seeds', type=int, nargs='+', default=[1])
    a.add_argument('--fpgas', type=int, default=1)
    a.add_argument('--no-lane', action='store_true')
    a.add_argument('--keep-dead-state', action='store_true', help='keep registers and memories that no output needs')
    a.add_argument('--out', required=True, metavar='NAME')
    x = a.parse_args(argv)
    try:
        NX, NY = map(int, x.torus.split('x'))
        assert NX >= 1 and NY >= 1 and x.memories_every >= 1
    except (ValueError, AssertionError):
        a.error('--torus wants two numbers over zero, for example 8x8, and --memories-every a number over zero')
    try:
        remove_old(x.out)
        if not os.path.isdir(os.path.dirname(x.out) or '.'):
            raise CompileError(f'the folder of {x.out} does not exist')
        if x.fpgas != 1:
            front_end(None, x.fpgas)
        with open(x.chip, encoding='utf-8') as f:
            chip = fnx.leggi_testo(f.read(), images=True)
        p = compile_chip(chip, NX, NY, x.memories_every, x.seeds, not x.no_lane, x.keep_dead_state, tell=lambda s: print(s, flush=True))
        write_files(x.out, p)
    except (CompileError, CheckFailed, search.BrokenCarry, fnx.ErroreFnx, OSError, UnicodeDecodeError) as e:
        print(f'{type(e).__name__}: {e}', file=sys.stderr)
        return 1
    print(json.dumps({k: v for k, v in p.report.items() if k not in ('seeds', 'dead_state_removed')}))
    return 0


if __name__ == '__main__':
    sys.exit(main())
