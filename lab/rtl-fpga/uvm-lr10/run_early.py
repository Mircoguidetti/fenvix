"""multi-fpga/run_chip.py for programs with early reads too: a program of `compile_multi.py --keep-dead-state` against the chip it comes from, from random states.

    python run_early.py CHIP.fnx NAME --work FOLDER [--cycles 30] [--seed 1] [--every 10] [--fault stale|bit] [--whole WHOLE.fnx]

A register `anticipa/N` holds the word that a read of the chip will ask for in this cycle. The chip does not have it, so when the other registers are set at random it
is worked out again, as a host has to do (ISA-v4.md 6.3): `derived.cones` of the circuit that the reads were taken from, `derived.values` on the registers and memories
of the PROGRAM. After every cycle each of them has to hold the word that its address says. FOLDER: `--work` of the compiler, for its list of reads.
--fault: a mistake put in on purpose, that must be seen. stale: the early reads are left as they were at one random state (one alone is often
not looked at by the chip in that cycle); bit: one bit of one register after cycle 5.
--whole: the chip that CHIP.fnx was cut from by trim.py. The program is checked against it; only the names of CHIP.fnx.removed.txt may be missing.
Says also which memories are read early: one of the packet logic, that UVM writes while the engine stands still, is refused.
"""
import argparse
import multiprocessing
import os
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
import run_chip  # noqa: E402
import work_folder  # noqa: E402


COPY = 'u_logic/copy/'                                                            # near.py: more copies of one memory, that the chip does not have


def without_copies(memories):
    for n in [n for n in memories if n.startswith(COPY)]:
        first = 'u_logic/' + n[len(COPY):].split('/', 1)[1]
        if memories.pop(n) != memories[first]:
            raise SystemExit(f'{n} is not equal to {first}')
    return memories


def joined(outputs, draining):
    """near.py: stop_next from its parts"""
    if 'stop_next_rest' not in outputs:
        return outputs
    r = {n: v for n, v in outputs.items() if not n.startswith(('stop_next_', 'busy_next_'))}
    busy, stop = ([v for n, v in outputs.items() if n.startswith(x)] for x in ('busy_next_', 'stop_next_'))
    return {**r, 'stop_next': int(any(stop) or (draining == 1 and not any(busy)))}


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
            if not wrong:
                raise SystemExit('no early read has another word now: the fault cannot be put in')
            print(f'fault: {len(wrong)} early reads left with an old word', flush=True)
            return
        for n in wrong:
            self.m.set_register(n, right[n])

    def check(self, cycle):
        now = self.m.registers()
        bad = [n for n, v in self.right().items() if now[n] != v]
        if bad:
            raise SystemExit(f'cycle {cycle}: {len(bad)} early reads do not hold the word of their address, for example {bad[:3]}')


def program(chip, name, work, out, cycles, seed, every, fault, trimmed):
    m = fast_multi.Machine.from_files(name)
    early, state = Early(chip, work, m, trimmed), {'cycle': 0, 'set': False}
    plain = {n: x['w'] for n, x in m.doc['registri'].items() if not n.startswith(anticipa.PREFISSO)}

    def put(n, v):
        m.set_register(n, v)
        state['set'] = True

    def step(inputs):
        c = state['cycle']
        if state['set']:
            early.refresh(stale=fault == 'stale' and c == every)             # at cycle 0 every memory is 0: nothing could be stale
            state['set'] = False
        outputs = m.vcycle(inputs)
        if fault == 'bit' and c == 5:
            n = sorted(plain)[len(plain) // 2]
            m.set_register(n, m.registers()[n] ^ 1)
            print(f'fault: bit 0 of {n}', flush=True)
        if not fault:
            early.check(c)
        state['cycle'] = c + 1
        now = m.registers()
        return joined(outputs, inputs.get('draining')), {**{n: now[n] for n in plain}, **without_copies(m.memories())}
    big._corri({n: x['w'] for n, x in m.doc['ingressi'].items()}, plain, put, step, cycles, seed, every, out)
    print(f'program: {m.doc["vcpl"]} cycles, {m.doc["F"]} FPGAs, {sum(map(len, m.programs))} instructions, isa {m.doc["isa"]}; early reads {len(early.cones)}, of '
          f'{len(early.memories)} memories, none of the packet logic', flush=True)


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('chip')
    a.add_argument('name')
    a.add_argument('--work', required=True)
    a.add_argument('--cycles', type=int, default=30)
    a.add_argument('--seed', type=int, default=1)
    a.add_argument('--every', type=int, default=10)
    a.add_argument('--fault', choices=('stale', 'bit'))
    a.add_argument('--keep', help='the run of the chip: written there if it is missing, used again if it is there (same chip, cycles, seed and --every)')
    a.add_argument('--whole')
    x = a.parse_args()
    with open(x.name + '.removed.txt', encoding='utf-8') as f:
        removed = set(f.read().split('\n')) - {''}
    trimmed = bool(removed)
    if x.whole:
        with open(x.chip + '.removed.txt', encoding='utf-8') as f:
            removed |= set(f.read().split('\n')) - {''}
    with tempfile.TemporaryDirectory(dir=os.path.dirname(os.path.abspath(x.name))) as d:
        ours, theirs = os.path.join(d, 'program'), x.keep or os.path.join(d, 'chip')
        jobs = [(program, (x.chip, x.name, x.work, ours, x.cycles, x.seed, x.every, x.fault, trimmed)), (run_chip.chip, (x.whole or x.chip, theirs + '.new', x.cycles, x.seed, x.every, {}))]
        for f, args in jobs:
            if f is run_chip.chip and os.path.exists(theirs):
                continue
            t = time.time()
            run = multiprocessing.get_context('spawn').Process(target=f, args=args)
            run.start()
            run.join()
            if run.exitcode:
                sys.exit(f'{f.__name__}: exit code {run.exitcode}')
            print(f'  {time.time() - t:.0f} s', flush=True)
            if f is run_chip.chip:
                os.replace(theirs + '.new', theirs)
        try:
            print('EQUAL to the interpreter at every cycle:', big.confronta(ours, theirs, x.cycles, removed))
        except esegui.Diverso as e:
            sys.exit(f'DIFFERENT: {e}')


if __name__ == '__main__':
    main()
