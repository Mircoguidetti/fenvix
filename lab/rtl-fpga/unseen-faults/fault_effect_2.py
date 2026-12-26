"""Second way, written from nothing: the same question as fault_effect.py, over single bits and with a solver of another family (CaDiCaL).

Usage: python fault_effect_2.py PROGRAM.fnxm FAULTS OUT.txt [--seconds S] [--jobs J] [--only LABEL,...] [--break RULE]      (python-sat 1.9.dev27)
It shares no code with fault_effect.py. Sources: docs/rtl-fpga/contratti/isa.csv for what an instruction does, fase3/modello/motore.cpp for the .fnxm
and for the order: what a cycle reads was written in an earlier cycle; the exchange between FPGAs comes last.
Both programs become one net of ANDs and inverters in which equal pieces exist once, so what the fault does not touch disappears by itself. Then one
question for the solver: can any bit that is looked at after the cycle differ? A memory read is a free word; two reads of one address give the same word.
  NO EFFECT / EFFECT / UNKNOWN: as in fault_effect.py. --break RULE: an error on purpose (or, mux), for test_solvers.sh
"""
import argparse
import multiprocessing as mp
import time

from pysat.solvers import Solver

FALSE, TRUE = 0, 1                                          # a literal is 2 * node + inverted; node 0 is the constant


class Net:
    """ANDs and inverters, every pair once"""
    def __init__(self):
        self.pair, self.known = [None], {}

    def free(self):
        self.pair.append(None)
        return 2 * len(self.pair) - 2

    def both(self, a, b):
        if a > b:
            a, b = b, a
        if a == FALSE or a == b ^ 1:
            return FALSE
        if a in (TRUE, b):
            return b
        x = self.known.get((a, b))
        if x is None:
            self.pair.append((a, b))
            x = self.known[a, b] = 2 * len(self.pair) - 2
        return x

    def any(self, a, b):
        return self.both(a ^ 1, b ^ 1) ^ 1

    def odd(self, a, b):
        if a < 2:
            return b ^ a
        if b < 2:
            return a ^ b
        turn = (a ^ b) & 1                                  # the same node for a pair and for its inverses
        a, b = sorted((a & ~1, b & ~1))
        if a == b:
            return turn
        return self.any(self.both(a, b ^ 1), self.both(a ^ 1, b)) ^ turn

    def choose(self, c, a, b):
        if a == b:
            return a
        return self.any(self.both(c, a), self.both(c ^ 1, b))

    def every(self, xs):
        out = TRUE
        for x in xs:
            out = self.both(out, x)
        return out

    def same(self, a, b):
        return self.every(self.odd(x, y) ^ 1 for x, y in zip(a, b, strict=True))

    def plus(self, a, b, carry):
        out = []
        for x, y in zip(a, b, strict=True):
            half = self.odd(x, y)
            out.append(self.odd(half, carry))
            carry = self.any(self.both(x, y), self.both(half, carry))
        return out, carry

    def times(self, a, b):
        total = [FALSE] * 32
        for i, y in enumerate(b):
            row = [FALSE] * i + [self.both(x, y) for x in a] + [FALSE] * (16 - i)
            total, _ = self.plus(total, row, FALSE)
        return total


def word(v, n=16):
    return [v >> i & 1 for i in range(n)]


class File:
    """what is needed of a .fnxm, taken token by token as motore.cpp does"""
    def __init__(self, path):
        with open(path, encoding='ascii') as h:
            t = iter(h.read().split())

        def tag(x):
            y = next(t)
            if y != x:
                raise ValueError(f'{x} expected, {y} found')

        def num(n=1):
            return [int(next(t)) for _ in range(n)]
        tag('FNXM')
        if num() != [2]:
            raise ValueError('another version')
        tag('P')
        _f, _nx, _ny, self.R, self.W, _p, self.L, _v, _rn = num(9)
        tag('OPS')
        self.ops = [next(t) for _ in range(num()[0])]
        tag('CORE')
        self.where, self.tables, self.begin = [], [], {}
        for c in range(num()[0]):
            self.where.append(tuple(num(2)))
            self.tables.append(num(32))
            for _ in range(num()[0]):
                r, v = num(2)
                self.begin[c, r] = word(v)
        at = {x: i for i, x in enumerate(self.where)}
        tag('E')
        self.code = []
        for _ in range(num()[0]):
            cycle, core, op, rd, a, b, c, d, k, lo, w, v, f, base, dest, slot = num(16)
            next(t)
            to = at[self.where[core][0], dest] if self.ops[op] == 'SEND' else core
            self.code.append(dict(cycle=cycle, core=core, op=self.ops[op], rd=rd, a=a, b=b, c=c, d=d, k=k, lo=lo, w=w, v=v, f=f, base=base, to=to, slot=slot))
        self.given, self.looked = {}, set()                 # place -> (name, word, bits) at the start; places compared at the end
        tag('IN')
        for _ in range(num()[0]):
            name = next(t)
            w, words = num(2)
            for j in range(words):
                for _ in range(num()[0]):
                    self.given[tuple(num(2))] = ('in ' + name, j, min(16, w - 16 * j))
        for kind in ('REG', 'OUT'):
            tag(kind)
            for _ in range(num()[0]):
                name = next(t)
                w, words, copies = num(3)
                for i in range((1 + copies) * words):
                    q = tuple(num(2))
                    self.looked.add(q)
                    if kind == 'REG':
                        self.given[q] = ('reg ' + name, i % words, min(16, w - 16 * (i % words)))
        tag('MEM')
        self.memories = {}                                  # core -> (base, entries, words of one entry, bits in its last word)
        for _ in range(num()[0]):
            next(t)
            core, w, entries, per, base = num(5)
            if core < 0:                                        # ISA.md, section 6: `pezzi`
                raise ValueError('a memory in many cores, not handled here')
            self.memories.setdefault(core, []).append((base, entries, per, w - 16 * (per - 1)))
        tag('SCAMBI')


