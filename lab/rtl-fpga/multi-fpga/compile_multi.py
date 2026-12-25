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
import hashlib
import json
import multiprocessing
import os
import pickle
import sys
import tempfile
import time

import lane
import compila4
import deadlines
import dividi4
import emit_multi
import fnx
import fronte
import modello_v5
import morti
import placement
import program_images
import registri4
import verify_multi
from lane import compile_lane, emit_v5, lane_registers, paths
from legalizza import ErroreLegalizza
from placement import DOES_NOT_FIT, Search, place

CompileError, CheckFailed = compile_lane.CompileError, compile_lane.CheckFailed
SHARES = (0.5, 0.35, 0.7, 1)             # how late a word may arrive, as a part of the Vcycle: each one is tried
MARGINS = (200, 60, 15, 0)              # how many cycles before its first reader a delayed SEND may arrive, at most (as in registri4.py)
HOST = 1                                # cycles in which a test bench makes the inputs from the outputs, at least
QUEUES = (2, 3, 4)                      # copies of a batch on their way (Q); the loader of the built core stops at 4


class Options:
    def __init__(self, NX, NY, every=1, seeds=(1,), exchange=1, L=14, Lf=4, Sc=4, lane=False, rounds=10, levels=deadlines.LEVELS, shares=SHARES,
                 transport=None, back=None, depth=lane.DEPTH, search=lane.search.DEFAULTS, network=emit_v5.RN, ports=2):
        for good, what in ((NX >= 1 and NY >= 1 and NX * NY <= compile_lane.CORES, f'torus {NX}x{NY}'), (every >= 1, f'memories in one core out of {every}'),
                           (seeds, 'no seeds'), (exchange >= 1, f'exchange {exchange}: at least 1 (ISA-v4.md §5.4)'), (L >= 3, f'L {L}: the core wants at least 3'),
                           (not lane or 2 <= Lf < L, f'Lf {Lf}: from 2 to L - 1 = {L - 1}'),
                           (1 <= levels <= deadlines.LEVELS, f'levels {levels}: from 1 to {deadlines.LEVELS}'),
                           (1 <= network <= emit_v5.RN, f'network {network}: from 1 to {emit_v5.RN} registers')):
            if not good:
                raise CompileError(f'options: {what}')
        self.NX, self.NY, self.every, self.seeds, self.exchange, self.L, self.Lf, self.Sc = NX, NY, every, tuple(sorted(set(seeds))), exchange, L, Lf, Sc
        self.lane, self.rounds, self.levels, self.shares, self.depth, self.search = lane, rounds, levels, tuple(shares), depth, search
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
    graph, margin, R, RN = Search(part, W, placed.div, o, o.exchange, deadline).graph(placed.fast), {}, emit_v5.R, o.network
    try:
        while True:
            result, plan = lane.schedule(graph, o.rounds, o.depth), graph.plan
            outside = [c for c in registri4.scegli(plan, W, R, RN) if c != graph.lane]       # the lane has its own registers
            if not outside:
                break
            for c in outside:
                pipe, network, constants = plan.parti[c]
                margin[c] = margin.get(c, -1) + 1
                if network <= RN or pipe > R - emit_v5.RN or network - plan.picco[c][1] >= RN or margin[c] == len(MARGINS):
                    raise CompileError(f'registers: core {c} needs {plan.parti[c]} (pipeline, network, constants)')
            graph.later = {z.n: max(0, plan.prima[z.dest, z.x] - lane.Graph.duration(graph, z) - MARGINS[margin[z.dest]])
                           for z in graph.nodes if z.tipo == 'invio' and z.dest in margin}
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
class Parts:
    """the FPGAs of a chip, in memory or in files that are read when they are needed (big chips: one FPGA at a time)"""

    def __init__(self, parts):
        self.parts = parts                                  # for each FPGA: a `fronte.Fpga`, the name of its file, or None when it is empty

    def __getitem__(self, p):
        return _read(self.parts[p])

    def __iter__(self):
        return (self[p] for p in range(len(self.parts)))

    def live(self):
        return [p for p, q in enumerate(self.parts) if q]


def _read(part):
    if not isinstance(part, str):
        return part
    with open(part, 'rb') as f:
        return pickle.load(f)


def _write(name, x):
    with open(name + '.tmp', 'wb') as f:
        pickle.dump(x, f, protocol=4)
    os.replace(name + '.tmp', name)


def _call(a):
    f, part, rest = a
    return f(_read(part), *rest)


