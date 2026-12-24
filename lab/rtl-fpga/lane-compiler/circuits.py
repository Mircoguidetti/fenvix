"""Random circuits for the proofs, small enough to run in the reference machine. Two generators come from other folders."""
import contextlib
import io
import os
import random
import sys

import paths
import fnx

sys.path.append(os.path.join(paths.LAB, 'fase2', 'compilatore', 'test'))
with contextlib.redirect_stdout(io.StringIO()):
    from test_anticipa import circuito as with_memories  # noqa: E402
    from prove import circuito_largo as with_wide_sums  # noqa: E402  (compiler v4)


def reducer(r):
    """hundreds of sums made in the cores. The lane folds them once, then folds them again masked by the first result, so all of them have to
    stay in its arrival banks until the first fold is over"""
    f = fnx.Fnx()
    f.nome, f.clock = 'reducer', 'clk'
    w = 16 * r.choice([1, 2])
    n = r.randint(300, 420) // (w // 16)
    data = f.ingresso('data', w)
    regs = [f.registro(f'r{i}', w, r.getrandbits(w)) for i in range(n)]
    sums = [f.op('add', w, [x, y]) for x, y in zip(regs, regs[1:] + [data])]
    for x, y in zip(regs, sums):
        f.prossimo(x, y)

    def fold(values):
        total = values[0]
        for x in values[1:]:
            total = f.op('xor', w, [total, x])
        return total
    once = fold(r.sample(sums, n))
    f.uscita('total', fold([f.op('and', w, [x, once]) for x in r.sample(sums, n)]))
    f.uscita('again', data)
    return fnx.leggi_testo(f.testo())


def many_ports(r):
    """many outputs that are ready together, inputs that go straight to state, outputs that are inputs, constants or state"""
    f = fnx.Fnx()
    f.nome, f.clock = 'ports', 'clk'
    ins = [f.ingresso(f'i{j}', r.choice([1, 8, 16, 33])) for j in range(r.randint(2, 8))]
    regs = [f.registro(f'r{j}', f.larghezze[r.choice(ins)], 1) for j in range(r.randint(1, 5))]
    fit = lambda x, w: x if f.larghezze[x] == w else (
        f.op('extract', w, [x], [0]) if f.larghezze[x] > w else f.op('concat', w, [f.op('const', w - f.larghezze[x], [], [0]), x]))
    values = ins + regs
    for _ in range(r.randint(2, 14)):
        a = r.choice(values)
        values.append(f.op(r.choice(['add', 'sub', 'xor', 'and', 'or']), f.larghezze[a], [a, fit(r.choice(values), f.larghezze[a])]))
    for x in regs:
        f.prossimo(x, fit(r.choice(values), f.larghezze[x]))
    for j, x in enumerate(r.sample(values, min(len(values), r.randint(3, 10)))):
        f.uscita(f'o{j}', x)
    f.uscita('constant', f.op('const', 20, [], [r.getrandbits(20)]))
    f.uscita('zero', f.op('const', 3, [], [0]))
    return fnx.leggi_testo(f.testo())


def circuit(seed):
    r = random.Random(seed)
    if seed % 40 == 7:
        return reducer(r)
    return (with_memories, with_wide_sums, with_wide_sums, many_ports)[seed % 4](r)


def biased(r, w):
    """a random number, often all ones or almost: this is how long carries are born"""
    return r.choice([r.getrandbits(w), r.getrandbits(w), (1 << w) - 1, (1 << w) - 1 ^ 1 << r.randrange(w), 1, 0])