class Run:
    """one cycle of the program over the net; two runs share the net, the words at the start and the words read from memories"""
    def __init__(self, f, net, free, reads, broken):
        self.f, self.net, self.free, self.reads, self.broken = f, net, free, reads, broken
        self.now, self.carry, self.stores, self.sent = {}, {}, {}, {}
        self.wrong = FALSE                                  # the engine stops

    def value(self, q):
        x = self.now.get(q)
        if x is None:
            if q in self.f.given:
                name = self.f.given[q]
                x = self.free.get(name)
                if x is None:
                    x = self.free[name] = [self.net.free() for _ in range(name[2])] + [FALSE] * (16 - name[2])
            else:
                x = self.f.begin.get(q, [FALSE] * 16)
            self.now[q] = x
        return x

    def step(self, rows):
        """all the instructions of one cycle: they read what was there before it"""
        n, late = self.net, []
        for x in rows:
            c, op = x['core'], x['op']

            def r(field):
                return self.value((c, x[field]))
            carry, out = FALSE, None
            if op == 'NOP':
                continue
            if op == 'SET':
                out = word(x['v'])
            elif op in ('ADD', 'ADDC'):
                out, carry = n.plus(r('a'), r('b'), self.carry.get((c, x['c']), FALSE) if op == 'ADDC' else FALSE)
            elif op in ('SUB', 'SUBB'):                     # a + not b + 1, or + not borrow; the borrow is the inverse of the carry
                out, carry = n.plus(r('a'), [y ^ 1 for y in r('b')], self.carry.get((c, x['c']), FALSE) ^ 1 if op == 'SUBB' else TRUE)
                carry ^= 1
            elif op == 'GETC':
                out = [self.carry.get((c, x['a']), FALSE)] + [FALSE] * 15
            elif op in ('MUL', 'MULH'):
                out = n.times(r('a'), r('b'))[slice(0, 16) if op == 'MUL' else slice(16, 32)]
            elif op == 'AND' or op == 'OR' and self.broken == 'or':
                out = [n.both(*y) for y in zip(r('a'), r('b'))]
            elif op == 'OR':
                out = [n.any(*y) for y in zip(r('a'), r('b'))]
            elif op == 'XOR':
                out = [n.odd(*y) for y in zip(r('a'), r('b'))]
            elif op == 'SHL':
                out = ([FALSE] * x['k'] + r('a'))[:16]
            elif op == 'SHR':
                out = (r('a') + [FALSE] * 16)[x['k']:x['k'] + 16]
            elif op == 'SRA':
                out = (r('a') + r('a')[15:] * 16)[x['k']:x['k'] + 16]
            elif op == 'FSHR':
                out = (r('a') + r('b'))[x['k']:x['k'] + 16]
            elif op == 'SLICE':
                out = r('a')[x['lo']:x['lo'] + x['w']] + [FALSE] * (16 - x['w'])
            elif op == 'SEQ':
                out = [n.same(r('a'), r('b'))] + [FALSE] * 15
            elif op in ('SLTU', 'SLTS'):                    # a < b: a - b has a borrow; with sign, after turning the top bits
                a, b = list(r('a')), list(r('b'))
                if op == 'SLTS':
                    a[15] ^= 1
                    b[15] ^= 1
                out = [n.plus(a, [y ^ 1 for y in b], TRUE)[1] ^ 1] + [FALSE] * 15
            elif op == 'MUX':
                side = r('c')[0] ^ (self.broken == 'mux')
                out = [n.choose(side, *y) for y in zip(r('a'), r('b'))]
            elif op == 'LUT':
                table = self.f.tables[c][x['f']]
                out = []
                for bits in zip(r('a'), r('b'), r('c'), r('d')):
                    level = [table >> i & 1 for i in range(16)]
                    for y in bits:                          # a chooses between neighbours, then b, c, d
                        level = [n.choose(y, level[i + 1], level[i]) for i in range(0, len(level), 2)]
                    out.append(level[0])
            elif op in ('LLD', 'LST'):
                address, over = n.plus(r('a') + [FALSE], word(x['base'], 17), FALSE)
                assert over == FALSE
                size = word(self.f.W, 17)
                self.wrong = n.any(self.wrong, n.plus(address, [y ^ 1 for y in size], TRUE)[1])      # address >= W
                before = self.stores.setdefault(c, [])
                if op == 'LST':
                    late.append((None, c, (x['cycle'], address, r('c')[0], r('b'))))
                    continue
                key = c, tuple(address)
                if key not in self.reads:
                    self.reads[key] = [n.free() for _ in range(16)]
                out = self.reads[key]
                for cycle, where, on, data in before:
                    hit = n.same(where, address)
                    if x['cycle'] < cycle + self.f.L:       # still on its way: the engine refuses, even if it is off
                        self.wrong = n.any(self.wrong, hit)
                    hit = n.both(hit, on)
                    out = [n.choose(hit, *y) for y in zip(data, out)]
            elif op == 'SEND':
                out = r('a')
            elif op == 'XSEND':
                self.sent[self.f.where[c][0], x['slot']] = r('a')
                continue
            else:
                raise NotImplementedError(op)
            late.append(((x['to'], x['rd']), carry, out))
        for q, a, b in late:
            if q is None:
                self.stores[a].append(b)
            else:
                self.now[q], self.carry[q] = b, a


