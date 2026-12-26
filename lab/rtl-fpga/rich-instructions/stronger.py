#!/usr/bin/env python3
"""How many instructions a better compiler can take away with the instructions of today only, beyond `rich.joined`: a count, not a compilation (no cycles).
   stronger.py part0.pkl [part1.pkl ...]       the files that `measure.py --work` leaves; one line for each FPGA: today, joined, stronger, rich
Written by an external reviewer to show that `rich.joined` is not the most that can be done, and tidied up here. What it adds: a step taken from any earlier value of the chain, a
step that is a mask as an AND with a constant, and a mask inside the logic instruction that reads it, as a LUT with the constant as a source (the table has 32 entries).
It is not the most either: only more than `joined`."""
import collections
import copy
import gc
import pickle
import sys

import rich  # first: the folders
import work_folder  # noqa: F401  (the classes inside the files)

F = rich.F
SEEDS = range(3)
real = lambda W: sum(d['nome'] != 'SET' for d in W.istr)


class Table:
    """the 32 functions of the LUTs, with the places that no LUT uses"""

    def __init__(self, W):
        self.entries = list(getattr(W, 'tabella', [0] * 32))
        self.used = {d['f'] for d in W.istr if d['nome'] == 'LUT'}

    def __call__(self, t):
        """the number of the function t, or None when the table is full"""
        i = next((i for i in self.used if self.entries[i] == t), None)
        if i is None:
            i = next((i for i in range(len(self.entries)) if i not in self.used), None)
            if i is not None:
                self.entries[i] = t
                self.used.add(i)
        return i


def step_of_today(rd, x, f, constant):
    """the instruction of today that is the step f of x, or None"""
    lo, w, at = f
    if at == 0:
        return dict(nome='SLICE', rd=rd, a=x, lo=lo, w=w)
    if lo == 0 and w == 16 - at:
        return dict(nome='SHL', rd=rd, a=x, k=at)
    if lo == at:
        return dict(nome='AND', rd=rd, a=x, b=constant((1 << w) - 1 << lo))
    return None


def logic(d, table, value):
    """bit made by the logic instruction d when its sources have the bits of `value`"""
    if d['nome'] == 'LUT':
        return table.entries[d['f']] >> sum(value[d[c]] << i for i, c in enumerate(F.REGS)) & 1
    a, b = value[d['a']], value[d['b']]
    return {'AND': a & b, 'OR': a | b, 'XOR': a ^ b}[d['nome']]


def mask_inside(d, table, chains, constant, numbers):
    """d with the masks of its sources inside it, as long as four sources and the table are enough"""
    leaves = list(dict.fromkeys(d[c] for c in F.REGS if c in d))
    for x in list(leaves):
        for y, (lo, w, at) in reversed(chains.get(x, [])):
            if lo != at:
                continue
            m = constant((1 << w) - 1 << lo)
            more = list(dict.fromkeys([z for z in leaves if z != x] + [y, m]))
            if len(more) > 4:
                continue
            t = 0
            for i in range(16):
                value = {z: i >> k & 1 for k, z in enumerate(more)}
                t |= logic(d, table, {**value, x: value[y] & value[m]}) << i
            f = table(t)
            if f is None:
                numbers['table full'] += 1
                continue
            leaves = more
            d = dict(nome='LUT', rd=d['rd'], f=f, **dict(zip(F.REGS, more + [more[0]] * (4 - len(more)))))
            numbers['masks inside a LUT'] += 1
            break
    return d


def stronger(W):
    W, _n = rich.joined(W)
    out, table, numbers, chains, new = copy.copy(W), Table(W), collections.Counter(), {}, []
    out.origine = list(W.origine)
    carries = {d['c'] for d in W.istr if d['nome'] in ('ADDC', 'SUBB')} | {d['a'] for d in W.istr if d['nome'] == 'GETC'}
    const = {d['rd']: d['v'] for d in W.istr if d['nome'] == 'SET'}
    place = {v: x for x, v in const.items()}

    def constant(v):
        if v not in place:
            place[v] = len(out.origine)
            out.origine.append(None)
            new.append(dict(nome='SET', rd=place[v], v=v))
        return place[v]
    istr = []
    for d in W.istr:
        step = F.as_field(d, const) if d['rd'] not in carries else None
        if step:
            x, f = step
            chains[d['rd']] = [(x, f)] + [(y, h) for y, h in ((y, F.then(g, f)) for y, g in chains.get(x, [])) if h]
            for y, g in reversed(chains[d['rd']][1:]):
                e = step_of_today(d['rd'], y, g, constant)
                if e:
                    numbers['steps taken from further'] += y != d['a']
                    d = e
                    break
        elif d['nome'] == 'MUX':
            d = dict(d, c=next((y for y, (lo, _w, at) in reversed(chains.get(d['c'], [])) if lo == at == 0), d['c']))
        elif d['nome'] in ('AND', 'OR', 'XOR', 'LUT') and d['rd'] not in carries:
            d = mask_inside(d, table, chains, constant, numbers)
        istr.append(d)
    alive, kept = {x for _n, _w, xs in W.uscite for x in xs} | {x for s in W.stato.values() for x in s['next']}, []
    for d in reversed(new + istr):
        if d['nome'] == 'LST' or d['rd'] in alive:
            kept.append(d)
            alive.update(d[c] for c in F.REGS if c in d)
    out.istr, out.tabella = sorted(kept[::-1], key=lambda d: d['nome'] != 'SET'), table.entries
    for j, d in enumerate(out.istr):
        if d['rd'] is not None:
            out.origine[d['rd']] = ('istr', j)
    return out, dict(numbers)


def same(W, W2, seeds=SEEDS):
    """same memories, outputs and state, and the same value under every name that is still there; `fuse.same` does not know the new constants"""
    old = {d['rd'] for d in W.istr if d['rd'] is not None}
    want = {x for _n, _w, xs in W.uscite for x in xs} | {x for s in W.stato.values() for x in s['next']} | {d['rd'] for d in W2.istr if d['rd'] in old}
    for seed in seeds:
        (V, w), (V2, w2) = F.run(W, seed), F.run(W2, seed)
        if w != w2 or any(V[x] != V2[x] for x in want):
            return False
    return True


def main():
    gc.disable()
    total = collections.Counter()
    for name in sys.argv[1:]:
        with open(name, 'rb') as f:
            W = pickle.load(f).W
        W2, numbers = stronger(W)
        if not same(W, W2) or any(rich.rich(d) for d in W2.istr):
            raise rich.Wrong(f'{name}: not the same program')
        row = dict(today=real(W), joined=real(rich.joined(W)[0]), stronger=real(W2), rich=real(rich.fused(W)[0]))
        total.update(row)
        print(name.rsplit('/', 1)[-1], row, numbers, flush=True)
    print('all', dict(total), {k: f'{100 * (v / total["today"] - 1):.1f} %' for k, v in total.items()})


if __name__ == '__main__':
    main()
