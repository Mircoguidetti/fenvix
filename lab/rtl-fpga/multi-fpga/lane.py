"""The lane compiler (`../lane-compiler`, one FPGA) seen from here: its modules, none of them changed, plus private copies of the two whose
behaviour changes with several FPGAs.

`schedule(graph, rounds, depth)` is its schedule with one rule more: a node does not start before `graph.heads()`. The C++ is its text with the
replacements of HEADS, each found exactly once; with all heads 0 the result is the same (proof `same` of tests.py).
"""
import ctypes
import os
import sys
import types

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
LAB = os.path.abspath(os.path.join(HERE, '..'))
LANE = os.path.join(LAB, 'lane-compiler')
sys.path.insert(1, LANE)

import paths  # noqa: E402  (first: it puts every other folder in the path, in the right order)
import compile_lane  # noqa: E402, F401
import emit_v5  # noqa: E402, F401
import graph as one_fpga  # noqa: E402
import lane_registers  # noqa: E402, F401
import modello_v5  # noqa: E402
import verify_program  # noqa: E402, F401

HEADS = (
    ('static vector<int> topological_order(', 'static const int *HEAD;      // first cycle of each node: the deadline of the batch for an XRCV, 0 for most\n'
     'extern "C" void set_heads(const int *h) { HEAD = h; }\n\nstatic vector<int> topological_order('),
    ('ready_at(n, 0), missing(n, 0);', 'ready_at(HEAD, HEAD + n), missing(n, 0);'),
    ('waiting.push({0, -priority[i], i});', 'waiting.push({HEAD[i], -priority[i], i});'),
    ('if (idle > longest) return STUCK;', 'if (idle > longest && waiting.empty()) return STUCK;'),
    ('            out.push_back({z, t[z] - t[from[best]] - cost[best]});', '            if (HEAD[z] > t[from[best]] + cost[best]) break;      // the deadline held it, not its predecessor\n'
     '            out.push_back({z, t[z] - t[from[best]] - cost[best]});'),
    ('        out.push_back({z, t[z]});\n        return out;', '        out.push_back({z, t[z] - HEAD[z]});\n        return out;'))


def built_folder():
    """where the C++ programs go once they are built; nobody else may write there"""
    os.makedirs(_schedule.BUILT, mode=0o700, exist_ok=True)
    folder = os.path.realpath(_schedule.BUILT)              # the folder that is looked at is the one that is used, whatever a link says later
    if os.stat(folder).st_uid != os.getuid() or os.stat(folder).st_mode & 0o022:
        raise PermissionError(f'{folder}: other users can write here, so nothing is used from it')
    return folder


_schedule = modello_v5.copia_privata(os.path.join(LANE, 'schedule.py'), 'schedule_with_heads')
search = modello_v5.copia_privata(os.path.join(LANE, 'search.py'), 'search_with_heads')
ScheduleStuck, DEPTH = _schedule.ScheduleStuck, _schedule.DEPTH
search.ScheduleStuck = ScheduleStuck
_library = _schedule.library


def _source():
    with open(os.path.join(LANE, 'schedule.cpp'), encoding='utf-8') as f:
        text = f.read()
    for old, new in HEADS:
        if text.count(old) != 1:
            raise RuntimeError(f'schedule.cpp has changed: {old!r}')
        text = text.replace(old, new)
    name = os.path.join(built_folder(), f'schedule-heads-{os.getpid()}.cpp')
    with open(name, 'w', encoding='utf-8') as f:
        f.write(text)
    return name


_loaded = []


def library():
    if not _loaded:
        source = _source()
        try:
            _loaded.append(_library(source))
        finally:
            os.remove(source)
    return _loaded[0]


def schedule(graph, rounds=0, depth=DEPTH):
    heads, lib = np.array(graph.heads(), dtype=np.int32), library()

    def run(*a):
        lib.set_heads(heads.ctypes.data_as(ctypes.POINTER(ctypes.c_int32)))
        return lib.lane_schedule(*a)
    _schedule.library = lambda: types.SimpleNamespace(lane_schedule=run)
    return _schedule.schedule(graph, rounds, depth)


search.schedule = schedule
Graph, GraphError, Chains, with_lane, SENDS = one_fpga.Graph, one_fpga.GraphError, one_fpga.Chains, one_fpga.with_lane, one_fpga.SENDS
MODEL4, LOADER4 = paths.MODEL4, paths.LOADER4
