"""multi-fpga/run_chip.py for programs with early reads too: a program of `compile_multi.py --keep-dead-state` against the chip it comes from, from random states.

    python run_early.py CHIP.fnx NAME --work FOLDER [--cycles 30] [--seed 1] [--every 3] [--fault stale|bit|write]

A register `anticipa/N` holds the word that a read of the chip will ask for in this cycle. The chip does not have it, so when the other registers are set at random it
is worked out again, as a host has to do (ISA-v4.md 6.3): `derived.cones` of the circuit that the reads were taken from, `derived.values` on the registers and memories
of the PROGRAM. After every cycle each of them has to hold the word that its address says. FOLDER: `--work` of the compiler, for its list of reads.
--fault: a mistake put in on purpose, that must be seen. stale: the early reads are left as they were at one random state (one alone is often
not looked at by the chip in that cycle); bit: one bit of one register after cycle 5; write: one word of a memory that a write changed in the last state is put back.
A chip made by trim.py or near.py is itself compared with the whole chip by same_circuit.py, for every state; here the program is compared with it, copies and parts of stop_next one by one.
Every memory starts with random words. After `--cycles`, more states are added, one a cycle, made by reach.py, until every write of every memory of the chip has changed every piece of 16 bits
of a word: if one never does, the run is refused, because a program without that store would look right. If there is packet logic, every part of stop_next has to take both values.
Says also which memories are read early: one of the packet logic, that UVM writes while the engine stands still, is refused.
"""
import argparse
import hashlib
import multiprocessing
import os
import pickle
import random
import sys
import tempfile
import time

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'multi-fpga'))
import lane  # noqa: E402, F401  (it puts every other folder in the path)
import anticipa  # noqa: E402
import catene_mux  # noqa: E402
import derived  # noqa: E402
import esegui  # noqa: E402
import esegui_grande as big  # noqa: E402
import fast_multi  # noqa: E402
import fnx  # noqa: E402
import morti  # noqa: E402
import interprete  # noqa: E402
import reach  # noqa: E402
import work_folder  # noqa: E402


COPY = 'u_logic/copy/'                                                            # near.py: more copies of one memory


def directed(every):
    """The random values, but in one stretch of `every` cycles out of two those that the packet logic rarely sees with plain random ones: most of its registers 0, no reset, a request
    ready at the mmio bus. Without them one agent alone never asks to stop in 30 cycles. The same for the program and for the chip."""
    plain = big.a_caso

    def value(seed, cycle, name, w):
        if every and cycle // every % 2:
            if name == 'reset':
                return 0
            if name.startswith('u_logic/') and name.endswith('/a_ready') or 'port_named' in name and name.endswith('/maybe_full'):
                return 1
            if name.startswith('u_logic/') and plain(seed, cycle, name + ' zero', 4) > 1:
                return 0
        return plain(seed, cycle, name, w)
    big.a_caso = value


def first_words(seed, name, w, depth):
    r = random.Random(f'{seed} words {name}')
    return [r.getrandbits(w) for _ in range(depth)]


def fingerprint(name):
    with open(name, 'rb') as h:
        return hashlib.file_digest(h, 'sha256').hexdigest()