class Team:
    """runs a function on several FPGAs: here, or each one in a process of its own (the graph of an FPGA of a big chip takes gigabytes)"""

    def __init__(self, parts, processes):
        self.parts, self.processes = parts.parts, processes

    def run(self, f, jobs):
        """jobs: [(FPGA, arguments)] -> the answers, in order, as they come"""
        calls = [(f, self.parts[p], rest) for p, rest in jobs]
        if self.processes == 1:
            yield from map(_call, calls)
            return
        with cf.ProcessPoolExecutor(self.processes, mp_context=multiprocessing.get_context('spawn'), max_tasks_per_child=1) as pool:
            yield from pool.map(_call, calls)


def choose_deadlines(team, o, placed, count):
    """-> (deadlines of the shortest program found, its length, what was tried). The first try has no deadline at all"""
    behinds, live = [x.behind for x in placed.values()], sorted(placed)
    aim, tried, seen = max(x.computation for x in placed.values()), [], set()
    best = None

    def attempt(deadline, what):
        nonlocal best
        key = tuple(sorted(deadline.items()))
        if key in seen:
            return
        seen.add(key)
        cycles = list(team.run(length, [(p, (o, placed[p], deadline)) for p in live]))
        worst = None if None in cycles else max(cycles)
        tried.append(dict(what, cycles=worst, per_fpga=cycles))
        if worst is not None and (best is None or worst < best[1]):
            best = deadline, worst
    words = {w: 0 for b in behinds for _i, w in b.arriving}
    attempt(words, dict(share=0))
    if best is None or best[1] > aim:                       # otherwise the exchange is hidden already
        aim = deadlines.shortest(behinds, aim, best[1] if best else aim + o.exchange + o.L)
        for share in o.shares:
            attempt(deadlines.levels(deadlines.latest(behinds, aim, share)[0], count), dict(share=share, aim=aim))
    if best is None:
        raise CompileError('no schedule with any deadline: ' + json.dumps(tried))
    return *best, tried


def needed(loader):
    """cycles that a Vcycle must have for the engine to collect, look for and deliver the batches in it (carica4.py: with fewer it would wait at every Vcycle)"""
    deliver = lambda f: sum(paths.LOADER4.CICLI_LOTTO + max(1, x.passi) for x in loader.arrivi[f] if x.tipo != 'ingresso')
    return max(max(len(loader.raccolta[f]), len(loader.agenda[f]), deliver(f)) for f in range(loader.p.F))


def fit(doc, words, data, tries=30):
    """-> (document, contract program, loader), with a longer Vcycle when the batches need it"""
    why = 'the engine would stop at every Vcycle'
    for _ in range(tries):
        try:
            p, loader = compile_lane.load(doc, words, data)
            if not loader.lavoro_di_troppo:
                return doc, p, loader
            least = doc['vcpl'] + 1
        except CompileError as e:
            why, least = e, doc['vcpl'] * 17 // 16 + 1      # too big whatever its length? If not, the next try does not raise
            _p, loader = compile_lane.load(dict(doc, vcpl=compile_lane.LONGEST), words, data)
        need = needed(loader)
        doc = dict(doc, vcpl=need if need > doc['vcpl'] else least)
        if doc['vcpl'] > compile_lane.LONGEST:
            break
    raise CompileError(f'no Vcycle is long enough for the batches: {why}')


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
    facts = dict(cycles=cycles, longer_for_the_batches=cycles - shortest, exchange=o.exchange, exchange_tolerated=min(late, default=None), exchange_bound=bound,
                 guaranteed=bound is not None and bound <= o.exchange and doc['isa'] % 100 == 4, cycles_reactive=reactive,
                 queue_copies=doc['Q'], credit=dict(held=held, room=room), warnings=loader.avvisi,
                 batches=sum(b['tipo'] == 'stato' for b in doc['lotti']), deadlines=sorted({b['scadenza'] for b in doc['lotti'] if b['tipo'] == 'stato'}))
    return doc, words, data, p, facts


class Front:
    """the chip after the front end: `parts`, `first` {register: first value}, `removed` (state that no output needs), and what the first contents of the memories want"""


