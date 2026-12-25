"""Estimate of richer instructions: every instruction may take ONE of its sources through a field step, field(x) = ((x >> lo) mod 2^w) << pos,
and a MUX may test any bit of its condition. The step SLICE / SHL / SHR / AND with a mask of adjacent ones then disappears when nobody else reads it.
Nothing of this exists in the engine: this file only counts, and checks on random values that the program still computes the same.
A program word is 64 bits and a URAM row 72: the widest case (LUT with three sources, or MUX, with a field) needs 4 + 5 + 44 + 14 = 67 bits.

fuse(W) -> (W2, numbers).  Usage: python -I -B fuse.py FOLDER P [P ...]    pieces of lr10-fnxir/pezzi_lr10.py or whole_piece.py
"""
import collections
import copy
import os
import random
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
R = os.path.join(HERE, '..', '..')
M16 = 0xFFFF
REGS = ('a', 'b', 'c', 'd')
SYMMETRIC = ('OR', 'AND', 'XOR', 'SEQ')


def field(x, f):
    lo, w, pos = f
    return (((x >> lo) & ((1 << w) - 1)) << pos) & M16


def then(f, g):
    """the field step f followed by g, as one step; None if nothing is left of the value"""
    lo, w, pos = f
    lo2, w2, pos2 = g
    # bits of the first result that hold data: pos .. pos + w - 1; g keeps lo2 .. lo2 + w2 - 1
    first, last = max(pos, lo2), min(pos + w, lo2 + w2, lo2 + 16 - pos2)
    return None if first >= last else (lo + first - pos, last - first, first - lo2 + pos2)


def as_field(d, const):
    """(source, field) if the instruction is a field step"""
    n = d['nome']
    if n == 'SLICE':
        return d['a'], (d['lo'], d['w'], 0)
    if n == 'SHL' and d['k']:
        return d['a'], (0, 16 - d['k'], d['k'])
    if n == 'SHR' and d['k']:
        return d['a'], (d['k'], 16 - d['k'], 0)
    if n == 'AND':
        for x, m in ((d['a'], d['b']), (d['b'], d['a'])):
            v = const.get(m)
            if v and x not in const:
                lo = (v & -v).bit_length() - 1
                if (v >> lo) & ((v >> lo) + 1) == 0:
                    return x, (lo, (v >> lo).bit_length(), lo)
    return None


def readers(W):
    u = collections.Counter(d[c] for d in W.istr for c in REGS if c in d)
    for _n, _w, xs in W.uscite:
        u.update(xs)
    for s in W.stato.values():
        u.update(s['next'])
    return u


def fuse(W):
    W2 = copy.copy(W)
    W2.origine = list(W.origine)
    carries = {d['c'] for d in W.istr if d['nome'] in ('ADDC', 'SUBB')} | {d['a'] for d in W.istr if d['nome'] == 'GETC'}
    const = {d['rd']: d['v'] for d in W.istr if d['nome'] == 'SET'}
    use, steps, out, n = readers(W), {}, [], collections.Counter()

    def take(d, where):
        """replaces the best source among `where` with the source of its field step"""
        can = [c for c in where if d[c] in steps]
        if not can:
            return
        c = min(can, key=lambda c: use[d[c]])
        src, f = steps[d[c]]
        d['fld'], d[c] = (c, f), src
        n['fields taken'] += 1

    for d in W.istr:
        d = dict(d)
        s = as_field(d, const)
        if s and d['rd'] not in carries:
            src, f = s
            if src in steps:
                src2, g = steps[src]
                g = then(g, f)
                if g:
                    src, f = src2, g
                    n['steps joined'] += 1
            steps[d['rd']] = (src, f)
            d = {'nome': 'FLD', 'rd': d['rd'], 'a': src, 'fld': ('a', f)}
        elif d['nome'] in SYMMETRIC and d['a'] != d['b']:
            take(d, ('a', 'b'))
        elif d['nome'] == 'MUX':
            if d['c'] in steps and steps[d['c']][1][2] == 0:
                src, f = steps[d['c']]
                d['c'], d['bit'] = src, f[0]
                n['conditions taken'] += 1
            take(d, ('a', 'b'))
        elif d['nome'] == 'LUT':
            leaves = list(dict.fromkeys(d[c] for c in REGS))
            if len(leaves) <= 3:
                many = [c for c in REGS if list(d[x] for x in REGS).count(d[c]) == 1]
                take(d, many)
        out.append(d)
    alive = set()
    for _n, _w, xs in W.uscite:
        alive.update(xs)
    for s in W.stato.values():
        alive.update(s['next'])
    keep = [False] * len(out)
    for j in range(len(out) - 1, -1, -1):
        d = out[j]
        if d['nome'] == 'LST' or d['rd'] in alive:
            keep[j] = True
            alive.update(d[c] for c in REGS if c in d)
    for j, d in enumerate(out):
        if not keep[j] and d['rd'] is not None:
            W2.origine[d['rd']] = None
    W2.istr = [d for j, d in enumerate(out) if keep[j]]
    for j, d in enumerate(W2.istr):
        if d['rd'] is not None:
            W2.origine[d['rd']] = ('istr', j)
    real = [sum(d['nome'] != 'SET' for d in x) for x in (W.istr, W2.istr)]
    n['instructions before'], n['instructions after'] = real
    return W2, n


