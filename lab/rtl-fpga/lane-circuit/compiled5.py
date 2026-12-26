#!/usr/bin/env python3
"""T3 of docs/rtl-fpga/lane-circuit/PIANO.md §5: programs of the real compiler (`multi-fpga/compile_multi.py`, with the lane and the deadlines of the exchange),
on 1 to 8 FPGAs, in the machine with the lane.

    compiled5.py [--count 200] [--from 0] [--processes 4] [--no-needs]                 rc 1 if a case fails, or if one of the situations of NEEDS never happened

Each program runs twice in Verilator, compared with the C++ model at every cycle: with a steady transport, where nothing may wait after the first Vcycle and the
exchange has to last no more than the program was told; and with a slow and uneven one, against the interpreter of the circuit it comes from (outputs of every
Vcycle, registers and memories at the end of every run). X is the bound that `loader5.py` gives for the very program."""
import argparse
import collections
import multiprocessing
import os
import random
import re
import sys
import time
import traceback

HERE = os.path.dirname(os.path.abspath(__file__))
sys.dont_write_bytecode = True
sys.path[:0] = [os.path.join(HERE, '..', 'multi-fpga')]
import tests as T  # noqa: E402  (first: it puts the folders of the compiler in the path, in its order)
sys.path[:0] = [HERE]
import prove5 as P5  # noqa: E402

C, V5, C4, loader5, rtl5 = T.C, P5.V5, P5.C4, P5.loader5, P5.rtl5
WORDS = 1024                                                # of memory in each core of the circuit
NEEDS = ('a deadline over 0', 'a word that leaves so late that only its deadline allows it', 'an exchange longer than the Vcycle', 'a word for two FPGAs with two deadlines',
         'the lane sends to another FPGA', 'a word of another FPGA enters the lane', 'no pause after the first Vcycle', '1 FPGAs', '8 FPGAs', 'pauses with a slower transport')


def circuit(seed, r):
    """mostly the random circuits of the compiler's own proofs; one in eight has many words for all the FPGAs"""
    if seed % 8 == 7:
        return T.dense(seed, r.choice([24, 40]), 3), r.choice([2, 4, 8])
    if seed % 8 == 3:
        return T.ring(r.choice([8, 16])), r.choice([2, 3, 4])
    return T.circuits.circuit(seed), r.choice([1, 2, 2, 3, 4, 6, 8])


def case(seed):
    r, seen = random.Random(f'compiled {seed}'), collections.Counter()
    conf, transport = P5.CONF[seed % len(P5.CONF)], r.choice([1, 20, 70, 300])
    (f, F), sizes = circuit(seed, r), P5.sizes(conf)
    X = transport + 60
    for _ in range(12):
        o = C.Options(conf['NX'], conf['NY'], 1, (r.randint(1, 5),), X, conf['L'], conf['Lf'], conf['Sc'], lane=True, levels=r.choice([1, 3, 7]),
                      search=r.choice([T.SHORT, T.NATIVE]), transport=transport, ports=conf['DP'])
        try:
            p = C.compile_chip(f, F, o, keep_dead_state=True)
            doc = dict(p.doc, W=WORDS, Q=r.choice([p.doc['Q'], 4]), **({'Pc': P5.words_of(conf)} if p.doc['isa'] == 5 else {}))
            if any(m['base'] + m['parole_per_voce'] * m['profondita'] > WORDS for m in doc['memorie'].values()):
                return {'refused: memories too big for this circuit': 1}
            car = loader5.lane(V5.Programma(doc, p.words, p.data), sizes) if doc['isa'] == 5 else loader5.lane((doc, p.words), sizes)
            bound = car.scambio_massimo(transport, conf['DP'])
        except (C.CompileError, C4.NonAdatto) as e:
            return {f'refused: {re.sub("[0-9]+", "#", str(e))[:90]}': 1}
        if bound <= X:
            break
        X = bound
    else:
        return {'refused: no X found': 1}
    p.doc, p.machine = doc, car.p
    T.situations(p, seen)
    seen['programs with the lane' if car.lanes else 'programs without the lane'] += 1
    seen['instructions in the lane'] += sum(name != 'NOP' for fast in getattr(car.p, 'veloci', {}).values() for some in fast.values() for _s, name, _v in some)
    # nothing waits
    m = rtl5.Machine(car, seed, DP=conf['DP'], ritardo=(transport, transport))
    if car.p.ingressi:
        m.scrivi_ingressi_fermi({n: r.getrandbits(x['w']) for n, x in car.p.ingressi.items()})
    m.corsa(1)
    once = m.conti['pause']
    m.corsa(12)
    m.svuota()
    m.confronta_n1()
    n = m.conti
    if n['scambio_max'] > X:
        raise T.Different(f'the exchange took {n["scambio_max"]} cycles, X is {X}')
    T.same('pauses after the first Vcycle', n['pause'], 2 * once)
    seen['no pause after the first Vcycle'] += 1
    # the values
    m = rtl5.Machine(car, seed, DP=conf['DP'], ritardo=(1, r.choice([5, 100, 2 * X])), sfalsa=r.choice([0, 40]), pronta=r.choice([1, .5]))
    T.compare(f, p, seed, m, (1, 6, 3))
    m.svuota()
    m.confronta_n1()
    seen['pauses with a slower transport'] += m.conti['pause'] > 0
    seen['Vcycles'] += 23
    seen['programs on the circuit'] += 1
    return seen


def _one(seed):
    try:
        return seed, dict(case(seed)), None
    except Exception as e:
        return seed, {}, f'{type(e).__name__}: {str(e)[:300]}\n{traceback.format_exc()[-600:]}'


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('--count', type=int, default=200)
    a.add_argument('--from', type=int, default=0, dest='first')
    a.add_argument('--processes', type=int, default=4)
    a.add_argument('--no-needs', action='store_true', help='a part of the cases: do not ask that every situation happens')
    a = a.parse_args()
    t0, seen, wrong = time.time(), collections.Counter(), 0
    with multiprocessing.get_context('fork').Pool(a.processes, maxtasksperchild=20) as pool:
        for conf in P5.CONF:                                    # one at a time: two builds of the same circuit would be a waste
            pool.apply(P5._build, (conf,))
        for seed, s, error in pool.imap_unordered(_one, range(a.first, a.first + a.count)):
            seen.update(s)
            if error:
                wrong += 1
                print(f'WRONG seed {seed}: {error}', flush=True)
    for k in sorted(seen):
        print(f'{seen[k]:8d}  {k}')
    missing = [n for n in NEEDS if not seen[n] and not a.no_needs]
    print(f'{a.count} cases, {wrong} wrong{f", never happened: {missing}" if missing else ""}; {time.time() - t0:.0f} s')
    sys.exit(bool(wrong or missing))


if __name__ == '__main__':
    main()