def front_end(f, F, o, keep_dead_state=False, partition=None, folder=None, processes=1, tell=lambda *_: None):
    """`f`: the FNX-IR, or the name of its file. With a `folder` the FPGAs go there"""
    if isinstance(f, str):
        with open(f, encoding='utf-8') as h:
            f = fnx.leggi_testo(h.read(), images=True)
    if isinstance(partition, str):
        partition = fronte.divisione_da_file(partition, F)
    f, images = f.take_images()
    out = Front()
    out.removed = []
    try:
        if not keep_dead_state:
            f, out.removed = morti.togli(f)
        images = {n: x for n, x in images.items() if n not in set(out.removed)}
        fr = fronte.prepara(f.with_images(images) if images else f, F, partition, cartella=folder, processi=processes, detto=tell, images=True,
                            fits=lambda words, limit=None: dividi4.memories_fit(words, o.NX * o.NY, o.every, limit))
    except morti.ErroreMorti:
        raise CompileError('no output depends on a register or a memory: use --keep-dead-state') from None
    except (ErroreLegalizza, fronte.ErroreFronte) as e:
        raise CompileError(str(e)) from None
    out.first, out.exchanged = {n: init for n, (_w, init, _p) in fr.stati.items()}, fr.info['lette']
    out.images, out.derived, out.reads, out.chip = fr.images, fr.derivati, fr.letture, fr.di if fr.images else None
    out.parts = Parts(fr.fpga)
    if folder:
        names = [q and os.path.join(folder, f'part{q.p}.pkl') for q in fr.fpga]
        for name, q in zip(names, fr.fpga):
            if q:
                _write(name, q)
        out.parts = Parts(names)
    return out


def _sha(*names):
    h = hashlib.sha256()
    for n in names:
        with open(n, 'rb') as f:
            h.update(hashlib.file_digest(f, 'sha256').digest())
    return h.hexdigest()[:16]


def _sources(*folders):
    return sorted(os.path.join(d, x) for d in folders for x in os.listdir(d) if x.endswith(('.py', '.cpp')))


def saved_front(chip, F, o, keep_dead_state, partition, folder, processes):
    """`front_end` in a process of its own, which gives its memory back; or what an earlier compilation of the same chip left in the folder"""
    own = [] if partition else [o.NX * o.NY, o.every]       # only the search of a partition looks at the cores
    key = [_sha(chip, *([partition] if partition else []), *_sources(paths.LAB + '/compilatore-v4', paths.LAB + '/fase1', paths.LAB + '/fase3/modello')), F, keep_dead_state, *own]
    name = os.path.join(folder, 'front.pkl')
    if os.path.exists(name):
        old, front = _read(name)
        if old == key:
            return front
    with cf.ProcessPoolExecutor(1, mp_context=multiprocessing.get_context('spawn')) as pool:
        front = pool.submit(front_end, chip, F, o, keep_dead_state, partition, folder, processes).result()
    _write(name, (key, front))
    return front


def saved_place(part, o, seed, folder):
    """`place`, or what it answered before: the exchange and the deadlines do not count here"""
    key = _sha(os.path.join(folder, f'part{part.p}.pkl'), *(os.path.join(lane.HERE, x) for x in ('lane.py', 'multi_graph.py', 'placement.py')), *_sources(lane.LANE, paths.LAB + '/compilatore-v4'))
    name = os.path.join(folder, f'placed{part.p}-{o.NX}x{o.NY}-{o.every}-{o.L}-{o.Lf}-{o.Sc}-{int(o.lane)}-{seed}-{key}.pkl')
    if not os.path.exists(name):
        _write(name, place(part, o, seed))
    out = _read(name)
    if not isinstance(out, str):
        out.behind.X = o.exchange
    return out


def build(team, F, o, count, made, first, refused, tell):
    """with at most `count` deadlines -> ({FPGA: Placed}, deadlines, what was tried, parts, *what `assemble` gives)"""
    left = {p: list(x) for p, x in made.items()}
    while True:
        placed = {p: x[0] for p, x in left.items()}
        deadline, _cycles, tried = choose_deadlines(team, o, placed, count)
        tell(f'{count} levels, deadlines: {[(t.get("share"), t["cycles"]) for t in tried]}')
        parts = list(team.run(finish, [(p, (o, placed[p], deadline, first)) for p in placed]))
        bad = {p: x for p, x in zip(placed, parts) if isinstance(x, str)}
        if not bad:
            return placed, deadline, tried, parts, *assemble(parts, F, deadline, o)
        for p, x in bad.items():
            refused.append(f'FPGA {p}, {x}')
            tell(f'FPGA {p}: {x}')
            left[p].pop(0)
            if not left[p]:
                raise CompileError(f'FPGA {p}: no seed fits: {refused}')


