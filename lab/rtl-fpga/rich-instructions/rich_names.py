"""The names of `lane-compiler/verify_program.py` when an instruction may have a field step: two programs that differ only in how they make their field steps have the same names.

So a program with steps is compared with the instructions of the front end, the ones before `rich.fused`: whatever `fused` did wrong is a wrong name, for every input and state.
A SLICE, a SHL, a SHR, an AND with ones in a row and a step of the word are all `step (lo, w, pos) of x`, two steps in a row are one, a MUX looks at `bit n of x`,
and a LUT is its function of the sources that count, in order of name."""
import functools

import rich_isa
from rich_isa import SOURCES, rich
from lane import verify_program

F, M16 = rich.F, 0xFFFF


@functools.lru_cache(None)
def function(table, ranks, n):
    """a LUT whose source i is the number ranks[i] of n different values -> (its truth table on those that count, which they are)"""
    out = [table >> sum((x >> q & 1) << i for i, q in enumerate(ranks)) & 1 for x in range(1 << n)]
    count = [q for q in range(n) if any(out[x] != out[x ^ 1 << q] for x in range(1 << n))]
    return sum(out[sum((x >> i & 1) << q for i, q in enumerate(count))] << x for x in range(1 << len(count))), tuple(count)


class Names(verify_program.Names):
    def __init__(self):
        super().__init__()
        self.steps, self.value = {}, {}                     # name -> (x, step); name -> constant

    def __call__(self, *key):
        n = super().__call__(*key)
        if key[0] == 'constant':
            self.value[n] = key[1]
        return n

    def step(self, x, f):
        if x in self.value:
            return self('constant', rich_isa.stepped(self.value[x], f))
        if x in self.steps:
            x, before = self.steps[x]
            f = F.then(before, f)
            if f is None:
                return self('constant', 0)
        if f == (0, 16, 0):
            return x
        n = self('step', f, x)
        self.steps[n] = x, f
        return n

    def bit(self, x, n):
        if x in self.steps:
            x, (lo, w, pos) = self.steps[x]
            if not pos <= n < pos + w:
                return self('constant', 0)
            n += lo - pos
        return self('constant', self.value[x] >> n & 1) if x in self.value else self('bit', n, x)

    def result(self, op, fields, operands, table, memory=None):
        x = list(operands)
        if 'fld' in fields:
            c, f = fields['fld']
            x[SOURCES.index(c)] = self.step(x[SOURCES.index(c)], f)
            fields = {k: v for k, v in fields.items() if k != 'fld'}
        if op == 'FLD' or op in ('SHR', 'SHL') and fields['k'] == 0:
            return x[0]
        if op == 'SLICE':
            return self.step(x[0], (fields['lo'], fields['w'], 0))
        if op == 'SHR':
            return self.step(x[0], (fields['k'], 16 - fields['k'], 0))
        if op == 'SHL':
            return self.step(x[0], (0, 16 - fields['k'], fields['k']))
        if op == 'AND':
            known = [self.value.get(q) for q in x]
            if None not in known:
                return self('constant', known[0] & known[1])
            for q, m in (x, known[1]), (x[::-1], known[0]):
                lo = m and (m & -m).bit_length() - 1
                if m and (m >> lo) & (m >> lo) + 1 == 0:
                    return self.step(q[0], (lo, (m >> lo).bit_length(), lo))
        if op == 'MUX':
            return self('MUX', x[0], x[1], self.bit(x[2], fields.get('bit', 0)))
        if op == 'LUT':
            t = table[fields['f']]
            if len(x) == 3 and not rich.d_is_free(t):       # the word has no source d, and the function wants it
                return self('no source d', len(self.number))
            order = sorted(set(x))
            t, count = function(t, tuple(map(order.index, x)), len(order))
            return self('LUT', t, *(order[q] for q in count))
        return super().result(op, fields, x, table, memory)


def install():
    verify_program.Names = Names
