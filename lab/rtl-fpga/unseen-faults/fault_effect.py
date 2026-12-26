"""First way: does a changed instruction of the compiled chip change anything in one cycle, from ANY state? With z3, over 16-bit words.

Usage: python fault_effect.py PROGRAM.fnxm FAULTS OUT [--seconds S] [--jobs J] [--only LABEL,...] [--break RULE]      (z3-solver 5.5.0)
  FAULTS: the list of pick_faults.py. OUT.txt: one line per fault, "LABEL VERDICT: ...". OUT.states: the states found, for hard_states --load
  and witness_states.py, each after a line "# LABEL zero" (memories at zero) or "# LABEL full".
It started as a copy of lavori-lanciabili/faults_probe.py. The good and the faulty program are followed for one cycle as formulas; registers, inputs
and memories may have any value (words above the width are zero, copies equal to their register).
Compared: every register and copy, every output, every value sent to another FPGA, address, data and enable of every memory write. New here:
the engine stops if an address is outside the memory of the core, or if a word is read while a write to it is on its way: when the faulty program does
that the fault has an effect.
  NO EFFECT   proved, with any memories: no state and no input makes any of them differ
  EFFECT      a state that shows it exists. NOT said here: whether the chip can reach that state from the reset
  UNKNOWN     the solver ran out of time, or a case not followed here
--break RULE puts an error in the formulas on purpose, for test_solvers.sh: or (OR read as AND), mux (sides exchanged)
"""
import argparse
import multiprocessing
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
        self.inputs = set()
        for _ in range(self.n()):
            name, w, words = self.word(), self.n(), self.n()
            self.inputs.add(name)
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
        self.memory = {}                            # core -> (name, width, entries, words per entry, base)
        for _ in range(self.n()):
            name, core, *rest = self.word(), *[self.n() for _ in range(5)]
            if core < 0:                            # ISA.md, section 6: `pezzi`
                raise NotFollowed('a memory in many cores, not handled here')
            self.memory.setdefault(core, []).append((name, *rest))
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


def changed(p, line):
    """a fault of the list: label, number of the instruction, the instruction as it becomes"""
    label, row, *what = line.split()
    x = list(p.e[int(row)])
    for w in what:
        field, to = w.split('=')
        if field == 'op':
            x[2] = p.ops.index(to)
        else:
            x[{'a': 4, 'b': 5, 'f': 12}[field]] = int(to)
    if x == p.e[int(row)]:
        sys.exit(f'{line}: changes nothing')
    return label, int(row), x