def chip(name, out, cycles, seed, every):
    """the run of the chip; at its end the states made by reach.py: {cycle: ({register: value}, {input: value}, {memory: [(address, word)]})}"""
    directed(every)
    with open(name, encoding='utf-8') as h:
        f = fnx.leggi_testo(h.read())
    it, registers, inputs = interprete.Interprete(f, 'tabella'), {d['nome']: (i, d['larghezza']) for i, d in f.regs.items()}, {n: (i, w) for i, n, w in f.ingressi}
    for i, d in f.mems.items():
        it.M[i] = first_words(seed, d['nome'], d['larghezza'], d['profondita'])
    search, made, idle, c = reach.Reach(f, it.M), {}, 0, 0
    left, last = search.pieces(), None
    with open(out, 'wb') as h:
        pickle.dump(({n: w for n, (_i, w) in inputs.items()}, {n: w for n, (_i, w) in registers.items()}), h)
        while c < cycles or left:
            put = {n: big.a_caso(seed, c, n, w) for n, (_i, w) in registers.items()} if c >= cycles or c == 0 or every and c % every == 0 else {}
            given = {n: big.a_caso(seed, c, n, w) for n, (_i, w) in inputs.items()}
            if c >= cycles:
                state = {**{registers[n][0]: v for n, v in put.items()}, **{inputs[n][0]: v for n, v in given.items()}}
                before = dict(state)
                search.state(left, state, f'{seed} {c}')
                words = {k: v for k, v in state.items() if isinstance(k, tuple)}
                for (m, a), v in words.items():
                    it.M[m][a] = v
                put, given = {n: state[i] for n, (i, _w) in registers.items()}, {n: state[i] for n, (i, _w) in inputs.items()}
                made[c] = {n: put[n] for n, (i, _w) in registers.items() if before[i] != state[i]}, {n: given[n] for n, (i, _w) in inputs.items() if before[i] != state[i]}, {}
                for (m, a), v in words.items():
                    made[c][2].setdefault(f.mems[m]['nome'], []).append((a, v))
            for n, v in put.items():
                it.R[registers[n][0]] = v
            it.imposta(given)
            outputs, now, count = it.valuta(), {}, {}
            for m, en, a, v in it._ultimo[2]:                                # in one cycle the last write of a word is the one that counts
                k = count[m] = count.get(m, -1) + 1
                if en and a < len(it.M[m]):
                    now[m, a] = k, v
            seen = {(m, k, p): (f.mems[m]['nome'], a, it.M[m][a]) for (m, a), (k, v) in now.items() for p in range((v.bit_length() | it.M[m][a].bit_length()) // 16 + 1)
                    if (it.M[m][a] ^ v) >> 16 * p & 0xFFFF}
            new = left & seen.keys()
            left, idle, last = left - new, 0 if new or c < cycles else idle + 1, seen[min(new)] if new else last
            it.fronte()
            pickle.dump((put, outputs, {**it.stato(), **{n: it.R[i] for n, (i, _w) in registers.items()}}), h, protocol=4)
            c += 1
            if c == cycles:
                plain = len(search.pieces()) - len(left)
            if idle == 40:
                raise SystemExit(f'{len(left)} pieces of writes of memories never change, for example {[f.mems[m]["nome"] for m, _k, _p in sorted(left)[:3]]}: the run would say nothing about them')
    with open(out + '.states', 'wb') as h:
        pickle.dump((c, made, last, fingerprint(name)), h)
    print(f'chip: {len(f.nodi)} operations, {len(f.regs)} registers, {len(f.mems)} memories; the {len(search.writes)} writes of memories change all their {len(search.pieces())} pieces of 16 bits, {plain} in the first {cycles} cycles, '
          f'the others in {c - cycles} more made on purpose', flush=True)


class Early:
    """the early reads of a finished program: how to work them out, and whether they are right"""

    def __init__(self, chip, work, m, trimmed=False):
        self.m, names = m, [n for n in m.doc['registri'] if n.startswith(anticipa.PREFISSO)]
        reads = work_folder.read(os.path.join(work, 'front.pkl'))[1].reads
        if sorted(reads.values()) != sorted(names):
            raise SystemExit(f'{work} is of another program: {len(reads)} early reads there, {len(names)} here')
        with open(chip, encoding='utf-8') as h:
            f = fnx.leggi_testo(h.read()) if names else None
        if names:                                                            # the same circuit as work_folder.py: the reads are numbers of its nodes
            f = catene_mux.catene_mux(morti.togli(f)[0] if trimmed else f)[0]
        self.cones = derived.cones(f, reads) if names else []
        self.memories = sorted({d['memoria'] for d in self.cones})
        self.widths = {n: x['w'] for n, x in m.doc['registri'].items()}
        logic = [n for n in self.memories if 'u_logic' in n]
        if logic:
            raise SystemExit(f'early reads of memories that UVM writes: {logic[:3]}')

    def right(self):
        if not self.cones:
            return {}
        memory = self.m.memories()
        return derived.values(self.cones, self.m.registers(), self.widths, lambda n, a: memory[n][a] if a < len(memory[n]) else 0)

    def refresh(self, stale=False):
        now, right = self.m.registers(), self.right()
        wrong = [n for n, v in right.items() if now[n] != v]
        if stale:
            if wrong:
                print(f'fault: {len(wrong)} early reads left with an old word', flush=True)
            return bool(wrong)
        for n in wrong:
            self.m.set_register(n, right[n])

    def check(self, cycle):
        now = self.m.registers()
        bad = [n for n, v in self.right().items() if now[n] != v]
        if bad:
            raise SystemExit(f'cycle {cycle}: {len(bad)} early reads do not hold the word of their address, for example {bad[:3]}')


def put_word(m, name, address, value):
    x = m.doc['memorie'][name]
    k = x['parole_per_voce']
    first = m.memory_at[x['fpga'], x['core']] + x['base'] + k * address
    m.M[first:first + k] = [value >> 16 * j & 0xFFFF for j in range(k)]


def program(chip, name, work, out, states, cycles, seed, every, fault, trimmed):
    directed(every)
    m = fast_multi.Machine.from_files(name)
    early, state = Early(chip, work, m, trimmed), {'cycle': 0, 'set': False, 'stale': False}
    with open(states, 'rb') as h:
        total, made, last, _chip = pickle.load(h)
    parts = {}
    for n, x in m.doc['memorie'].items():
        for a, v in enumerate(first_words(seed, n, x['w'], x['profondita'])):
            put_word(m, n, a, v)
    plain = {n: x['w'] for n, x in m.doc['registri'].items() if not n.startswith(anticipa.PREFISSO)}

    def put(n, v):
        m.set_register(n, v)
        state['set'] = True

    def step(inputs):
        c = state['cycle']
        for n, words in made.get(c, ({}, {}, {}))[2].items():
            for a, v in words if n in m.doc['memorie'] else ():
                put_word(m, n, a, v)
        if state['set']:
            stale = fault == 'stale' and not state['stale']
            state['stale'] = early.refresh(stale) or state['stale']
            if stale and not state['stale'] and c + 1 >= total:
                raise SystemExit('no early read ever had another word: the fault cannot be put in')
            state['set'] = False
        outputs = m.vcycle(inputs)
        if fault == 'bit' and c == 5:
            n = sorted(plain)[len(plain) // 2]
            m.set_register(n, m.registers()[n] ^ 1)
            print(f'fault: bit 0 of {n}', flush=True)
        if fault == 'write' and c == total - 1:
            put_word(m, *last)
            print(f'fault: word {last[1]} of {last[0]} as it was before the write', flush=True)
        if not fault:
            early.check(c)
        state['cycle'] = c + 1
        now, memories = m.registers(), m.memories()
        for n in outputs:
            if n.startswith(('stop_next_', 'busy_next_')):
                parts.setdefault(n, set()).add(outputs[n])
        return outputs, {**{n: now[n] for n in plain}, **memories}
    inputs = {n: x['w'] for n, x in m.doc['ingressi'].items()}
    with open(out, 'wb') as h:
        pickle.dump((inputs, plain), h)
        for c in range(total):
            registers, given, _words = made.get(c, ({}, {}, {}))
            values = {n: registers[n] if n in registers else big.a_caso(seed, c, n, w) for n, w in plain.items()} if c >= cycles or c == 0 or every and c % every == 0 else {}
            for n, v in values.items():
                put(n, v)
            pickle.dump((values, *step({n: given[n] if n in given else big.a_caso(seed, c, n, w) for n, w in inputs.items()})), h, protocol=4)
    idle = [n for n, x in parts.items() if len(x) < 2]
    if idle and not fault:
        raise SystemExit(f'the run says nothing about {len(idle)} parts of the packet logic, for example {idle[:3]}: more cycles, or another seed')
    print(f'program: {m.doc["vcpl"]} cycles, {m.doc["F"]} FPGAs, {sum(map(len, m.programs))} instructions, isa {m.doc["isa"]}; early reads {len(early.cones)}, of '
          f'{len(early.memories)} memories, none of the packet logic', flush=True)


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('chip')
    a.add_argument('name')
    a.add_argument('--work', required=True)
    a.add_argument('--cycles', type=int, default=30)
    a.add_argument('--seed', type=int, default=1)
    a.add_argument('--every', type=int, default=3)
    a.add_argument('--fault', choices=('stale', 'bit', 'write'))
    a.add_argument('--keep', help='the run of the chip: written there if it is missing, used again if it is there (same chip, cycles, seed and --every)')
    x = a.parse_args()
    with open(x.name + '.removed.txt', encoding='utf-8') as f:
        removed = set(f.read().split('\n')) - {''}
    trimmed = bool(removed)
    with tempfile.TemporaryDirectory(dir=os.path.dirname(os.path.abspath(x.name))) as d:
        ours, theirs = os.path.join(d, 'program'), x.keep or os.path.join(d, 'chip')
        jobs = [(chip, (x.chip, theirs + '.new', x.cycles, x.seed, x.every)), (program, (x.chip, x.name, x.work, ours, theirs + '.states', x.cycles, x.seed, x.every, x.fault, trimmed))]
        for f, args in jobs:
            if f is chip and os.path.exists(theirs):
                continue
            t = time.time()
            run = multiprocessing.get_context('spawn').Process(target=f, args=args)
            run.start()
            run.join()
            if run.exitcode:
                sys.exit(f'{f.__name__}: exit code {run.exitcode}')
            print(f'  {time.time() - t:.0f} s', flush=True)
            if f is chip:
                os.replace(theirs + '.new.states', theirs + '.states')
                os.replace(theirs + '.new', theirs)
        with open(theirs + '.states', 'rb') as h:
            total, _made, _last, of = pickle.load(h)
        if of != fingerprint(x.chip):
            sys.exit(f'{theirs} is the run of another chip')
        try:
            print('EQUAL to the interpreter at every cycle:', big.confronta(ours, theirs, total, removed))
        except esegui.Diverso as e:
            sys.exit(f'DIFFERENT: {e}')


if __name__ == '__main__':
    main()
