"""Compiler for F FPGAs with deadlines and, if asked, the fast lane: from an FNX-IR chip to an `isa` = 4 program, or 5 with the lane.

    python compile_multi.py CHIP.fnx --fpgas 8 --torus 18x18 --memories-every 4 --seeds 1 2 3 --exchange 1919 [--lane] [--out NAME]

Plan and results, in Italian: docs/rtl-fpga/multi-fpga/. The front end and the split between the cores are those of `compilatore-v4`, the
graph, the lane, the instruction words and the checks inside an FPGA those of `lane-compiler`; both are used from outside. Here: the words between
the FPGAs, their deadlines, one document for all, and its check. Nothing is written unless every check passes.

`cycles` in the report is the length of a Vcycle with the exchange inside: the engine never waits if a word is where it is read within
`exchange` cycles from its issue + L, with inputs that stand still or come as a flow. Whether that is true for this program is said by the bound of the
loader (`exchange_bound`, with `--transport` cycles of transport): `guaranteed` when it is not above `exchange`. A test bench that answers to the outputs of every Vcycle
needs two exchanges more: `cycles_reactive` (ISA-v4.md §5.5).
"""
import argparse
import concurrent.futures as cf
import gc
import json
import multiprocessing
import os
import sys
import tempfile
import time
import types
import weakref
from concurrent.futures.process import BrokenProcessPool

import lane
import compila4
import deadlines
import emit_multi
import fnx
import fronte
import lane_choice
import modello_v5
import placement
import program_images
import remedies
import verify_multi
from lane import compile_lane, emit_v5, lane_registers, paths
from placement import DOES_NOT_FIT, Search, place
from remedies import MARGINS  # noqa: F401
from work_folder import front_end, place_jobs, read_part, saved_front, saved_place

CompileError, CheckFailed = compile_lane.CompileError, compile_lane.CheckFailed
PARTS = (0.25, 0.15, 0.35, 0.5, 0.75)   # where a word arrives, from the earliest that its sender can to the latest that its readers can: each one is tried
HOST = 1                                # cycles in which a test bench makes the inputs from the outputs, at least
QUEUES = (2, 3, 4)                      # copies of a batch on their way (Q); the loader of the built core stops at 4
SEARCH = types.SimpleNamespace(**vars(lane.search.DEFAULTS), native=lane_choice.Options())          # how the instructions of the lane are looked for


class Options:
    def __init__(self, NX, NY, every=1, seeds=(1,), exchange=1, L=14, Lf=4, Sc=4, lane=False, rounds=10, levels=deadlines.LEVELS, parts=PARTS,
                 transport=None, back=None, depth=lane.DEPTH, search=SEARCH, network=emit_v5.RN, ports=2):
        for good, what in ((NX >= 1 and NY >= 1 and NX * NY <= compile_lane.CORES, f'torus {NX}x{NY}'), (every >= 1, f'memories in one core out of {every}'),
                           (seeds, 'no seeds'), (exchange >= 1, f'exchange {exchange}: at least 1 (ISA-v4.md §5.4)'), (L >= 3, f'L {L}: the core wants at least 3'),
                           (not lane or 2 <= Lf < L, f'Lf {Lf}: from 2 to L - 1 = {L - 1}'),
                           (transport is None or transport >= 0, f'transport {transport}'), (back is None or back >= 0, f'back {back}'), (ports >= 0, f'ports {ports}'),
                           (1 <= levels <= deadlines.LEVELS, f'levels {levels}: from 1 to {deadlines.LEVELS}'),
                           (1 <= network <= emit_v5.RN, f'network {network}: from 1 to {emit_v5.RN} registers')):
            if not good:
                raise CompileError(f'options: {what}')
        self.NX, self.NY, self.every, self.seeds, self.exchange, self.L, self.Lf, self.Sc = NX, NY, every, tuple(sorted(set(seeds))), exchange, L, Lf, Sc
        self.lane, self.rounds, self.levels, self.parts, self.depth, self.search = lane, rounds, levels, tuple(parts), depth, search
        self.transport, self.ports = transport, ports       # to know how long the exchange can be: cycles of the transport alone, registers on the ports of the FPGA (DP)
        self.back, self.back_is_given = exchange if back is None else back, back is not None         # until the sender knows that a batch was taken
        self.network = network                              # registers of the network that a core may use; fewer only to try `finish`


