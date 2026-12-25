"""chip.h against the interpreter of the project (fase1/fnxir/interprete.py, mode "tabella"): the states of hard_states --write, one cycle each.

Usage: python check_interpreter.py V4 CHIP.fnx WRITTEN      V4: lab/rtl-fpga of the commit of the compiler
Every output, register and memory word is compared. Exit 1 at the first difference, 2 if nothing was compared.
"""
import os
import struct
import sys
import time

v4, chip, written = sys.argv[1:4]
sys.path.insert(0, os.path.join(v4, 'compilatore-v4'))
import percorsi  # noqa: E402, F401
import fnx  # noqa: E402
import interprete  # noqa: E402

start = time.time()
with open(chip, encoding='utf-8') as h:
    f = fnx.leggi_testo(h.read())
truth = interprete.Interprete(f, 'tabella')


def number(h, w):
    n = (w + 63) // 64 * 8
    x = h.read(n)
    if len(x) != n:
        sys.exit('NOT COMPARED: the file of the states is short')
    x = int.from_bytes(x, 'little')
    if x >> w:
        sys.exit(f'DIFFERENT: a value above its {w} bits')
    return x


def state(h):
    inputs = {n: number(h, w) for _i, n, w in f.ingressi}
    regs = {i: number(h, d['larghezza']) for i, d in f.regs.items()}
    return inputs, regs, mems(h)


def mems(h):
    out = {}
    for i, d in f.mems.items():
        n = (d['larghezza'] + 63) // 64
        x = h.read(8 * n * d['profondita'])
        if len(x) != 8 * n * d['profondita']:
            sys.exit('NOT COMPARED: the file of the states is short')
        words = struct.unpack(f'<{n * d["profondita"]}Q', x)
        out[i] = list(words) if n == 1 else [sum(y << 64 * j for j, y in enumerate(words[k:k + n])) for k in range(0, len(words), n)]
    return out


done, compared = 0, 0
with open(written, 'rb') as h:
    size = os.path.getsize(written)
    while h.tell() < size:
        inputs, regs, memories = state(h)
        truth.R.update(regs)
        truth.M.update(memories)
        truth.imposta(inputs)
        want = truth.valuta()
        got = {n: number(h, f.larghezze[v]) for n, v in f.uscite}
        truth.fronte()
        after_inputs, after, after_mem = state(h)
        for kind, a, b in (('outputs', want, got), ('registers', truth.R, after), ('memories', truth.M, after_mem), ('inputs', inputs, after_inputs)):
            if a != b:
                k = next(k for k in a if a[k] != b[k])
                sys.exit(f'DIFFERENT: state {done}, {kind}, first {k}')
        done += 1
        compared += len(got) + len(after) + sum(map(len, after_mem.values()))
if not done:
    print('NOT COMPARED: no state')
    sys.exit(2)
print(f'EQUAL to the interpreter of the project: {done} states, {len(f.nodi)} operations, {compared} values; {time.time() - start:.0f} s')
