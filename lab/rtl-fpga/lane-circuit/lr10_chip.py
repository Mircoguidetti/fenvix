#!/usr/bin/env python3
"""T7 of docs/rtl-fpga/lane-circuit/PIANO.md §5: a whole program of `multi-fpga/compile_multi.py`, as big as lr10 on 8 FPGAs, in the circuit: every FPGA with all
its cores and the lane.

    lr10_chip.py CHIP.fnx NAME [--runs 1,3] [--steady 10] [--seed 1] [--transport 2032] [--held held.json] [--places 256]          rc 1 if anything is different

The registers of the chip start from random values, the inputs are random at every Vcycle; a value depends only on seed, Vcycle and name. Every FPGA is the circuit
in Verilator, compared at every cycle with the C++ model; outputs of every Vcycle, registers and memories at the end of every run are compared with the interpreter
of the chip itself, which knows nothing of the program. NAME is what compile_multi.py wrote (--out); the registers that it removed are in NAME.removed.txt.
Then the same with inputs that do not change, as lr10 works: nothing may wait after the first Vcycle, so one more Vcycle costs VCPL cycles, no more."""
import argparse
import collections
import concurrent.futures
import json
import os
import resource
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.dont_write_bytecode = True
sys.path[:0] = [os.path.join(HERE, '..', 'multi-fpga')]
import tests as T  # noqa: E402  (first: it puts the folders of the compiler in the path, in its order)
sys.path[:0] = [HERE]
import prove5 as P5  # noqa: E402
import esegui_grande as big  # noqa: E402
import fnx  # noqa: E402
import interprete  # noqa: E402

V5, C4, loader5, rtl5 = P5.V5, P5.C4, P5.loader5, P5.rtl5
T0 = time.time()


def say(text):
    memory = sum(resource.getrusage(w).ru_maxrss for w in (resource.RUSAGE_SELF,)) / 1e6
    print(f'{time.time() - T0:6.0f} s  {memory:4.1f} GB  {text}', flush=True)


