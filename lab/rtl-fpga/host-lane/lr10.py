"""Proof 6 of docs/rtl-fpga/host-lane/PIANO.md: a whole program of `multi-fpga/compile_multi.py --lane`, as big as lr10 on 8 FPGAs, loaded and run by the host
program in C on the model of the machine (`host-v4/machines/model.cpp`), from its reset. Its words are compared one by one with those of the Python loader as they
are written; outputs of every cycle, registers and memories at the end with the executor of the compiler (`multi-fpga/fast_multi.py`), which runs first, by itself.

The chip has no license: NAME stays outside the repository, and only numbers come out. WORDS.hex, or `random`: random inputs at every cycle, for a small program. It is the program for the processors of the chip: its words go in through the
load port, one per cycle, with the reset high; then nothing enters any more (`lr10-program/stimulus.h`).

Usage: python3 lr10.py NAME WORDS.hex [--cycles 10000] [--lie] [--reference FILE]        --lie: one bit of one register is changed half way: it must be seen"""
import argparse
import os
import pickle
import random
import subprocess
import sys
import tempfile
import time

HERE = os.path.dirname(os.path.abspath(__file__))
LAB = os.path.join(HERE, '..')
T0 = time.time()


def say(text):
    print(f'{time.time() - T0:6.0f} s  {text}', flush=True)


def stimulus(path, inputs):
    """{input: value} of a cycle, as a function, and for how many cycles something enters. `inputs`: {name: width}"""
    if path == 'random':
        def at(k):
            r = random.Random(f'inputs {k}')
            return {n: r.getrandbits(w) for n, w in inputs.items()}
        return at, 1
    with open(path, encoding='ascii') as f:
        words = [(i, int(x, 16)) for i, x in enumerate(f.read().split())]
    assert len(words) == 8192
    words = [x for x in words if x[1]]
    last = max(5, len(words))

    def at(k):
        a, d = words[k] if k < len(words) else (0, 0)
        return dict(reset=int(k < last), load_en=int(k < len(words)), load_addr=a, load_data=d)
    return at, last


def executor(name, words, cycles, out):
    """in a process of its own: the modules of the compiler have the names of others"""
    sys.path.insert(0, os.path.join(LAB, 'multi-fpga'))
    import lane  # noqa: F401  (it puts every other folder in the path)
    import fast_multi
    m = fast_multi.Machine.from_files(name)
    inputs, last = stimulus(words, {n: x['w'] for n, x in m.doc['ingressi'].items()})
    given = set(m.doc['ingressi'])
    assert given <= set(inputs(0)), f'inputs that nobody gives: {sorted(given - set(inputs(0)))[:5]}'
    outputs, first = [], None
    for k in range(cycles):
        outputs.append(m.vcycle(inputs(k)))
        if k + 1 == last:
            first = m.registers()
    registers, memories = m.registers(), m.memories()
    with open(out, 'wb') as f:
        pickle.dump((outputs, registers, memories), f, protocol=4)
    print(f'         the executor: {cycles} cycles, {last} of reset; since then {sum(registers[n] != x for n, x in first.items())} of {len(first)} registers have changed, '
          f'{len({tuple(x.values()) for x in outputs})} different groups of outputs', flush=True)


