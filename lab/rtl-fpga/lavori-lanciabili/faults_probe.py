"""Feasibility trial: does a changed instruction of the compiled 3x3 have any effect in one cycle of the chip, from ANY state?

Usage: python faults_probe.py GOOD.fnxm FAULTY.fnxm [--seconds S] [--zero]      (z3-solver 5.5.0; the job of CONTROLLO-25-12-lr10-97-core.md redoes it in full)
The good and the faulty program are followed for one cycle as formulas over 16-bit words: registers, inputs and memories may have any value (words
above the width are zero, copies equal to their register). Only the instructions the fault can reach are followed twice.
Compared: every register and copy, every output, every value sent to another FPGA, and address, data and enable of every memory write.
  NO EFFECT   proved: no state and no input makes any of them differ. The fault changes nothing in the chip.
  EFFECT      a state that shows it exists. NOT said here: whether the chip can reach that state from the reset.
  UNKNOWN     the solver ran out of time, or a case this trial does not follow.
"""
import argparse
import sys
import time

import z3

NAMES = 'NOP SET ADD ADDC SUB SUBB GETC MUL MULH AND OR XOR SHL SHR SRA FSHR SLICE SEQ SLTU SLTS MUX LUT LLD LST SEND XSEND'.split()
READS = {'NOP': '', 'SET': '', 'ADD': 'ab', 'ADDC': 'abC', 'SUB': 'ab', 'SUBB': 'abC', 'GETC': 'A', 'SHL': 'a', 'SHR': 'a', 'SRA': 'a', 'SLICE': 'a',
         'MUX': 'abc', 'LUT': 'abcd', 'LLD': 'a', 'LST': 'abc', 'SEND': 'a', 'XSEND': 'a'}      # capital: the carry of that operand


class Program:
    def __init__(self, path):
        rows = open(path, encoding='ascii').read().split()
        self.i, self.t = 0, rows
        assert self.word() == 'FNXM' and self.n() == 2 and self.word() == 'P'
        self.F, self.NX, self.NY, self.R, self.W, self.P, self.L, self.vcpl, self.Rn = (self.n() for _ in range(9))
        assert self.word() == 'OPS'
        self.ops = [self.word() for _ in range(self.n())]
        assert self.word() == 'CORE'
        self.fc, self.table, self.init = [], [], []
        for _ in range(self.n()):
            self.fc.append((self.n(), self.n()))
            self.table.append([self.n() for _ in range(32)])
            self.init.append([(self.n(), self.n()) for _ in range(self.n())])
        assert self.word() == 'E'
        self.e = [[self.n() for _ in range(16)] + [self.word()] for _ in range(self.n())]      # cycle core op rd a b c d k lo w v f base dest slot, text

        def places(n):
            return [(self.n(), self.n()) for _ in range(n)]
        self.symbol, self.sink = {}, []             # place -> (name, word, bits) before the cycle; places looked at after it
        assert self.word() == 'IN'
        for _ in range(self.n()):
            name, w, words = self.word(), self.n(), self.n()
            for j in range(words):
                for q in places(self.n()):
                    self.symbol[q] = (name, j, min(16, w - 16 * j))
        for tag in ('REG', 'OUT'):
            assert self.word() == tag
            for _ in range(self.n()):
                name, w, words, copies = self.word(), self.n(), self.n(), self.n()
                for _ in range(1 + copies):
                    for j, q in enumerate(places(words)):
                        self.sink.append(q)
                        if tag == 'REG':
                            self.symbol[q] = (name, j, min(16, w - 16 * j))
        assert self.word() == 'MEM'
        for _ in range(self.n()):
            _name, core, *_rest = self.word(), *[self.n() for _ in range(5)]
            if core < 0:                            # ISA.md, section 6: `pezzi`
                raise ValueError('a memory in many cores, not handled here')
        assert self.word() == 'SCAMBI'
        for _ in range(self.n()):
            self.n(), self.n(), places(self.n())
        assert self.word() == 'FINE'
        self.constant = {(c, r): v for c, x in enumerate(self.init) for r, v in x}
        self.index = {x: i for i, x in enumerate(self.fc)}

    def word(self):
        self.i += 1
        return self.t[self.i - 1]

    def n(self):
        return int(self.word())