class Program:
    """`doc`, `words`, `data`: the program; `machine`: as the reference machine reads it; `front`: the chip in parts; `report`: numbers for people"""


def compile_chip(f, F, o, keep_dead_state=False, partition=None, processes=1, folder=None, tell=lambda *_: None):
    """`f`: the FNX-IR; with a `folder`, where the front end and the splits between the cores stay for the next time, `f` and `partition` are names of files"""
    t0 = time.time()
    fr = saved_front(f, F, o, keep_dead_state, partition, folder, processes) if folder else front_end(f, F, o, keep_dead_state, partition, tell=tell)
    first, live, team = First(fr.first), fr.parts.live(), Team(fr.parts, processes)
    tell(f'front end: words between the FPGAs {fr.exchanged}; {time.time() - t0:.0f} s')
    jobs = [(p, (o, s, folder) if folder else (o, s)) for s in o.seeds for p in live]
    made, refused = {p: [] for p in live}, []
    for (p, _a), x in zip(jobs, team.run(saved_place if folder else place, jobs)):
        (refused if isinstance(x, str) else made[p]).append(x)
        tell(f'FPGA {p}: ' + (x if isinstance(x, str) else f'seed {x.seed}, {x.computation} cycles without the exchange, {len(x.fast)} instructions in the lane') +
             f'; {time.time() - t0:.0f} s')
    for p in live:
        if not made[p]:
            raise CompileError(f'FPGA {p}: no seed fits: {refused}')
        made[p].sort(key=lambda x: (x.computation, x.seed))
    best, why = None, None
    for count in sorted({o.levels, min(o.levels, 3), 1}, reverse=True):      # fewer batches when the many do not fit in the Vcycle, or the registers
        try:
            new = build(team, F, o, count, made, first, refused, tell)
        except CompileError as e:
            tell(f'{count} levels: {e}')
            why = why or e
            continue
        if best is None or new[-1]['cycles'] < best[-1]['cycles']:
            best = new
        if not new[-1]['longer_for_the_batches']:
            break
    if best is None:
        raise why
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
    out.report = dict(isa=out.doc['isa'], fpgas=F, **facts, seeds={p: x.seed for p, x in placed.items()}, computation={p: x.computation for p, x in placed.items()},
                      tried=tried, refused=refused, counts=counts, words_between_fpgas=fr.exchanged, early_reads=len(fr.reads),
                      dead_state_removed=len(fr.removed), torus=[o.NX, o.NY], memories_every=o.every, latencies=dict(L=o.L, Lf=o.Lf, Sc=o.Sc), stop_word=False,
                      seconds=round(time.time() - t0, 1))
    return out


def main(argv=None):
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('chip')
    a.add_argument('--fpgas', type=int, default=8)
    a.add_argument('--torus', required=True, metavar='NXxNY')
    a.add_argument('--memories-every', type=int, default=4, metavar='N')
    a.add_argument('--seeds', type=int, nargs='+', default=[1, 2, 3])
    a.add_argument('--exchange', type=int, required=True, metavar='X', help='cycles from issue + L of the last word of a batch to when it can be read in the other FPGA')
    a.add_argument('--transport', type=int, metavar='T', help='cycles of the transport alone, to know whether X holds for this program')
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
        compile_lane.remove_old(x.out)
        if not 1 <= x.fpgas <= 8:
            raise CompileError(f'{x.fpgas} FPGAs: from 1 to 8')
        o = Options(NX, NY, x.memories_every, x.seeds, x.exchange, x.L, lane=x.lane, transport=x.transport)
        with tempfile.TemporaryDirectory(dir=os.path.dirname(os.path.abspath(x.out))) as own:
            if x.work:
                os.makedirs(x.work, exist_ok=True)
            p = compile_chip(x.chip, x.fpgas, o, x.keep_dead_state, x.partition, x.processes, x.work or own, lambda s: print(s, flush=True))
        compile_lane.write_files(x.out, p)
        with open(x.out + '.removed.txt', 'w', encoding='utf-8') as f:            # the state that no output depends on: `run_chip.py` wants its names
            f.write('\n'.join(p.removed))
    except (CompileError, CheckFailed, lane.search.BrokenCarry, fnx.ErroreFnx, fronte.ErroreFronte, OSError, UnicodeDecodeError) as e:
        print(f'{type(e).__name__}: {e}', file=sys.stderr)
        return 1
    print(json.dumps({k: v for k, v in p.report.items() if k not in ('tried', 'computation')}))
    return 0


if __name__ == '__main__':
    sys.exit(main())