class Machine(rtl5.Machine):
    """the zeros of the local memories do not go through the host port, which writes one word per cycle; everything else does, four FPGAs at a time"""

    def carica(self):
        words, self.p.W = self.p.W, 0
        try:
            self._bene(self.so.b4_memorie_a_zero(self.b))
            with concurrent.futures.ThreadPoolExecutor(4) as pool:      # each FPGA is a circuit of its own; the bench is one, but a write touches only its FPGA
                list(pool.map(self._load, range(self.p.F)))
            self._bene(self.so.b4_confronta(self.b, 0))         # the whole state against the model
        finally:
            self.p.W = words

    def _load(self, f):
        self.car.controlla_misure(lambda a: self.leggi_host(f, a))
        self.scrivi_host(f, self.car.scritture(f, self.corsa_n))

    kept = None

    def deposit(self, values):
        """`deposita` of the contract (registers, copies, and the mailboxes of the FPGAs that read them), with one long write for each FPGA in the circuit"""
        self.kept = collections.defaultdict(list)
        try:
            self.deposita(values)
            kept = self.kept
        finally:
            self.kept = None
        for f, pairs in kept.items():
            self.scrivi_host(f, pairs)

    def scrivi_host(self, f, pairs):
        if self.kept is not None:
            self.kept[f] += pairs
            return
        super().scrivi_host(f, pairs)
        if len(pairs) > 10000:
            say(f'FPGA {f}: {len(pairs)} writes through the host port')


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('chip')
    a.add_argument('name')
    a.add_argument('--runs', default='1,3')
    a.add_argument('--steady', type=int, default=10, help='Vcycles with inputs that do not change, after those; 0: none')
    a.add_argument('--seed', type=int, default=1)
    a.add_argument('--transport', type=int, default=2032, help='cycles of every batch and credit between two FPGAs')
    a.add_argument('--places', type=int, default=256, help='in the queue of the XSENDs')
    a.add_argument('--held', help='{name: value} of inputs and registers that keep that value')
    a = a.parse_args()
    held = json.load(open(a.held, encoding='utf-8')) if a.held else {}
    value = lambda k, n, w: held.get(n, big.a_caso(a.seed, k, n, w))
    p = V5.Programma.da_file(a.name)
    car = loader5.lane(p, dict(LF=p.Lf, SC=p.Sc, XF=a.places, DT=2))
    say(f'the program: {p.F} FPGAs of {p.NX} x {p.NY} cores, {len(car.lanes)} lanes, VCPL {p.vcpl}')
    m = Machine(car, a.seed, DP=3, ritardo=(a.transport, a.transport))
    say('loaded in the circuit, and its state is that of the model')
    with open(a.chip, encoding='utf-8') as f:
        chip = fnx.leggi_testo(f.read())
    ref = interprete.Interprete(chip, 'tabella')
    where = {d['nome']: i for i, d in chip.regs.items()}
    with open(a.name + '.removed.txt', encoding='utf-8') as f:
        removed = set(f.read().split('\n')) - {''}
    T.same('registers of the program', set(p.registri), set(where) - removed)
    first = {d['nome']: value(0, d['nome'], d['larghezza']) for d in chip.regs.values()}
    for n, v in first.items():
        ref.R[where[n]] = v
    m.deposit({n: v for n, v in first.items() if n in p.registri})
    say(f'the interpreter of the chip: {len(chip.nodi)} operations; {len(p.registri)} random registers deposited')
    changed, k = collections.Counter(), 0

    def chip_runs(inputs):
        """the interpreter for these Vcycles -> the outputs of each"""
        want = {}
        for j, v in inputs.items():
            ref.imposta(v)
            want[j] = dict(ref.valuta())
            ref.fronte()
        return want

    def same_state():
        state, mems = ref.stato(), {d['nome'] for d in chip.mems.values()}
        for x in p.registri:
            T.same(f'before Vcycle {k}: register {x}', m.leggi_registro(x), ref.R[where[x]])
            changed['registers'] += ref.R[where[x]] != first[x]
        for x in p.memorie:
            if x in mems:
                T.same(f'before Vcycle {k}: memory {x}', list(m.leggi_memoria(x)), list(state[x]))
                changed['memories'] += any(state[x])
        say(f'before Vcycle {k}: {len(p.registri)} registers and {len(p.memorie)} memories equal to the chip')

    def circuit(n, inputs=None):
        """n Vcycles -> outputs, cycles of the board, pauses"""
        before = m.conti
        got, now = m.corsa(n, inputs), m.conti
        cycles, pauses = now['cicli'] - before['cicli'], now['pause'] - before['pause']
        say(f'Vcycles {k}-{k + n - 1}: the circuit is equal to the model at every cycle; {cycles} cycles of the board, pauses {pauses}, longest exchange {now["scambio_max"]}, '
            f'batches {now["lotti"] - before["lotti"]}')
        return got, cycles, pauses
    for n in map(int, a.runs.split(',')):                       # new inputs in every Vcycle, that the host sends in batches as slow as the others
        inputs = {k + i: {x: value(k + i, x, w) for _i, x, w in chip.ingressi} for i in range(n)}
        want = chip_runs(inputs)
        got, _cycles, _pauses = circuit(n, lambda j: {x: inputs[j][x] if j in inputs else 0 for x in p.ingressi})
        for j, u in got.items():
            out = dict.fromkeys(want[j], 0)
            for (x, q), v in u.items():
                out[x] |= v << 16 * q
            T.same(f'Vcycle {j}: outputs', out, want[j])
        T.same('Vcycles with their outputs', len(got), n)
        k += n
        same_state()
    if a.steady:                                                # as lr10 works: its program is in its memory and the inputs do not change
        still = {x: value(k, x, w) for _i, x, w in chip.ingressi}
        m.svuota()
        m.scrivi_ingressi_fermi({x: still[x] for x in p.ingressi})
        chip_runs({k + i: still for i in range(1 + a.steady)})
        _got, one, first_pauses = circuit(1)
        k += 1
        _got, many, pauses = circuit(a.steady)
        k += a.steady
        same_state()
        say(f'inputs that do not change: {(many - one) / (a.steady - 1):.1f} cycles for one more Vcycle, VCPL {p.vcpl}; pauses {first_pauses} in a run of 1 Vcycle, {pauses} in one of {a.steady}')
        T.same('pauses after the first Vcycle', pauses - first_pauses, 0)
        T.same('cycles of one more Vcycle', many - one, p.vcpl * (a.steady - 1))
    m.svuota()
    if not changed['registers'] or not changed['memories']:
        raise T.Different('nothing changes: this proof is worth nothing')
    say(f'EQUAL; changed, summed over the runs: {dict(changed)}; {m.conti}')


if __name__ == '__main__':
    main()