def library(name, words, cycles, reference, lie):
    import chip5
    import runs                                                     # of host-v4/tests
    from chip import L, lib
    doc, instructions = chip5.V5.RIF.Programma.da_file.__func__(lambda doc, words, _table: (doc, words), name)
    with open(name + '.fnxc.bin', 'rb') as f:
        data = f.read()
    x = chip5.Program('a big program', doc, (instructions, data), dict(DT=2))
    p, inputs = x.p, stimulus(words, x.inputs)[0]
    say(f'the program: {p.F} FPGAs of {p.NX} x {p.NY} cores, {len(x.car.lanes)} lanes, {len(data) // 16} words of the lane, VCPL {p.vcpl}')
    m = runs.Machine(random.Random(1), p.F, x.sizes(), 60000000000)
    runs.SO.model_pace(m.m, 1, 0, 1)
    runs.SO.model_lane(m.m, x.lane)
    t = time.time()
    rt = lib.Rt(name, m.backend)
    opening = time.time() - t
    m.program(x)
    t = time.time()
    rt.load()
    m.check()
    say(f'opened by the host program in {opening:.1f} s, loaded in {time.time() - t:.1f} s: the words are those of the Python loader')
    names = [(y['name'], lib.words(y['w']), y['place']) for y in rt.info if y['scope'] == lib.INPUT]
    outs = [(y['name'], lib.words(y['w']), y['place']) for y in rt.info if y['scope'] == lib.OUTPUT]
    absent = 2 ** 64 - 1                                            # the place of an output that never travels
    with open(reference, 'rb') as f:
        outputs, registers, memories = pickle.load(f)
    wrong, seen = [], [0]

    def give(_x, k, val):
        v = inputs(k)
        for n, size, at in names:
            lib.put(val, at, v[n], size)
        return 0

    def take(_x, k, val):
        got = {n: lib.from_words(val, size, at) for n, size, at in outs if at != absent}
        bad = [n for n, v in got.items() if v != outputs[k][n]]
        seen[0] += k == seen[0]
        if bad:
            wrong.append(f'cycle {k}: {len(bad)} outputs of {len(got)} are different')
        return int(bool(bad))
    bench = lib.Bench(None, lib.F_GROUP(give), lib.F_BENCH_OUTPUTS(take), 0)
    k = 0
    while k < cycles and not wrong:
        n = min(1000, cycles - k, max(1, cycles // 4))
        if lie and k >= cycles // 2:
            rt.drop()
            here = [n for n in registers if p.registri[n]['padrone'][0][1] == p.NX * p.NY]            # one that lives in a lane
            master = (here or list(registers))[0]
            rt.deposit([(master, 0, [rt.read(lib.STATE, master) ^ 1])])
            lie = False
        code, done, *_ = rt.run(n, 0, bench)
        if code and not wrong:
            wrong.append(f'the run from cycle {k}: {code} {L.fnxrt_error(rt.r).decode()}')
        k += done
    say(f'{k} cycles run')
    if not wrong:
        m.check()
        assert seen[0] == cycles, f'outputs of {seen[0]} cycles'
        bad = [n for n, v in registers.items() if rt.read(lib.STATE, n) != v]
        bad += [n for n, v in memories.items() if rt.read(lib.STATE, n, 0, len(v)) != v]
        wrong += [f'at the end {len(bad)} registers and memories are different'] if bad else []
        lane = sum(any(w[1] == p.NX * p.NY for w in y['padrone']) for y in p.registri.values())
        say(f'at the end {len(registers)} registers ({lane} live in a lane) and {len(memories)} memories compared')
    for w in wrong:
        print('DIFFERENT:', w)
    print('RIGHT' if not wrong else f'WRONG: {len(wrong)}')
    return bool(wrong)


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('name')
    a.add_argument('words')
    a.add_argument('--cycles', type=int, default=10000)
    a.add_argument('--lie', action='store_true')
    a.add_argument('--reference', help='what the executor gave, kept from another time with the same arguments, or to keep')
    a.add_argument('--executor', help=argparse.SUPPRESS)
    a = a.parse_args()
    if a.executor:
        return executor(a.name, a.words, a.cycles, a.executor)
    with tempfile.TemporaryDirectory(prefix='host-lane-') as d:
        reference = a.reference or os.path.join(d, 'reference')
        if not os.path.exists(reference):
            subprocess.run([sys.executable, os.path.abspath(__file__), a.name, a.words, '--cycles', str(a.cycles), '--executor', reference], check=True)
        say('the executor has ended')
        return library(a.name, a.words, a.cycles, reference, a.lie)


if __name__ == '__main__':
    sys.path.insert(0, HERE)
    sys.exit(main())