def useful(f, row, bad):
    """the instructions the answer can depend on: backwards from everything the fault may touch"""
    code, readers, last, needs, stores = f.code, {}, {}, [], {}
    i = 0
    fields = {'SET': '', 'NOP': '', 'GETC': 'a', 'SHL': 'a', 'SHR': 'a', 'SRA': 'a', 'SLICE': 'a', 'LLD': 'a', 'SEND': 'a', 'XSEND': 'a', 'ADDC': 'abc', 'SUBB': 'abc',
              'MUX': 'abc', 'LST': 'abc', 'LUT': 'abcd'}
    while i < len(code):
        j = i
        while j < len(code) and code[j]['cycle'] == code[i]['cycle']:
            x = code[j]
            from_ = {last[x['core'], x[y]] for y in fields.get(x['op'], 'ab') if (x['core'], x[y]) in last}
            if x['op'] == 'LLD':
                from_ |= set(stores.get(x['core'], ()))
            needs.append(from_)
            for y in from_:
                readers.setdefault(y, []).append(j)
            j += 1
        for k in range(i, j):
            x = code[k]
            if x['op'] == 'LST':
                stores.setdefault(x['core'], []).append(k)
            elif x['op'] not in ('NOP', 'XSEND'):
                last[x['to'], x['rd']] = k
        i = j
    touched, todo = {row}, [row]
    while todo:
        for y in readers.get(todo.pop(), ()):
            if y not in touched:
                touched.add(y)
                todo.append(y)
    keep, todo = set(), list(touched)
    while todo:
        y = todo.pop()
        if y not in keep:
            keep.add(y)
            todo += needs[y]
    return sorted(keep), touched, last