# ---------------------------------------------------------------------------------------------------- one FPGA, placed
def length(part, o, placed, deadline):
    """cycles of the schedule with these deadlines"""
    s = Search(part, compila4.senza_non_lette(part), placed.div, o, o.exchange, deadline)
    try:
        return s.attempt(placed.fast, o.rounds).vcpl
    except DOES_NOT_FIT:
        return None


def finish(part, o, placed, deadline, first):
    """-> `emit_multi.Part`, or why the FPGA does not fit. When the registers of the network of a core are not enough, the SENDs towards it leave later,
    and the schedule is made again"""
    W = compila4.senza_non_lette(part)
    graph = Search(part, W, placed.div, o, o.exchange, deadline).graph(placed.fast)
    try:
        result, margin, stuck = remedies.settle(graph, W, o)
        if stuck:
            raise CompileError(f'registers: core {stuck[0]} needs {graph.plan.parti[stuck[0]]} (pipeline, network, constants)')
        if result.vcpl > compile_lane.LONGEST:
            raise CompileError(f'{result.vcpl} cycles, more than the {compile_lane.LONGEST} of a program')
        values = lane_registers.allocate(graph, result, o.depth)
        made = emit_multi.Part(graph, result, values, emit_v5.memory_words(W, o.every), first)
    except DOES_NOT_FIT as e:
        return f'seed {placed.seed}: {type(e).__name__}: {e}'
    longest = max(map(len, [*made.words.values(), *(made.lane['posti'] if made.lane else ())]), default=0)
    if longest > emit_v5.P:
        return f'seed {placed.seed}: a program of {longest} words, more than the {emit_v5.P} of a core'
    made.cycles, made.delayed = result.vcpl, len(margin)
    return made


class First:
    """first value of a word of state, by name"""

    def __init__(self, values):
        self.values = values

    def __call__(self, name, j):
        return self.values[name] >> 16 * j & 0xFFFF


# ---------------------------------------------------------------------------------------------------- all of them
def _call(a):
    """the graph of an FPGA is made of millions of objects, and none of them refers back to itself: to look for such cycles would take most of the time"""
    f, part, rest = a
    collector = gc.isenabled()
    gc.disable()
    try:
        return f(read_part(part), *rest)
    finally:
        if collector:
            gc.enable()


FITS = object()


class Team:
    """runs a function on several FPGAs: here, or each one in a process of its own (the graph of an FPGA of a big chip takes gigabytes)"""

    def __init__(self, parts, processes):
        self.parts, self.processes, self.known = parts.parts, processes, weakref.WeakKeyDictionary()          # {Placed: {question: answer}}

    def ask(self, f, o, placed, deadline, *rest):
        """`f` for every `Placed`, with these deadlines -> {FPGA: answer}. What it said before for the same deadlines of the words of an FPGA is not made again: a number,
        or why not. Of a finished FPGA, too big to be kept, only that it fits: it is made again when nobody is refused, and is not in the answer otherwise"""
        keys = {p: (f.__name__, tuple(deadline.get(w, 0) for _i, w in (*x.behind.arriving, *x.behind.leaving))) for p, x in placed.items()}
        out = {p: self.known[x][keys[p]] for p, x in placed.items() if keys[p] in self.known.setdefault(x, {})}
        for again in (False, True):
            if again and any(isinstance(x, str) for x in out.values()):
                break
            new = [p for p in placed if (out.get(p) is FITS if again else p not in out)]
            for p, answer in zip(new, self.run(f, [(p, (o, placed[p], deadline, *rest)) for p in new])):
                out[p], small = answer, answer is None or isinstance(answer, (int, str))
                self.known[placed[p]][keys[p]] = answer if small else FITS
        return {p: out[p] for p in placed if out[p] is not FITS}

    def run(self, f, jobs):
        """jobs: [(FPGA, arguments)] -> the answers, in order, as they come"""
        calls = [(f, self.parts[p], rest) for p, rest in jobs]
        if self.processes == 1:
            yield from map(_call, calls)
            return
        with cf.ProcessPoolExecutor(self.processes, mp_context=multiprocessing.get_context('spawn'), max_tasks_per_child=1) as pool:
            yield from pool.map(_call, calls)