def judge(p, wired, fault, seconds, zero_memory, broken=''):
    """verdict, text, state found"""
    label, k, bad_row = fault
    source, before, last = wired
    reached = {k}
    for i in range(k + 1, len(p.e)):                        # what the fault can reach, in program order
        if any(j in reached for _c, _q, j in source[i]) or any(j in reached for j in before[i]):
            reached.add(i)
    ends = [i for i in reached if p.ops[p.e[i][2]] in ('LST', 'XSEND')] + [last[s] for s in set(p.sink) if last.get(s) in reached]
    ends = sorted(set(ends))
    # writes that a changed read, or that a changed write, may meet on their way: the engine stops, whatever the enable
    near = {}
    memory_rows = [i for i in range(len(p.e)) if p.ops[p.e[i][2]] in ('LLD', 'LST') and p.e[i][1] in {p.e[j][1] for j in reached}]
    for i in memory_rows:
        if p.ops[p.e[i][2]] == 'LLD':
            near[i] = [j for j in memory_rows if p.ops[p.e[j][2]] == 'LST' and p.e[j][1] == p.e[i][1] and p.e[j][0] < p.e[i][0] < p.e[j][0] + p.L
                       and (i in reached or j in reached)]
    need, todo = set(), [k, *ends] + [i for i in reached if p.ops[p.e[i][2]] in ('LLD', 'LST')] + [j for i, x in near.items() if x for j in (i, *x)]
    while todo:                                             # everything those depend on
        i = todo.pop()
        if i not in need:
            need.add(i)
            todo += [j for _c, _q, j in source[i] if j is not None] + list(before[i])
    zero, one = z3.BitVecVal(0, 16), z3.BitVecVal(1, 16)
    asked = []                                              # (core, address) of the reads of memories as they are before the cycle

    def start_value(place, carry):
        if place in p.symbol:
            name, j, bits = p.symbol[place]
            v = z3.BitVec(f'{name}.{j}', bits)
            return zero if carry else v if bits == 16 else z3.ZeroExt(16 - bits, v)
        if place in p.constant:
            return zero if carry else z3.BitVecVal(p.constant[place], 16)
        if place not in last:                               # nobody ever writes it: the zero of that core
            return zero
        raise NotFollowed(f'core {place[0]} reads register {place[1]} before anyone writes it')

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
            return v[0] & v[1] if op == 'AND' or broken == 'or' else v[0] | v[1] if op == 'OR' else v[0] ^ v[1], zero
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
            return z3.If(z3.Extract(0, 0, v[2]) == (0 if broken == 'mux' else 1), v[0], v[1]), zero
        if op == 'LUT':
            t, out = p.table[core][x[12]], zero
            for n in range(16):
                if t >> n & 1:
                    out = out | ((v[0] if n & 1 else ~v[0]) & (v[1] if n & 2 else ~v[1]) & (v[2] if n & 4 else ~v[2]) & (v[3] if n & 8 else ~v[3]))
            return out, zero
        if op == 'LLD':
            address = wide[0] + x[13]
            return z3.Select(memory(core, before[i]), z3.Extract(15, 0, address)), zero, address
        if op == 'LST':
            return (z3.Extract(0, 0, v[2]), z3.Extract(15, 0, wide[0] + x[13]), v[1]), None, wide[0] + x[13]
        if op in ('SEND', 'XSEND'):
            return v[0], zero
        raise NotFollowed(f'{op} is not followed here')

    good, bad = {}, {}

    def machine(table, i, x):
        def get(c, place, j):
            return start_value(place, c.isupper()) if j is None else table[j][c.isupper()]

        def memory(core, stores):
            m = z3.K(z3.BitVecSort(16), z3.BitVecVal(0, 16)) if zero_memory else z3.Array(f'M{core}', z3.BitVecSort(16), z3.BitVecSort(16))
            for j in stores:
                (enable, address, data), *_ = table[j]
                m = z3.If(enable == 1, z3.Store(m, address, data), m)
            return m
        return step(i, x, get, memory)
    try:
        for i in sorted(need):
            good[i] = machine(good, i, p.e[i])
            bad[i] = machine(bad, i, bad_row if i == k else p.e[i]) if i in reached else good[i]
            if p.ops[p.e[i][2]] == 'LLD':
                asked += [(p.e[i][1], y[2]) for y in (good[i], bad[i])]
    except NotFollowed as e:
        return 'UNKNOWN', str(e), None
    differ = []
    for i in ends:
        x, y = good[i][0], bad[i][0]
        if isinstance(x, tuple):
            differ.append(z3.Or(x[0] != y[0], z3.And(x[0] == 1, z3.Or(x[1] != y[1], x[2] != y[2]))))
        else:
            differ.append(x != y)
    outside = [z3.UGE(bad[i][2], p.W) for i in reached if p.ops[p.e[i][2]] in ('LLD', 'LST')]
    meet = [bad[i][2] == bad[j][2] for i, x in near.items() for j in x]
    x = p.e[k]
    text = f'{p.ops[x[2]]} to {p.ops[bad_row[2]]}, reaches {len(reached)} instructions and {len(ends)} results, formulas over {len(need)}'
    if not zero_memory and p.ops[bad_row[2]] not in ('LLD', 'LST', 'XSEND'):      # a short question first: can the changed instruction give another value?
        first = z3.SolverFor('QF_ABV')
        first.set('timeout', max(1, seconds // 4) * 1000)
        first.add(z3.Or(good[k][0] != bad[k][0], good[k][1] != bad[k][1]))
        if first.check() == z3.unsat:
            return 'NO EFFECT', text + '; the instruction always gives the same value', None
    solver = z3.SolverFor('QF_ABV')
    solver.set('timeout', seconds * 1000)
    # the good program never stops: a state in which it does would not count (true for every state of a right program)
    solver.add([z3.ULT(good[i][2], p.W) for i in reached if p.ops[p.e[i][2]] in ('LLD', 'LST')] + [good[i][2] != good[j][2] for i, x in near.items() for j in x])
    solver.add(z3.Or(differ + outside + meet))
    if not zero_memory:                                     # an entry of a memory has nothing above its width
        for core, address in asked:
            word = z3.Select(z3.Array(f'M{core}', z3.BitVecSort(16), z3.BitVecSort(16)), z3.Extract(15, 0, address))
            for _name, w, entries, per, base in p.memory.get(core, ()):
                top = w - 16 * (per - 1)
                if top < 16:
                    away = address - base
                    last_word = z3.URem(away, z3.BitVecVal(per, 17)) == per - 1 if per > 1 else z3.BoolVal(True)
                    solver.add(z3.Implies(z3.And(z3.UGE(address, base), z3.ULT(address, base + entries * per), last_word), z3.LShR(word, top) == 0))
    said = str(solver.check())
    if said != 'sat':
        return {'unsat': 'NO EFFECT'}.get(said, 'UNKNOWN'), text, None
    model = solver.model()
    regs, mems = {}, {}
    for d in model.decls():
        if z3.is_bv_sort(d.range()) and d.arity() == 0 and '.' in d.name():      # NAME.j; the memories are the others
            name, j = d.name().rsplit('.', 1)
            regs[name] = regs.get(name, 0) | model[d].as_long() << 16 * int(j)
    if not zero_memory:
        for core, address in asked:
            at = model.eval(address, model_completion=True).as_long()
            word = model.eval(z3.Select(z3.Array(f'M{core}', z3.BitVecSort(16), z3.BitVecSort(16)), z3.BitVecVal(at & 0xffff, 16)), model_completion=True).as_long()
            for name, w, entries, per, base in p.memory.get(core, ()):
                if base <= at < base + entries * per and word:
                    key = name, (at - base) // per
                    mems[key] = mems.get(key, 0) & ~(0xffff << 16 * ((at - base) % per)) | word << 16 * ((at - base) % per)
    inputs = p.inputs
    lines = ['state']
    lines += [f'{"in" if n in inputs else "reg"} {bytes.fromhex(n).decode()} {v:x}' for n, v in sorted(regs.items()) if v]
    lines += [f'mem {bytes.fromhex(n).decode()} {i} {v:x}' for (n, i), v in sorted(mems.items()) if v]
    return 'EFFECT', text, lines


class NotFollowed(Exception):
    pass


def one(a):
    line, seconds, broken = a
    start = time.time()
    fault = changed(P, line)
    verdict, text, state = judge(P, WIRED, fault, seconds, False, broken)
    kind = 'full'
    if verdict == 'EFFECT':                                 # better a state that run_states can load too
        v, _t, s = judge(P, WIRED, fault, seconds, True, broken)
        if v == 'EFFECT':
            kind, state = 'zero', s
        text += {'EFFECT': '', 'NO EFFECT': '; none with the memories at zero', 'UNKNOWN': '; not known with the memories at zero'}[v]
    return fault[0], verdict, f'{text}; {time.time() - start:.0f} s', kind, state


def main():
    global P, WIRED
    a = argparse.ArgumentParser()
    for n in ('program', 'faults', 'out'):
        a.add_argument(n)
    a.add_argument('--seconds', type=int, default=120)
    a.add_argument('--jobs', type=int, default=4)
    a.add_argument('--only', default='')
    a.add_argument('--break', dest='broken', default='', choices=('', 'or', 'mux'))
    a = a.parse_args()
    P = Program(a.program)
    WIRED = wire(P)
    with open(a.faults, encoding='ascii') as h:
        lines = [x for x in h.read().split('\n') if x.strip()]
    if a.only:
        lines = [x for x in lines if x.split()[0] in a.only.split(',')]
    if not lines:
        sys.exit('no fault in the list')
    with open(a.out + '.txt', 'w', encoding='ascii') as t, open(a.out + '.states', 'w', encoding='ascii') as s, \
            multiprocessing.get_context('fork').Pool(a.jobs, maxtasksperchild=8) as pool:
        for label, verdict, text, kind, state in pool.imap(one, [(x, a.seconds, a.broken) for x in lines]):
            print(f'{label} {verdict}: {text}', file=t, flush=True)
            if state:
                print(f'# {label} {kind}', *state, sep='\n', file=s, flush=True)


if __name__ == '__main__':
    main()
