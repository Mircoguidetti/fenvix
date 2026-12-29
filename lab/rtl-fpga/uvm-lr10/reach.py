"""States of the registers and inputs in which a given write of a memory really changes the memory, in each piece of 16 bits: the instructions of a program store one piece each. With plain random states most writes of a big chip happen in 30 cycles, but some hundreds
do not, and a program that lost one of those would look right. Used by run_early.py.

A local search: from a random state, follow the write enable (then the address, then the data) back to registers and inputs, change what stands in the way, look again. It proves nothing by
itself: `Reach.state` says that a write is reached only after working out its enable, address and data in the state it gives.
"""
import random

from ops import OPS, maschera


class Reach:
    def __init__(self, f, M, tries=80):
        self.f, self.M, self.tries, self.order, self.cones = f, M, tries, {i: k for k, i in enumerate(f.nodi)}, {}
        self.writes = {(m, k): w for m, d in f.mems.items() for k, w in enumerate(d['scritture'])}

    def pieces(self):
        return {(m, k, p) for m, k in self.writes for p in range((self.f.mems[m]['larghezza'] + 15) // 16)}

    def cone(self, write):
        write = write[:2]
        if write not in self.cones:
            seen, stack = set(), list(self.writes[write])
            while stack:
                i = stack.pop()
                if i not in seen:
                    seen.add(i)
                    if i in self.f.nodi:
                        op, _w, args, _n = self.f.nodi[i]
                        stack += args[1:] if op == 'memr' else args
            nodes = sorted((i for i in seen if i in self.order), key=self.order.get)
            self.cones[write] = nodes, seen.difference(nodes)
        return self.cones[write]

    def values(self, write, state):
        nodes, leaves = self.cone(write)
        v, W = {i: state[i] for i in leaves}, self.f.larghezze
        for i in nodes:
            op, w, args, n = self.f.nodi[i]
            if op == 'memr':
                m, a = self.M[args[0]], v[args[1]]
                v[i] = state.get((args[0], a), m[a]) if a < len(m) else 0
            else:
                v[i] = OPS[op][2](w, [W[a] for a in args], [v[a] for a in args], n)
        return v

    def misses(self, write, v, state):
        """`write`: (memory, which of its writes, piece). None if it changes that piece of the memory, else (node, mask, value) that it wants"""
        (en, at, data), m = self.writes[write[:2]], self.M[write[0]]
        if not v[en]:
            return en, 1, 1
        if v[at] >= len(m):
            return at, maschera(self.f.larghezze[at]), self.r.randrange(len(m))
        low = 1 << 16 * write[2]
        return (data, low, ~v[data] & low) if not (v[data] ^ state.get((write[0], v[at]), m[v[at]])) >> 16 * write[2] & 0xFFFF else None

    def want(self, i, mask, value, v, new, depth=0):
        """put in `new` a change of registers and inputs that brings the bits `mask` of node i nearer to `value`"""
        if depth > 900 or not mask or v[i] & mask == value:
            return
        r, W, old = self.r, self.f.larghezze, v[i]
        if i not in self.f.nodi:
            new[i] = new.get(i, old) & ~mask | value
            return
        op, w, args, n = self.f.nodi[i]

        def go(a, m, x):
            self.want(a, m, x & m, v, new, depth + 1)
        if op == 'memr':
            hits = [a for a, x in enumerate(self.M[args[0]]) if x & mask == value]
            m, a = self.M[args[0]], v[args[1]]
            if hits and r.random() < .7:
                go(args[1], maschera(W[args[1]]), r.choice(hits))
            elif a < len(m):                                                # or another word in the memory
                new[args[0], a] = new.get((args[0], a), old) & ~mask | value
            else:
                go(args[1], maschera(W[args[1]]), r.randrange(len(m)))
        elif op in ('and', 'or'):
            one = op == 'and'                                               # `one`: this bit wants both operands; the other one is enough from either
            both, either = (value & ~old, old & mask & ~value) if one else (old & mask & ~value, value & ~old)
            for a in args:
                go(a, both, both if one else 0)
            go(r.choice(args), either, 0 if one else either)
        elif op == 'xor':
            a, b = r.sample(args, 2)
            go(a, mask, value ^ v[b])
        elif op == 'mux':
            now = bool(v[args[0]])
            take = now if r.random() < .6 else not now
            go(args[0], maschera(W[args[0]]), r.choice([1, r.getrandbits(W[args[0]]) or 1]) if take and not now else v[args[0]] if take == now else 0)
            go(args[1 if take else 2], mask, value)
        elif op == 'extract':
            go(args[0], mask << n[0], value << n[0])
        elif op == 'concat':
            low = 0
            for a in reversed(args):
                go(a, mask >> low & maschera(W[a]), value >> low)
                low += W[a]
        elif op == 'repl':
            k = W[args[0]]
            ones = r.choice([j for j in range(w // k) if mask >> j * k & maschera(k)])
            go(args[0], mask >> ones * k & maschera(k), value >> ones * k)
        elif op in ('add', 'sub'):
            t, (a, b) = old & ~mask | value, args
            if r.random() < .5:
                go(a, maschera(W[a]), t - v[b] if op == 'add' else t + v[b])
            else:
                go(b, maschera(W[b]), t - v[a] if op == 'add' else v[a] - t)
        elif op in ('shl', 'shru') and r.random() < .7 and v[args[1]] < w:
            s = v[args[1]]
            go(args[0], mask >> s if op == 'shl' else mask << s & maschera(w), value >> s if op == 'shl' else value << s)
        elif len(args) == 2:                                                # comparisons, and what is left: try some operands
            a, b = r.sample([0, 1], 2)
            if self.f.nodi.get(args[a], ' ')[0] == 'const':
                a, b = b, a
            full, x = maschera(W[args[a]]), v[args[b]]
            for t in [x, *r.sample([x + 1, x - 1, 0, full], 4), *(r.getrandbits(W[args[a]]) for _ in range(12))]:
                p = [t & full] * 2
                p[b] = x
                if OPS[op][2](w, [W[y] for y in args], p, n) & mask == value:
                    go(args[a], full, t & full)
                    break

    def state(self, missed, state, seed):
        """`state` {register or input: value, (memory, address): word} is changed so that as many as possible of the `missed` writes are reached -> those"""
        self.r, done = random.Random(seed), []
        missed = sorted(missed)
        self.r.shuffle(missed)
        for write in missed:
            changed = {}
            for _ in range(self.tries):
                now = _Over(state, changed)
                v = self.values(write, now)
                goal = self.misses(write, v, now)
                if not goal:
                    break
                new, (en, at, data) = {}, self.writes[write[:2]]
                if goal[0] == data and v[at] < len(self.M[write[0]]) and v[en] and self.r.random() < .5:
                    new[write[0], v[at]] = v[data] ^ goal[1]                # the data may be a constant that the memory holds already: another word there
                else:
                    self.want(*goal, v, new)
                changed.update(new)
            else:
                continue
            both = _Over(state, changed)
            if all(self.misses(x, self.values(x, both), both) is None for x in done if any(i in self.cones[x[:2]][1] or i.__class__ is tuple for i in changed)):
                state.update(changed)
                done.append(write)
        return done


class _Over:
    def __init__(self, below, above):
        self.below, self.above = below, above

    def __getitem__(self, i):
        return self.above[i] if i in self.above else self.below[i]

    def get(self, i, other):
        return self.above[i] if i in self.above else self.below.get(i, other)
