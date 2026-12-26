"""Writes a finished program for F FPGAs (`multi-fpga/compile_multi.py`) as `run_v4.cpp` reads it. The words are decoded by `multi-fpga/fast_multi.py`.

    python export.py NAME OUT.run [--fault SEED]     NAME.fnxp.json, NAME.fnxp.bin, NAME.fnxc.bin -> OUT.run

OUT.run: arrays of 64-bit or 32-bit numbers, each one after its length in bytes, in the order of `pack`. Registers of the machine are written as
(core, register): cores are numbered by FPGA, the lane after the normal cores of its FPGA.
`--fault`: one instruction, chosen at random, computes something else. It says which one.
"""
import argparse
import os
import random
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', 'multi-fpga'))
import fast_multi  # noqa: E402

N, STRIDE = fast_multi.NUMBER, 4096
OTHER = {'ADD': 'SUB', 'SUB': 'ADD', 'AND': 'OR', 'OR': 'XOR', 'XOR': 'OR', 'ADDC': 'SUBB', 'SUBB': 'ADDC', 'SEQ': 'SLTU', 'SLTU': 'SEQ', 'SLTS': 'SLTU', 'MUL': 'MULH',
         'MULH': 'MUL', 'SHL': 'SHR', 'SHR': 'SHL', 'SRA': 'SHR'}


def spoil(m, seed):
    """one instruction computes something else; -> what was done"""
    r = random.Random(seed)
    while True:
        f = r.randrange(len(m.programs))
        q = m.programs[f][r.randrange(len(m.programs[f]))]
        name = fast_multi.OPS[q[1]]
        before = q.tolist()
        if name in OTHER:
            q[1] = N[OTHER[name]]
        elif name == 'MUX':
            q[2], q[3] = q[3], q[2]
        elif name == 'LUT':
            m.tables = np.append(m.tables, m.tables[q[7]] ^ np.uint16(1 << r.randrange(16)))      # a table of its own: the others keep theirs
            q[7] = len(m.tables) - 1
        elif name in ('SLICE', 'XSEND', 'SEND', 'LLD', 'LST', 'SET', 'GETC', 'FSHR', 'XRCV'):
            continue                                        # wires and memory: `compile_multi.py` follows those by name already
        if before != q.tolist():
            return f'FPGA {f} cycle {q[0]}: {name} {before[2:]} -> {fast_multi.OPS[q[1]]} {q.tolist()[2:]}'


