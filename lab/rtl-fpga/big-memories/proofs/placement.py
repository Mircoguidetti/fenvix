"""Proof 2c: where the memories go when every core may have one (`--memories-every 1`, `_memorie` of fase2/compilatore/dividi.py).

    python3 -I placement.py TREE BEFORE [HOW MANY]        BEFORE: a tree made with `build_tree.py --base`

A piece of a cut memory fills a core. Random lists of full pieces and small memories, thrown in random cores: when the small ones are at most half of what the other cores
hold there is always a place for all, and it must be found, with nobody over the size of a core. Without cut memories the answer, or the refusal, is that of BEFORE."""
import collections
import importlib.util
import os
import random
import sys
import types


def load(tree, name):
    folder = os.path.join(os.path.abspath(tree), 'lab', 'rtl-fpga', 'fase2', 'compilatore')
    for x in 'legalizza', 'split_memories', 'ops', 'fnx':
        sys.modules.pop(x, None)
    sys.path.insert(0, folder)
    spec = importlib.util.spec_from_file_location(name, os.path.join(folder, 'dividi.py'))
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    return m


def main():
    new, old = load(sys.argv[1], 'new'), load(sys.argv[2], 'old')
    count, size, tally, bad = int(sys.argv[3]) if len(sys.argv) > 3 else 20000, 1024, collections.Counter(), []
    for seed in range(count):
        r = random.Random(seed)
        full, k, cut = r.randint(0, 8), r.randint(2, 12), seed % 2
        full = min(full, k - 1)
        words, left = [size] * full, (k - full) * size // 2
        while left > 0 and len(words) < 40:
            words.append(min(left, r.choice([1, 8, 64, 300, size // 2])))
            left -= words[-1]
        r.shuffle(words)
        W = types.SimpleNamespace(memorie={i: {'P': 1, 'n': n, 'nome': f'm#{i}.0' if cut and n == size else f'm{i}'} for i, n in enumerate(words)})
        g = types.SimpleNamespace(memoria_di={i: i for i in W.memorie if r.random() < .9})
        parts = [r.randrange(k) for _ in words]

        def place(m):
            part = list(parts)                                                      # noqa: B023
            try:
                where = m._memorie(W, g, part, k, size)                             # noqa: B023
            except m.ErroreDividi as e:
                return str(e)
            used = collections.Counter()
            for i, p in where.items():
                used[p] += words[i]                                                 # noqa: B023
            if max(used.values(), default=0) > size or any(part[i] != where[i] for i in g.memoria_di) or set(where) != set(W.memorie):       # noqa: B023
                return 'WRONG'
            return where
        a, b = place(new), place(old)
        pieces = cut and full
        tally['with pieces' if pieces else 'without', 'refused before' if isinstance(b, str) else 'accepted before', 'refused now' if isinstance(a, str) else 'accepted now'] += 1
        if a == 'WRONG' or (isinstance(a, str) if pieces else a != b) or pieces and not isinstance(b, str) and a != b:
            bad.append((seed, a, b))
    for x, n in sorted(tally.items()):
        print(*x, n)
    print(f'{count} lists, {len(bad)} wrong', bad[:2])
    return bool(bad)


if __name__ == '__main__':
    sys.exit(main())
