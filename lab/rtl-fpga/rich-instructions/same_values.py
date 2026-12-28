"""Every instruction of the program with the new instructions makes the value of the instruction it replaces, whatever its sources are.

    python same_values.py WORK rich|cores [FPGA...]            WORK: the folder of `measure.py`, with partN.pkl and richN.pkl (or coresN.pkl)

`fuse.same` runs the two programs from a random state: there most values are nearly always zero and a wrong step can stay hidden. Here both programs are cut at every
value that is still computed after `fuse`, except the field steps: each instruction starts from random sources, so nothing upstream can hide it.
There are no carries in these runs: the instructions that make or read one have to be the same in the two programs, and that is checked apart.
"""
import os
import pickle
import random
import sys
import types

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import rich  # noqa: E402

F, MODELS, FAULTS = rich.F, range(100, 116), 100


def program(folder, name):
    with open(os.path.join(folder, name), 'rb') as f:
        x = pickle.load(f)
    return getattr(x, 'W', x)


def cut(W, random_ones):
    """the program W, where whoever reads a value of `random_ones` gets a random one: -1 - x stands for x. A SEQ becomes a XOR: two random values are never equal, and that
    would hide a wrong source"""
    out = types.SimpleNamespace(tabella=getattr(W, 'tabella', [0] * 32), ingressi={}, stato={'all': dict(parole=[-1 - x for x in sorted(random_ones)], w=16 * len(random_ones))})
    out.istr = [dict(d, **{c: -1 - d[c] for c in F.REGS if d.get(c) in random_ones}, **({'nome': 'XOR'} if d['nome'] == 'SEQ' else {})) for d in W.istr]
    return out


def random_values(W, W2):
    """the values both programs have, but the constants and what a field step makes: the new program may go around a step that is still there for somebody else"""
    const = {d['rd']: d['v'] for d in W.istr if d['nome'] == 'SET'}
    makes = {d['rd']: d for d in W.istr if d['rd'] is not None}
    after = {d['rd'] for d in W2.istr if d['rd'] is not None}
    return {x for d in W.istr for c in F.REGS if c in d for x in [d[c]] if x not in makes or x in after and x not in const and not F.as_field(makes[x], const)}


def carries_changed(W, W2):
    """the instructions with a carry that `fuse` touched: it must not"""
    old = {d['rd']: d for d in W.istr if d['rd'] is not None}
    return [d for d in W2.istr if d['nome'] in ('ADD', 'ADDC', 'SUB', 'SUBB', 'GETC') and d != old[d['rd']]]


def spoiled(d):
    if 'fld' in d:                                          # a step that starts one bit later, a condition one bit further
        c, (lo, w, pos) = d['fld']
        return dict(d, fld=(c, ((lo + 1) % 16, w, pos)))
    return dict(d, bit=(d['bit'] + 1) % 16)


def main():
    folder, name, wrong = sys.argv[1], sys.argv[2], 0
    for p in sys.argv[3:] or map(str, range(8)):
        before, after = program(folder, f'part{p}.pkl'), program(folder, f'{name}{p}.pkl')
        new = [j for j, d in enumerate(after.istr) if rich.rich(d)]
        random_ones, there = random_values(before, after), [d['rd'] for d in after.istr if d['rd'] is not None]
        # the others read a step that is still there: their source is that step of a random value, often zero where the fault looks
        whole = [j for j in new if after.istr[j][after.istr[j]['fld'][0] if 'fld' in after.istr[j] else 'c'] in random_ones]
        chosen, bad = random.Random(p).sample(whole, FAULTS), set(d['rd'] for d in carries_changed(before, after))
        A, B = cut(before, random_ones), cut(after, random_ones)
        seen = set()
        for seed in MODELS:
            (V, w), (V2, w2) = F.run(A, seed), F.run(B, seed)
            bad.update(x for x in there if V[x] != V2[x])
            bad.update(['a write to memory'] if w != w2 else [])
            right = [B.istr[j] for j in chosen]
            for j in chosen:
                B.istr[j] = spoiled(B.istr[j])
            V2 = F.run(B, seed)[0]
            seen.update(j for j in chosen if V[after.istr[j]['rd']] != V2[after.istr[j]['rd']])
            for j, d in zip(chosen, right):
                B.istr[j] = d
        print(f'FPGA {p}: {len(before.istr)} -> {len(after.istr)} instructions, {len(new)} new ({len(new) - len(whole)} after a step that is still there): '
              f'{f"{len(bad)} WRONG VALUES" if bad else "every value is right"}; {len(seen)} of {FAULTS} planted faults seen', flush=True)
        wrong += bool(bad) or len(seen) < .95 * FAULTS
    return wrong


if __name__ == '__main__':
    sys.exit(main())