def pack(m):
    doc, W, F = m.doc, m.doc['W'], m.doc['F']
    cores = sorted({(k['fpga'], k['core']) for k in doc['core']} | {(x['fpga'], m.lane) for x in doc.get('corsie', ())})
    bases = np.array([m.at(f, c, 0) for f, c in cores], np.int64)
    assert (np.diff(bases) > 0).all() and W <= 65536 and len(cores) <= 65535
    memory_of = np.array([m.memory_at.get(at, -W) // W for at in cores], np.int64)      # which piece of M, -1: none

    def split(i):
        """global register -> (core, register)"""
        core = np.searchsorted(bases, i, 'right') - 1
        return core, i - bases[core]
    place = lambda i: (lambda c, r: c * STRIDE + r)(*split(np.asarray(i, np.int64)))
    rows, starts = [], [0]
    for p in m.programs:
        q = p.astype(np.int64)
        t, op, a, b, c, d, to, k, more = q.T
        core = np.where(a >= 0, split(np.maximum(a, 0))[0], split(np.maximum(to, 0))[0])
        for x in (a, b, c, d):
            assert ((x < 0) | (split(np.maximum(x, 0))[0] == core)).all()      # an instruction reads its own core only
        send, xsend = op == N['SEND'], op == N['XSEND']
        to_core, to_reg = split(np.maximum(to, 0))
        assert (send | xsend | (to < 0) | (to_core == core)).all() and ((to >= 0) | (op == N['LST'])).all()
        memory = (op == N['LLD']) | (op == N['LST'])
        assert (k[memory] // W == memory_of[core[memory]]).all()
        extra = np.where(send, to_core, np.where(xsend, to, np.where(memory, k % W, np.where(op == N['LUT'], m.tables[np.where(op == N['LUT'], k, 0)], k))))
        field = lambda x: np.where(x < 0, 0, split(np.maximum(x, 0))[1])
        rows.append(np.stack([t, op, core, field(a), field(b), field(c), field(d), np.where(xsend | (to < 0), 0, to_reg), extra, more], 1))
        starts.append(starts[-1] + len(q))
    order = {n: i for i, n in enumerate(sorted(m.places))}
    at_rank, total = {}, 0
    for n in order:                                         # the number of a word of state depends on the names only: the same in every program of this chip
        at_rank[n] = total
        total += len(m.places[n][0])
    words = [(place(v), i, at_rank[n] + j) for i, (n, p) in enumerate(m.places.items()) for j, v in enumerate(p[0])]
    copies = sorted({(v, w) for p in m.places.values() for x in p[1:] for v, w in zip(x, p[0], strict=True) if v != w})      # some words of a copy are where the master has them
    copies = [(place(v), place(w)) for v, w in copies]
    mailboxes = [(q, place(m.places[n][0][j])) for n, x in m._cassettes().items() for j, q in x]
    mems, first = [], {}
    for n in sorted(doc['memorie']):
        first[n] = total
        total += doc['memorie'][n]['parole_per_voce'] * doc['memorie'][n]['profondita']
    for n, x in doc['memorie'].items():
        assert 'pezzi' not in x, f'{n}: a memory in pieces'
        mems.append((m.memory_at[x['fpga'], x['core']] + x['base'], x['parole_per_voce'] * x['profondita'], first[n]))
    inputs, outputs = list(doc['ingressi']), list(doc['uscite'])
    lane = [int(c == m.lane) for _f, c in cores]
    V = np.zeros(len(cores) * STRIDE, np.int64)
    V[place(np.arange(len(m.V)))] = m.V
    text = lambda names: np.frombuffer('\n'.join(names).encode(), np.uint8).astype(np.int64)
    big = lambda x, width: np.array(x, np.int64).reshape(-1, width)
    return [np.array([F, W, doc['L'], doc['vcpl'], len(cores), len(m.memory_at), len(m.K), len(m.X), doc['isa'], len(m.places)], np.int64), np.array(lane, np.int64), memory_of,
            np.array(starts, np.int64), np.concatenate(rows).astype(np.int32), V, m.K.astype(np.int64), big(np.stack([m.to, m.of], 1) if len(m.to) else [], 2),
            big(words, 3), big(copies, 2), big(mailboxes, 2), big(mems, 3), big([(inputs.index(n), j, q) for n, j, q in m.inputs], 3),
            big([(outputs.index(n), j, s) for n, j, s in m.outputs], 3), text(inputs), text(outputs), np.array([doc['ingressi'][n]['w'] for n in inputs], np.int64),
            np.array([doc['uscite'][n]['w'] for n in outputs], np.int64)]


def write(m, out):
    with open(out + '.tmp', 'wb') as f:
        for x in pack(m):
            x = np.ascontiguousarray(x)
            np.array([x.nbytes], np.int64).tofile(f)
            x.tofile(f)
    os.replace(out + '.tmp', out)


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('name')
    a.add_argument('out')
    a.add_argument('--fault', type=int)
    x = a.parse_args()
    m = fast_multi.Machine.from_files(x.name)
    early = sum(n.startswith('anticipa/') for n in m.places)
    if x.fault is not None:
        print('fault:', spoil(m, x.fault))
    write(m, x.out)
    print(f'{x.out}: isa {m.doc["isa"]}, {m.doc["F"]} FPGAs, {m.doc["vcpl"]} cycles, {sum(map(len, m.programs))} instructions, {len(m.places)} registers ({early} of them early reads), '
          f'{len(m.doc["memorie"])} memories')


if __name__ == '__main__':
    main()