def wire(p):
    """per instruction: which earlier instruction wrote each operand (None: the value before the cycle), and who wrote every place last"""
    last, stores, source, store_order = {}, {}, [], []
    i = 0
    while i < len(p.e):
        now, late = p.e[i][0], []
        while i < len(p.e) and p.e[i][0] == now:            # SENDs become visible when all the cores have done this cycle
            x = p.e[i]
            op, core = p.ops[x[2]], x[1]
            field = dict(zip('abcd', x[4:8]))
            source.append([(c, (core, field[c.lower()]), last.get((core, field[c.lower()]))) for c in READS.get(op, 'ab')])
            store_order.append(list(stores.get(core, ())) if op == 'LLD' else ())
            if op == 'SEND':
                late.append(((p.index[p.fc[core][0], x[14]], x[3]), i))
            elif op == 'LST':
                late.append((core, i))
            elif op not in ('XSEND', 'NOP'):
                last[core, x[3]] = i
            i += 1
        for place, j in late:
            if isinstance(place, tuple):
                last[place] = j
            else:
                stores.setdefault(place, []).append(j)
    return source, store_order, last


def main():
    a = argparse.ArgumentParser()
    a.add_argument('good')
    a.add_argument('faulty')
    a.add_argument('--seconds', type=int, default=300)
    a.add_argument('--zero', action='store_true', help='memories at zero, as run_states.cpp starts them')
    a = a.parse_args()
    start = time.time()
    p, q = Program(a.good), Program(a.faulty)
    changed = [i for i, (x, y) in enumerate(zip(p.e, q.e)) if x != y]
    if len(p.e) != len(q.e) or len(changed) != 1:
        sys.exit(f'UNKNOWN: {len(changed)} instructions changed, not one')
    k = changed[0]
    source, before, last = wire(p)
    reached = {k}
    for i in range(k + 1, len(p.e)):                        # what the fault can reach, in program order
        if any(j in reached for _c, _q, j in source[i]) or any(j in reached for j in before[i]):
            reached.add(i)
    ends = [i for i in reached if p.ops[p.e[i][2]] in ('LST', 'XSEND')] + [last[s] for s in set(p.sink) if last.get(s) in reached]
    ends = sorted(set(ends))
    need, todo = set(), list(ends)                          # everything those depend on
    while todo:
        i = todo.pop()
        if i not in need:
            need.add(i)
            todo += [j for _c, _q, j in source[i] if j is not None] + list(before[i])
    zero, one = z3.BitVecVal(0, 16), z3.BitVecVal(1, 16)

    def start_value(place, carry):
        if place in p.symbol:
            name, j, bits = p.symbol[place]
            v = z3.BitVec(f'{name}.{j}', bits)
            return zero if carry else v if bits == 16 else z3.ZeroExt(16 - bits, v)
        if place in p.constant:
            return zero if carry else z3.BitVecVal(p.constant[place], 16)
        if place not in last:                               # nobody ever writes it: the zero of that core
            return zero
        raise SystemExit(f'UNKNOWN: core {place[0]} reads register {place[1]} before anyone writes it')

    def step(i, x, get, memory):
        """value and carry of instruction x (row i); for LST and XSEND the values compared"""
        op, core = p.ops[x[2]], x[1]
        v = [get(c, place, j) for c, place, j in source[i]]
        # the operands may have been exchanged by the fault: read them again by name
        if x is not p.e[i]:
            here = dict(zip('abcd', p.e[i][4:8]))
            known = {r: value for (c, (_core, r), _j), value in zip(source[i], v) if c.islower()}
            wanted = dict(zip('abcd', x[4:8]))
            assert set(wanted.values()) <= set(here.values())
            v = [known[wanted[c]] if c.islower() else value for (c, _p, _j), value in zip(source[i], v)]
        wide = [z3.ZeroExt(1, y) for y in v]
        if op == 'SET':
            return z3.BitVecVal(x[11], 16), zero
        if op in ('ADD', 'ADDC'):
            s = wide[0] + wide[1] + (wide[2] if op == 'ADDC' else 0)
            return z3.Extract(15, 0, s), z3.ZeroExt(15, z3.Extract(16, 16, s))
        if op in ('SUB', 'SUBB'):
            s = wide[0] - wide[1] - (wide[2] if op == 'SUBB' else 0)
            return z3.Extract(15, 0, s), z3.ZeroExt(15, z3.Extract(16, 16, s))
        if op == 'GETC':
            return v[0], zero
        if op in ('MUL', 'MULH'):
            s = z3.ZeroExt(16, v[0]) * z3.ZeroExt(16, v[1])
            return z3.Extract(15, 0, s) if op == 'MUL' else z3.Extract(31, 16, s), zero
        if op in ('AND', 'OR', 'XOR'):
            return v[0] & v[1] if op == 'AND' else v[0] | v[1] if op == 'OR' else v[0] ^ v[1], zero
        if op in ('SHL', 'SHR', 'SRA'):
            n = x[8]
            s = z3.SignExt(16, v[0]) if op == 'SRA' else z3.ZeroExt(16, v[0])
            return z3.Extract(15, 0, s << n if op == 'SHL' else s >> n if op == 'SRA' else z3.LShR(s, n)), zero
        if op == 'FSHR':
            return z3.Extract(15, 0, z3.LShR(z3.Concat(v[1], v[0]), x[8])), zero
        if op == 'SLICE':
            return z3.LShR(v[0], x[9]) & ((1 << x[10]) - 1), zero
        if op in ('SEQ', 'SLTU', 'SLTS'):
            return z3.If(v[0] == v[1] if op == 'SEQ' else z3.ULT(v[0], v[1]) if op == 'SLTU' else v[0] < v[1], one, zero), zero
        if op == 'MUX':
            return z3.If(z3.Extract(0, 0, v[2]) == 1, v[0], v[1]), zero
        if op == 'LUT':
            t, out = p.table[core][x[12]], zero
            for n in range(16):
                if t >> n & 1:
                    out = out | ((v[0] if n & 1 else ~v[0]) & (v[1] if n & 2 else ~v[1]) & (v[2] if n & 4 else ~v[2]) & (v[3] if n & 8 else ~v[3]))
            return out, zero
        if op == 'LLD':
            return z3.Select(memory(core, before[i]), v[0] + x[13]), zero
        if op == 'LST':
            return (z3.Extract(0, 0, v[2]), v[0] + x[13], v[1]), None
        if op in ('SEND', 'XSEND'):
            return v[0], zero
        raise SystemExit(f'UNKNOWN: {op} is not followed here')

    good, bad = {}, {}

    def machine(table, i, x):
        def get(c, place, j):
            return start_value(place, c.isupper()) if j is None else table[j][c.isupper()]

        def memory(core, stores):
            m = z3.K(z3.BitVecSort(16), z3.BitVecVal(0, 16)) if a.zero else z3.Array(f'M{core}', z3.BitVecSort(16), z3.BitVecSort(16))
            for j in stores:
                (enable, address, data), _ = table[j]
                m = z3.If(enable == 1, z3.Store(m, address, data), m)
            return m
        return step(i, x, get, memory)
    for i in sorted(need):
        good[i] = machine(good, i, p.e[i])
        bad[i] = machine(bad, i, q.e[i]) if i in reached else good[i]
    differ = []
    for i in ends:
        x, y = good[i][0], bad[i][0]
        if isinstance(x, tuple):
            differ.append(z3.Or(x[0] != y[0], z3.And(x[0] == 1, z3.Or(x[1] != y[1], x[2] != y[2]))))
        else:
            differ.append(x != y)
    solver = z3.SolverFor('QF_ABV')
    solver.set('timeout', a.seconds * 1000)
    solver.add(z3.Or(differ))
    said = solver.check()
    verdict = {'unsat': 'NO EFFECT', 'sat': 'EFFECT'}.get(str(said), 'UNKNOWN')
    x, y = p.e[k], q.e[k]
    print(f'{verdict}: {p.ops[x[2]]} to {p.ops[y[2]]}, reaches {len(reached)} instructions and {len(ends)} results, formulas over {len(need)}; {time.time() - start:.0f} s')


main()