def choose_deadlines(team, o, placed, count):
    """-> (deadlines of the shortest program found, its length, what was tried). The first try has no deadline at all; then every word has its own, at some
    part of the way between the earliest that its sender can respect and the latest that its readers can wait for"""
    live = sorted(placed)
    behinds, low = [placed[p].behind for p in live], max(x.computation for x in placed.values())
    owner = {w: p for p, b in zip(live, behinds) for _i, w in b.leaving}
    tried, best = [], None

    def attempt(deadline, **what):
        nonlocal best
        if any(deadline == d for d, _what in tried):
            return
        cycles = list(team.ask(length, o, {p: placed[p] for p in live}, deadline).values())
        worst = None if None in cycles else max(cycles)
        tried.append((deadline, dict(what, cycles=worst, per_fpga=cycles)))
        if worst is not None and (best is None or worst < best[1]):
            best = deadline, worst
    attempt({w: 0 for b in behinds for _i, w in b.arriving}, part=None)
    if count and (best is None or best[1] > low):           # otherwise the exchange is hidden already
        aim = deadlines.shortest(behinds, low, best[1] if best else low + o.exchange + o.L)
        late = deadlines.latest(behinds, aim)[0]
        early = deadlines.earliest(behinds, aim, late)
        for part in o.parts:
            if best is None or best[1] > aim:
                attempt(deadlines.between(early, late, owner, part, count), part=part, aim=aim)
    if best is None:
        raise CompileError('no schedule with any deadline: ' + json.dumps([what for _d, what in tried]))
    return *best, [what for _d, what in tried]


def needed(loader):
    """cycles that a Vcycle must have for the engine to collect, look for and deliver the batches in it (carica4.py: with fewer it would wait at every Vcycle)"""
    deliver = lambda f: sum(paths.LOADER4.CICLI_LOTTO + max(1, x.passi) for x in loader.arrivi[f] if x.tipo != 'ingresso')
    return max(max(len(loader.raccolta[f]), len(loader.agenda[f]), deliver(f)) for f in range(loader.p.F))


def fit(doc, words, data):
    """-> (document, contract program, loader), with a longer Vcycle when the batches need it: the shortest one that is enough"""
    longest, short, found = None, doc['vcpl'] - 1, None     # `short`: cycles that are not enough
    while found is None or found[0]['vcpl'] - short > 1:
        p = loader = None                                   # a program in memory takes gigabytes: not one more than needed
        try:
            p, loader = compile_lane.load(doc, words, data)
            why = loader.lavoro_di_troppo
        except CompileError as e:
            why = e
        if not why:
            found = doc, p, loader
        else:
            short = doc['vcpl']
        if found:                                           # half way between the two
            cycles = (short + found[0]['vcpl']) // 2
        else:
            if not loader:
                longest = longest or compile_lane.load(dict(doc, vcpl=compile_lane.LONGEST), words, data)[1]     # too big whatever its length? If not, this does not raise
                loader = longest
            cycles = needed(loader)
            if cycles <= short:                             # a queue is too full, for example: nobody says how many cycles empty it
                cycles = short + short // 16 + 1
            if cycles > compile_lane.LONGEST:
                raise CompileError(f'no Vcycle is long enough for the batches: {why}')
        doc = dict(doc, vcpl=cycles)
    return found


