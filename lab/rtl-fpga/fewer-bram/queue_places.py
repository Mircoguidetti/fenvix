#!/usr/bin/env python3
"""How many places of the queue of the XSENDs a compiled program really uses, counted by two programs that share nothing: the check of the batches of the
compiler (check_batches.collection, which adds up arrivals and departures) and queue_by_cycle.fullest (which plays every cycle). They must agree on every FPGA.

It reads what a run of compila4.py leaves (NAME.lavoro) and does again only the schedules: the program of today, and the ones that send early.
  python queue_places.py ROCKET NAME.lavoro --compiler <lab/rtl-fpga/compilatore-v4> [--exchange 1378 2288] [--batches 1 2] [--processes 2]
rc 1 if the two counts differ. With the Python that has kahypar and numpy (compilatore-v4/LEGGIMI.md). The Vcycles are taken one right after the other, which
is the worst case: the exchange can only put time between them."""
import argparse
import collections
import math
import os
import re
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.dont_write_bytecode = True
CORES_TAKEN, STAGES = 8, 2                                           # CN and DT of the CL (core-v4-shell/rtl/fnx_cl_f2.sv)


def counts(doc, program, batches, CB, period, fullest, fault=False):
    """{FPGA: (most values for the compiler's check, most values cycle by cycle, XSENDs)}, math.inf when the collection never keeps up and the queue grows without end. `period`: that of the program with its exchange. The compiler's check
    needs it, or it does not follow a queue still full when the next Vcycle starts; the count cycle by cycle has the Vcycles as close as the machine can run them"""
    out, (emitted, vcpls) = {}, CB._read(doc, program)
    for f in range(doc['F']):
        mine = [[w['casella'] for w in b['voci']] for b in batches['lotti'] if b['da'] == f]
        sent, uses = collections.defaultdict(list), collections.defaultdict(list)
        for slot, (t, core) in emitted[f].items():
            sent[core].append((t, slot))
        for i, slots in enumerate(mine):
            for n, slot in enumerate(slots):
                uses[slot].append((i, n // 32))
        used = {c: [x for x in v if uses[x[1]]] for c, v in sent.items()}
        steps, most = CB.collection(emitted[f], mine, period)
        out[f] = math.inf if steps > period else most, fullest(used, uses, period, CORES_TAKEN - 7 * fault, STAGES), len(emitted[f])
    return out


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('name')
    a.add_argument('work')
    a.add_argument('--compiler', required=True)
    a.add_argument('--bench', default=os.path.join(HERE, '..', 'cl-v4-exchange', 'bench'), help='the folder of queue_by_cycle.py')
    a.add_argument('--exchange', type=int, nargs='*', default=[1378, 2288])
    a.add_argument('--batches', type=int, nargs='+', default=[1, 2])
    a.add_argument('--processes', type=int, default=2)
    a.add_argument('--fault', action='store_true', help='the collection takes one core per step in the second count: the two must differ')
    a = a.parse_args()
    sys.path[:0] = [os.path.abspath(a.compiler), os.path.abspath(a.bench)]
    import measure_exchange as M
    import queue_by_cycle
    CB, B, PR = M.CB, M.B, M.PR
    CB.TO_FREE_A_PLACE = 4 + STAGES                                  # the compiler has 5: a collection with one register on the way, as in the tests of the core
    names = sorted(n for n in os.listdir(a.work) if re.fullmatch(r'cand-\d+-\d-\d+\.pkl', n))
    fpgas = sorted({int(n.split('-')[1]) for n in names})
    who = B.receivers([x for _p, x in sorted(PR.in_processi(lambda p: M.light(a.work, p), fpgas, 1))])
    M.tempi.libreria()
    with open(os.path.join(a.work, 'stati.json'), encoding='utf-8') as h:
        states = M.json.load(h)
    wrong, top = [], 0
    with tempfile.TemporaryDirectory(prefix='queue-') as out:
        found = []
        for _a, some in PR.in_processi(M.schedule, [(a.work, out, n, who[int(n.split('-')[1])], 14, 4, a.exchange) for n in names], a.processes, lambda x: x[2]):
            found += some
        for X in (0, *a.exchange):
            for most in a.batches:
                chosen = M.choose(found, X, most, M.Fraction(0), 14, early=X > 0)
                parts = [M.load(chosen[p]['file']) if p in chosen else None for p in range(max(chosen) + 1)]
                doc, program = M.documento.unisci(parts, len(parts), states)
                words = {k: v for x in parts if x for k, v in M.C.words_of(x).items()}
                vcpl = max(x['vcpl'] for x in chosen.values())
                batches = B.content(doc, {p: x['vcpl'] for p, x in chosen.items()}, {p: x['sends'] for p, x in chosen.items()}, words, X, most, M.Fraction(0))
                got = counts(doc, program, batches, CB, vcpl, queue_by_cycle.fullest, a.fault)
                worst = max(v[1] for v in got.values())
                top = max(top, worst)
                wrong += [(X, most, f, v) for f, v in got.items() if v[0] != v[1]]
                print(f'{a.name}, {len(parts)} FPGAs of {doc["NX"]} x {doc["NY"]} cores, exchange {X}, batches {most}: Vcycle {vcpl}, XSENDs of each FPGA {[v[2] for v in got.values()]}, '
                      f'most values in a queue {worst} (each FPGA: {[v[1] for v in got.values()]}; the check of the compiler: {[v[0] for v in got.values()]})', flush=True)
    print(f'WRONG, the two counts differ: {wrong[:4]}' if wrong else f'{a.name}: the two counts agree everywhere; at most {top} places used')
    sys.exit(bool(wrong))


if __name__ == '__main__':
    main()
