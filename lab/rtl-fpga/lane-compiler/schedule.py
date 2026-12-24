"""Python side of `schedule.cpp`: builds it once, hands over the graph, reads back cycle, slot, port and bank of every node."""
import ctypes
import hashlib
import os
import subprocess
import tempfile

import numpy as np

import paths

SOURCE = os.path.join(paths.HERE, 'schedule.cpp')
BUILT = os.environ.get('FNX_COSTRUITI', os.path.join(tempfile.gettempdir(), f'fnx-lane-compiler-{os.getuid()}'))
KINDS = {'op': 0, 'invio': 1, 'scrivi': 2, 'copia': 3, 'xinvio': 4}
FIELDS = 4
DEPTH = 256                             # registers in a lane bank
WHY = {-1: 'more than a million cycles', -2: 'no node can issue any more, the lane banks are full', -3: 'the graph has a loop'}
_library = {}


class ScheduleStuck(Exception):
    """no schedule exists with this choice of lane instructions"""


def library(source=SOURCE):
    if source not in _library:
        os.makedirs(BUILT, mode=0o700, exist_ok=True)
        if os.stat(BUILT).st_uid != os.getuid() or os.stat(BUILT).st_mode & 0o022:
            raise PermissionError(f'{BUILT}: other users can write here, so nothing is loaded from it')
        with open(source, 'rb') as f:
            name = os.path.join(BUILT, f'schedule-{hashlib.sha256(f.read()).hexdigest()[:16]}.so')
        if not os.path.exists(name):
            part = f'{name}.{os.getpid()}'
            subprocess.run([os.environ.get('CXX', 'g++'), '-O2', '-shared', '-fPIC', '-o', part, source], check=True)
            os.replace(part, name)
        _library[source] = ctypes.CDLL(name)
    return _library[source]


def read_fields(z):
    """the values that a node reads, by operand field"""
    if z.tipo == 'scrivi':
        return [z.legge[0]] * 2         # OR x, next, next
    return z.legge


class Schedule:
    """`vcpl`, `history` (one VCPL per round, negative where it stopped), `chain` (critical chain, node numbers), `slot`, `port`: per node,
    `bank`: per value, only the lane ones (-1: none)."""


def fixed_values(graph):
    """lane registers held for the whole Vcycle, in the order in which they get a bank: copies in the arrival banks, then masters and
    constants in the slot banks"""
    P, lane = graph.plan, graph.lane
    copies = sorted(x for x, cores in P.copie.items() if lane in cores)
    masters = sorted(x for x, core in P.padrone.items() if core == lane)
    return [(x, 0) for x in copies] + [(x, 1) for x in masters + sorted(P.cost.get(lane, ()))]


def schedule(graph, rounds=0, depth=DEPTH):
    """writes the issue cycle in every node -> Schedule. `rounds`: how many times the priorities are corrected."""
    zs, n = graph.nodes, len(graph.nodes)
    ints = lambda v: np.array(list(v), dtype=np.int32)
    # values are any integers: here they become 0, 1, 2 ... in the same order, because the order decides the ties
    fixed = fixed_values(graph)
    names = sorted({x for z in zs for x in (*z.legge, z.scrive, z.x) if x is not None} | {x for x, _g in fixed} | set(graph.plan.posto_uscita))
    number = {x: i for i, x in enumerate(names)}
    reads = np.full((n, FIELDS), -1, dtype=np.int32)
    writes = np.full(n, -1, dtype=np.int32)
    for i, z in enumerate(zs):
        r = [number[x] for x in read_fields(z)]
        reads[i, :len(r)] = r
        w = z.x if z.tipo in ('invio', 'copia', 'scrivi') else z.scrive
        writes[i] = -1 if w is None else number[w]
    keeps = np.zeros(len(names), dtype=np.int32)
    keeps[[number[x] for x in graph.plan.posto_uscita]] = 1
    start = np.zeros(n + 1, dtype=np.int32)
    start[1:] = np.cumsum([len(s) for s in graph.succ])
    given = [ints(KINDS[z.tipo] for z in zs), ints(z.core for z in zs), ints(z.dest if z.dest is not None else -1 for z in zs),
             ints(graph.duration(z) for z in zs), start, ints(s for v in graph.succ for s, _c in v), ints(c for v in graph.succ for _s, c in v),
             np.ascontiguousarray(reads), writes, keeps]
    fixed_v, fixed_g = ints(number[x] for x, _g in fixed), ints(g for _x, g in fixed)
    t, slot, port, chain = (np.zeros(max(n, 1), dtype=np.int32) for _ in range(4))
    bank, history, size = np.zeros(max(len(names), 1), dtype=np.int32), np.zeros(rounds + 1, dtype=np.int32), np.zeros(1, dtype=np.int32)
    ptr = lambda a: a.ctypes.data_as(ctypes.POINTER(ctypes.c_int32))
    s = Schedule()
    s.history, s.chain, s.slot, s.port, s.bank, s.vcpl = [], [], [], [], {}, 1
    if not n:
        return s
    v = library().lane_schedule(n, len(names), graph.NX, graph.NY, graph.L, graph.Lf, graph.Sc, depth, *map(ptr, given), len(fixed),
                                ptr(fixed_v), ptr(fixed_g), rounds, *map(ptr, (t, slot, port, bank, history, chain, size)))
    if v < 0:
        raise ScheduleStuck(WHY[v])
    s.vcpl, s.history = v, history.tolist()
    s.chain, s.slot, s.port = chain[:size[0]].tolist(), slot.tolist(), port.tolist()
    s.bank = {x: b for x, b in zip(names, bank.tolist()) if b >= 0}
    for z, q in zip(zs, t.tolist()):
        z.t = q
    return s