def assemble(parts, F, deadline, o):
    """-> (document, words, lane file, contract program, facts for the report)"""
    shortest = max([q.cycles for q in parts] + [o.L])
    draft, words, data = emit_multi.join(parts, F, deadline, shortest, QUEUES[0], o.exchange)
    sent = {(q.p, s): t for q in parts for s, (t, _c) in q.sent.items()}
    sends = [[sent[b['da'], v['casella']] for v in b['voci'] if 'casella' in v] for b in draft['lotti']]        # the batches of the host hold a place too
    spread = max((o.L + max(ts) - min(ts) if ts else 0 for ts in sends), default=0)
    held = o.exchange + o.back + spread if sends else 0
    for cycles, Q in sorted((max(shortest, -(-held // Q)), Q) for Q in QUEUES):              # the credit (PIANO.md §3.5): a longer Vcycle, or more copies
        try:
            doc, p, loader = fit(dict(draft, vcpl=cycles, Q=Q), words, data)
            break
        except CompileError as e:
            why = e
    else:
        raise why
    cycles, room = doc['vcpl'], doc['Q'] * doc['vcpl']
    last_output = max((sent[b['da'], v['casella']] for b in doc['lotti'] if b['tipo'] == 'uscita' for v in b['voci']), default=None)
    first_input = min((b['scadenza'] for b in doc['lotti'] if b['tipo'] == 'ingresso'), default=None)
    late = [cycles + b['scadenza'] - o.L - max(sent[b['da'], v['casella']] for v in b['voci']) for b in doc['lotti'] if b['tipo'] == 'stato']
    if sends:
        late.append(room - spread - o.back if o.back_is_given else (room - spread) // 2)
    bound = None if o.transport is None else loader.scambio_massimo(o.transport, o.ports)
    reactive = cycles if None in (last_output, first_input) else last_output + o.L + 2 * o.exchange + HOST - first_input
    step = max(p.pausa_minima.values()) if doc['isa'] % 100 == 5 else max(p.hmax, 1)
    reactive = cycles if reactive <= cycles else reactive + step - 1        # the engine waits in steps (ISA-v4.md §5.3): one is not full, in each Vcycle
    # all the batches of a Vcycle, those of the host too, and each one looked at too early once: when they do not fit there may be pauses, whatever the exchange (carica4.py)
    fits = all(sum(2 * paths.LOADER4.CICLI_LOTTO + max(1, x.passi) for x in some) <= cycles for some in loader.arrivi.values())
    facts = dict(cycles=cycles, longer_for_the_batches=cycles - shortest, exchange=o.exchange, exchange_tolerated=min(late, default=None), exchange_bound=bound,
                 guaranteed=bound is not None and bound <= o.exchange and fits and doc['isa'] % 100 == 4, cycles_reactive=reactive,
                 queue_copies=doc['Q'], credit=dict(held=held, room=room), warnings=list(loader.avvisi),
                 batches=sum(b['tipo'] == 'stato' for b in doc['lotti']), deadlines=sorted({b['scadenza'] for b in doc['lotti'] if b['tipo'] == 'stato'}))
    return doc, words, data, p, facts


class NoSeed(CompileError):
    """every placement of FPGA `p` was refused"""

    def __init__(self, p, refused):
        super().__init__(f'FPGA {p}: no seed fits: {refused}')
        self.p = p


def build(team, F, o, count, made, first, refused, tell, ways=None, same=None):
    """with at most `count` deadlines for each FPGA that sends, 0: no deadline -> ({FPGA: Placed}, deadlines, what was tried, parts, *what `assemble` gives).
    `ways`: {FPGA: remedies.Ways}, to be told of the refusals. `same`: an answer of before, which comes back when the placements and the deadlines are those"""
    left = {p: list(x) for p, x in made.items()}
    while True:
        placed = {p: x[0] for p, x in left.items()}
        deadline, _cycles, tried = choose_deadlines(team, o, placed, count)
        tell(f'{count} levels, deadlines: {[(t["part"], t["cycles"]) for t in tried]}')
        if same and same[:2] == (placed, deadline):
            return same
        parts = team.ask(finish, o, placed, deadline, first)
        bad = {p: x for p, x in parts.items() if isinstance(x, str)}
        if not bad:
            return placed, deadline, tried, list(parts.values()), *assemble(list(parts.values()), F, deadline, o)
        for p, x in bad.items():
            refused.append(f'FPGA {p}, {x}')
            tell(f'FPGA {p}: {x}')
            if ways:
                ways[p].full.append((left[p][0], deadline, x))
            left[p].pop(0)
            if not left[p]:
                raise NoSeed(p, refused)


def levels(team, F, o, made, first, refused, tell, ways=None):
    """-> (the shortest of the programs of `build`, or None; why not the first time; the FPGA whose placements were all refused, or None)"""
    best = last = why = stuck = None
    for count in range(o.levels, -1, -1):      # fewer batches when the many do not fit in the Vcycle, or the registers
        try:
            last = build(team, F, o, count, made, first, refused, tell, ways, last)
        except CompileError as e:
            tell(f'{count} levels: {e}')
            why = why or e.with_traceback(None)             # it would keep alive the FPGAs that were finished
            stuck = e.p if stuck is None and isinstance(e, NoSeed) else stuck
            continue
        if best is None or last[-1]['cycles'] < best[-1]['cycles']:
            best = last
        if not last[-1]['longer_for_the_batches']:
            break
    return best, why, stuck


def other_ways(team, F, o, made, first, refused, tell):
    """`levels`; when it finds nothing because all the placements of an FPGA are refused, with the other placements of `remedies` in their place -> (what `build` gives, {FPGA: how})"""
    ways = {p: remedies.Ways(team, o, p, x, tell) for p, x in made.items()}
    lists, made = {p: iter(x) for p, x in ways.items()}, dict(made)
    best, why, stuck = levels(team, F, o, made, first, refused, tell, ways)
    while best is None and stuck is not None:
        new = next(lists[stuck], None)
        if new is None:
            break
        made[stuck] = new
        tell(f'FPGA {stuck}: {len(new)} placements {ways[stuck].name}')
        best, _why, stuck = levels(team, F, o, made, first, refused, tell, ways)
    if best is None:
        raise why
    return best, {p: x.name for p, x in ways.items() if x.name}


class Program:
    """`doc`, `words`, `data`: the program; `machine`: as the reference machine reads it; `front`: the chip in parts; `report`: numbers for people"""


def compile_chip(f, F, o, keep_dead_state=False, partition=None, processes=1, folder=None, tell=lambda *_: None):
    """`f`: the FNX-IR; with a `folder`, where the front end and the splits between the cores stay for the next time, `f` and `partition` are names of files"""
    t0 = time.time()
    fr = saved_front(f, F, o, keep_dead_state, partition, folder, processes) if folder else front_end(f, F, o, keep_dead_state, partition, tell=tell)
    first, live, team = First(fr.first), fr.parts.live(), Team(fr.parts, processes)
    if not live:
        raise CompileError('the chip is empty: no register, no memory, no input, no output')
    tell(f'front end: words between the FPGAs {fr.exchanged}; {time.time() - t0:.0f} s')
    jobs = place_jobs(fr.parts, live, o, folder) if folder else [(p, (o, s)) for s in o.seeds for p in live]
    made, refused = {p: [] for p in live}, []
    for (p, _a), x in zip(jobs, team.run(saved_place if folder else place, jobs)):
        (refused if isinstance(x, str) else made[p]).append(x)
        tell(f'FPGA {p}: ' + (x if isinstance(x, str) else f'seed {x.seed}, {x.computation} cycles without the exchange, {len(x.fast)} instructions in the lane') +
             f'; {time.time() - t0:.0f} s')
    for p in live:
        if not made[p]:
            raise CompileError(f'FPGA {p}: no seed fits: {refused}')
        made[p].sort(key=lambda x: (x.computation, x.seed))
    best, remedied = other_ways(team, F, o, made, first, refused, tell)
    placed, deadline, tried, parts, *program, facts = best
    out = Program()
    out.front, out.removed, out.first = fr, fr.removed, fr.first
    out.doc, out.words, out.data, out.machine = program
    if not out.machine.reattivo:
        raise CheckFailed('a test bench that answers to the outputs would block the machine')
    errors, counts = verify_multi.check(out.doc, out.words, out.data, fr.parts, fr.first, o.every)
    if errors:
        raise CheckFailed(f'the program does not compute the chip: {errors}')
    if fr.images:
        out.doc = program_images.attach(out.doc, fr.images, fr.derived)
        try:
            cores = [*out.doc['core'], *(dict(c, core=o.NX * o.NY) for c in out.doc.get('corsie', ()))]            # it looks for the first values there
            program_images.check(dict(out.doc, core=cores), fr.chip, fr.images, fr.reads)
            out.machine = modello_v5.Programma(out.doc, out.words, out.data, images=True) if out.doc['isa'] == 105 else lane.MODEL4.Programma(out.doc, out.words, images=True)
        except (program_images.ImagesError, lane.MODEL4.ErroreV4, modello_v5.ErroreV4, modello_v5.Errore) as e:
            raise CheckFailed(f'first contents of the memories: {e}') from None
    out.deadline, out.placed, out.every, out.delayed = deadline, placed, o.every, sum(q.delayed for q in parts)
    if fr.reads and not fr.images:                          # the contract has a list for them (`derivati`) only with first contents
        facts['warnings'].append(f'{len(fr.reads)} registers hold a read of a memory made one cycle early: a host that writes the registers or the memories of this program while it stands still '
                                 'has to write those too (ISA-v4.md §6.3), and the program does not say how')
    if remedied:
        facts['placed_again'] = remedied
    out.report = dict(isa=out.doc['isa'], fpgas=F, **facts, seeds={p: x.seed for p, x in placed.items()}, computation={p: min(x.computation, facts['cycles']) for p, x in placed.items()},
                      tried=tried, refused=refused, counts=counts, words_between_fpgas=fr.exchanged, early_reads=len(fr.reads),
                      dead_state_removed=len(fr.removed), torus=[o.NX, o.NY], memories_every=o.every, latencies=dict(L=o.L, Lf=o.Lf, Sc=o.Sc), stop_word=False,
                      seconds=round(time.time() - t0, 1))
    return out


def remove_old(name):
    compile_lane.remove_old(name)
    for x in ('.removed.txt', '.removed.txt.tmp'):
        if os.path.exists(name + x):
            os.remove(name + x)


def write_files(name, p):
    """all or nothing. First the state that no output depends on (`run_chip.py` wants its names): when the document is there, everything is"""
    new = name + '.removed.txt.tmp'
    try:
        with open(new, 'w', encoding='utf-8') as f:
            f.write('\n'.join(p.removed))
        os.replace(new, name + '.removed.txt')
        compile_lane.write_files(name, p)
    except OSError:
        remove_old(name)
        raise


def main(argv=None):
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('chip')
    a.add_argument('--fpgas', type=int, default=8)
    a.add_argument('--torus', required=True, metavar='NXxNY')
    a.add_argument('--memories-every', type=int, default=4, metavar='N')
    a.add_argument('--seeds', type=int, nargs='+', default=[1, 2, 3])
    a.add_argument('--exchange', type=int, required=True, metavar='X', help='cycles from issue + L of the last word of a batch to when it can be read in the other FPGA')
    a.add_argument('--transport', type=int, metavar='T', help='cycles of the transport alone, to know whether X holds for this program')
    a.add_argument('--levels', type=int, default=deadlines.LEVELS, metavar='N', help='at most N deadlines for the words that an FPGA sends: with fewer there are fewer batches, and the exchange that the circuit can make is shorter')
    a.add_argument('--L', type=int, default=14, help='stages of a normal core')
    a.add_argument('--lane', action='store_true')
    a.add_argument('--keep-dead-state', action='store_true')
    a.add_argument('--partition', help='split between the FPGAs already made (NAME.lavoro/divisione.json of the compiler v4)')
    a.add_argument('--processes', type=int, default=1)
    a.add_argument('--work', metavar='FOLDER', help='where the front end and the splits between the cores stay, to be used again (without it: a folder that is removed at the end)')
    a.add_argument('--out', required=True, metavar='NAME')
    x = a.parse_args(argv)
    try:
        NX, NY = map(int, x.torus.split('x'))
    except ValueError:
        a.error('--torus wants two numbers, for example 18x18')
    try:
        remove_old(x.out)
        if not 1 <= x.fpgas <= 8:
            raise CompileError(f'{x.fpgas} FPGAs: from 1 to 8')
        if x.processes < 1:
            raise CompileError(f'{x.processes} processes')
        o = Options(NX, NY, x.memories_every, x.seeds, x.exchange, x.L, lane=x.lane, transport=x.transport, levels=x.levels)
        with tempfile.TemporaryDirectory(dir=os.path.dirname(os.path.abspath(x.out))) as own:
            if x.work:
                os.makedirs(x.work, exist_ok=True)
            p = compile_chip(x.chip, x.fpgas, o, x.keep_dead_state, x.partition, x.processes, x.work or own, lambda s: print(s, flush=True))
        write_files(x.out, p)
    except BrokenProcessPool:
        print('a process of the compiler was stopped, perhaps because the memory was not enough: fewer --processes', file=sys.stderr)
        return 1
    except (CompileError, CheckFailed, lane.search.BrokenCarry, fnx.ErroreFnx, fronte.ErroreFronte, OSError, UnicodeDecodeError) as e:
        print(f'{type(e).__name__}: {e}', file=sys.stderr)
        return 1
    print(json.dumps({k: v for k, v in p.report.items() if k not in ('tried', 'computation')}))
    return 0


if __name__ == '__main__':
    sys.exit(main())