def run(W, seed):
    """all the values of one cycle from random state: {value: (16 bits, carry)} and the writes to memory, in order"""
    r = random.Random(seed)
    V, C, writes, table = {}, collections.defaultdict(int), [], getattr(W, 'tabella', [0] * 32)
    for s in W.stato.values():
        for j, x in enumerate(s['parole']):
            left = min(16, s['w'] - 16 * j)
            V[x] = r.getrandbits(16) & ((1 << left) - 1)
    for s in W.ingressi.values():
        for j, x in enumerate(s['parole']):
            V[x] = r.getrandbits(16) & ((1 << min(16, s['w'] - 16 * j)) - 1)
    for d in W.istr:
        g = {c: V[d[c]] for c in REGS if c in d}
        if 'fld' in d:
            c, f = d['fld']
            g[c] = field(g[c], f)
        if 'bit' in d:
            g['c'] >>= d['bit']
        a, b, c, e = (g.get(x, 0) for x in REGS)
        n, k, carry = d['nome'], d.get('k', 0), 0
        signed = lambda v: v - 65536 if v & 32768 else v
        if n == 'SET': v = d['v']
        elif n == 'FLD': v = a
        elif n in ('ADD', 'ADDC'): v = a + b + (C[d['c']] if n == 'ADDC' else 0); carry = v >> 16
        elif n in ('SUB', 'SUBB'): v = a - b - (C[d['c']] if n == 'SUBB' else 0); carry = int(v < 0)
        elif n == 'GETC': v = C[d['a']]
        elif n == 'MUL': v = a * b
        elif n == 'MULH': v = (a * b) >> 16
        elif n == 'AND': v = a & b
        elif n == 'OR': v = a | b
        elif n == 'XOR': v = a ^ b
        elif n == 'SHL': v = a << k
        elif n == 'SHR': v = a >> k
        elif n == 'SRA': v = signed(a) >> k
        elif n == 'FSHR': v = ((b << 16) | a) >> k
        elif n == 'SLICE': v = (a >> d['lo']) & ((1 << d['w']) - 1)
        elif n == 'SEQ': v = int(a == b)
        elif n == 'SLTU': v = int(a < b)
        elif n == 'SLTS': v = int(signed(a) < signed(b))
        elif n == 'MUX': v = a if c & 1 else b
        elif n == 'LUT':
            t = table[d['f']]
            v = sum(((t >> ((a >> i & 1) | (b >> i & 1) << 1 | (c >> i & 1) << 2 | (e >> i & 1) << 3)) & 1) << i for i in range(16))
        elif n == 'LLD': v = random.Random(f'{seed} {d["mem"]} {d.get("base")} {a}').getrandbits(16)
        elif n == 'LST': writes.append((d['mem'], d.get('base'), a, b, c & 1)); continue
        else: raise SystemExit(f'unknown instruction {n}')
        V[d['rd']], C[d['rd']] = v & M16, carry
    return V, writes


def same(W, W2, seeds):
    """the writes to memory, the outputs, the next state and every value that is still computed are equal"""
    want = {x for _n, _w, xs in W.uscite for x in xs} | {x for s in W.stato.values() for x in s['next']} | {d['rd'] for d in W2.istr if d['rd'] is not None}
    for seed in seeds:
        (V, w), (V2, w2) = run(W, seed), run(W2, seed)
        if w != w2 or any(V[x] != V2[x] for x in want):
            return False
    return True


def steps_right():
    """joining two field steps gives the same value as doing them one after the other: every step after every step, on 40 values"""
    every = [(lo, w, pos) for lo in range(16) for w in range(1, 17 - lo) for pos in range(16)]
    xs = [0, M16] + [1 << i for i in range(16)] + [random.Random(7).getrandbits(16) for _ in range(22)]
    r, bad, wrong_seen, joined = random.Random(3), 0, 0, 0
    for _ in range(200000):
        f, g = r.choice(every), r.choice(every)
        h = then(f, g)
        bad += any(field(field(x, f), g) != (field(x, h) if h else 0) for x in xs)
        if h:                                       # planted fault: the joined step starts one bit later
            joined += 1
            wrong_seen += any(field(field(x, f), g) != field(x, (h[0] + 1, h[1], h[2])) for x in xs)
    return f'{bad} of 200000 pairs; planted faults seen {wrong_seen} of {joined}'


def main():
    print('joined steps wrong:', steps_right())
    sys.path.insert(0, os.path.join(R, 'o8-memorie'))
    import lr10
    import lut
    for p in sys.argv[2:]:
        W = lut.fondi(lr10.programma(sys.argv[1], p)[0])[0]
        W2, n = fuse(W)
        ok = same(W, W2, range(3))
        seen = 0                                    # planted faults: one field moved by one place, 20 times, one at a time
        for i in range(20):
            broken = copy.copy(W2)
            j = random.Random(i).choice([j for j, d in enumerate(W2.istr) if 'fld' in d])
            c, (lo, w, pos) = W2.istr[j]['fld']
            broken.istr = list(W2.istr)
            broken.istr[j] = dict(W2.istr[j], fld=(c, ((lo + 1) % 16, w, pos)))
            seen += not same(W, broken, range(12))
        a, b = n['instructions before'], n['instructions after']
        print(f'piece {p}: {a} -> {b} instructions ({100 * (b / a - 1):.1f} %); same values {ok}; planted faults seen {seen} of 20; '
              + ', '.join(f'{k} {v}' for k, v in n.items() if not k.startswith('instr')))
        mix = collections.Counter(d['nome'] + ('+field' if 'fld' in d and d['nome'] != 'FLD' else '') for d in W2.istr if d['nome'] != 'SET')
        print('   left:', ', '.join(f'{k} {100 * v / b:.0f} %' for k, v in mix.most_common(14)))


if __name__ == '__main__':
    main()