def judge(f, line, broken):
    label, row, *what = line.split()
    row = int(row)
    bad = dict(f.code[row])
    for x in what:
        field, to = x.split('=')
        bad[field] = to if field == 'op' else int(to)
    if bad == f.code[row]:
        raise ValueError(f'{line}: changes nothing')
    keep, touched, last = useful(f, row, bad)
    net, free, reads = Net(), {}, {}
    runs = [Run(f, net, free, reads, broken) for _ in range(2)]
    i = 0
    while i < len(keep):
        j = i
        while j < len(keep) and f.code[keep[j]]['cycle'] == f.code[keep[i]]['cycle']:
            j += 1
        runs[0].step([f.code[k] for k in keep[i:j]])
        runs[1].step([bad if k == row else f.code[k] for k in keep[i:j]])
        i = j
    a, b = runs
    tell = [b.wrong]
    for q in f.looked:
        if last.get(q) in touched:
            tell += [net.odd(x, y) for x, y in zip(a.now[q], b.now[q])]
    for q in a.sent.keys() | b.sent.keys():
        tell += [net.odd(x, y) for x, y in zip(a.sent[q], b.sent[q])]
    for c in a.stores:
        for (_t, wa, ona, da), (_t2, wb, onb, db) in zip(a.stores[c], b.stores[c], strict=True):
            tell += [net.odd(ona, onb), net.both(ona, net.any(net.same(wa, wb) ^ 1, net.same(da, db) ^ 1))]
    tell = sorted(set(tell) - {FALSE})
    size = f'net of {len(net.pair)}, {len(tell)} bits looked at'
    if not tell:
        return label, 'NO EFFECT', size + ', all equal piece by piece'
    # two reads of one core at the same address give the same word
    rules = []
    by_core = {}
    for (c, address), value in reads.items():
        by_core.setdefault(c, []).append((address, value))
    for x in by_core.values():
        for i, (p, v) in enumerate(x):
            for q, w in x[:i]:
                hit = net.same(p, q)
                if hit != FALSE:
                    rules += [(hit ^ 1, net.odd(y, z) ^ 1) for y, z in zip(v, w)]
    # the last word of an entry has nothing above the width of the memory; written out address by address, and left out (more answers "effect") if they are many
    for (c, address), value in reads.items():
        for base, entries, per, bits in f.memories.get(c, ()):
            if bits == 16 or entries > 512:
                continue
            for e in range(entries):
                hit = net.same(address, word(base + e * per + per - 1, 17))
                if hit != FALSE:
                    rules += [(hit ^ 1, y ^ 1) for y in value[bits:]]
    solver = Solver(name='cadical195')
    seen, todo = set(), [x >> 1 for x in tell] + [x >> 1 for y in rules for x in y] + [a.wrong >> 1]

    def lit(x):
        return -(x >> 1) - 1 if x & 1 else (x >> 1) + 1
    while todo:
        x = todo.pop()
        if x in seen:
            continue
        seen.add(x)
        if x == 0:
            solver.add_clause([-1])
        elif net.pair[x]:
            p, q = net.pair[x]
            solver.add_clause([-(x + 1), lit(p)])
            solver.add_clause([-(x + 1), lit(q)])
            solver.add_clause([x + 1, -lit(p), -lit(q)])
            todo += [p >> 1, q >> 1]
    for p, q in rules:
        solver.add_clause([lit(p), lit(q)])
    solver.add_clause([-lit(a.wrong)])                      # the good program does not stop
    solver.add_clause([lit(x) for x in tell])
    return label, 'EFFECT' if solver.solve() else 'NO EFFECT', size


def worker(f, line, broken, pipe):
    try:
        pipe.send(judge(f, line, broken))
    except Exception as e:                                  # said, never taken for an answer
        pipe.send((line.split()[0], 'UNKNOWN', f'{type(e).__name__}: {e}'))


def main():
    p = argparse.ArgumentParser()
    for n in ('program', 'faults', 'out'):
        p.add_argument(n)
    p.add_argument('--seconds', type=int, default=120)
    p.add_argument('--jobs', type=int, default=4)
    p.add_argument('--only', default='')
    p.add_argument('--break', dest='broken', default='', choices=('', 'or', 'mux'))
    a = p.parse_args()
    f = File(a.program)
    with open(a.faults, encoding='ascii') as h:
        lines = [x for x in h.read().split('\n') if x.strip() and (not a.only or x.split()[0] in a.only.split(','))]
    if not lines:
        raise SystemExit('no fault in the list')
    order, answers, running, ctx = [x.split()[0] for x in lines], {}, {}, mp.get_context('fork')
    while lines or running:
        while lines and len(running) < a.jobs:
            line = lines.pop(0)
            here, there = ctx.Pipe(False)
            job = ctx.Process(target=worker, args=(f, line, a.broken, there))
            job.start()
            there.close()
            running[line.split()[0]] = job, here, time.time()
        for label, (job, pipe, start) in list(running.items()):
            said = None
            if pipe.poll(0.02):
                try:
                    said = pipe.recv()
                except EOFError:
                    said = (label, 'UNKNOWN', 'the job died')
            elif time.time() - start > a.seconds:
                said = (label, 'UNKNOWN', 'out of time')
            if said:
                job.kill()
                job.join()
                del running[label]
                answers[label] = f'{said[0]} {said[1]}: {said[2]}; {time.time() - start:.0f} s'
    with open(a.out, 'w', encoding='ascii') as h:
        h.writelines(answers[x] + '\n' for x in order)


if __name__ == '__main__':
    main()
