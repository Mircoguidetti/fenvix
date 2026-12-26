"""A program of family.py played by one real FPGA and by the parties: they send what the program computes and check, word by word, what the real one sends.

What a drill sees is told by `Seen`, with one of the kinds of PIANO.md §2: silent, mute, stops, times."""
import board as B
from board import HOST, REG
from party import MASK, Broken, Party

U32 = 0xFFFFFFFF


class Seen(Exception):
    def __init__(self, kind, text):
        super().__init__(f'{kind}: {text}')
        self.kind, self.text = kind, text


class Play:
    def __init__(self, board, prog, j0=0, gap=20, mask=0, still=False):
        self.b, self.p, self.car, self.j0, self.gap, self.mask, self.still = board, prog, prog.car, j0, gap, mask, still
        self.real = board.real
        self.who = [p for p in (*range(prog.F), HOST) if p != self.real]
        self.party = {p: Party(board, p) for p in self.who}
        self.mine = [i for i, x in enumerate(prog.lots) if x['frm'] == self.real and x['to'] != self.real]
        self.theirs = [i for i, x in enumerate(prog.lots) if x['to'] == self.real and x['frm'] != self.real and not (still and x['type'] == 'ingresso')]
        self.by_number = {(prog.lots[i]['to'], prog.lots[i]['at_to']): i for i in self.mine}
        self.credit_of = {(prog.lots[i]['frm'], prog.lots[i]['at_from']): i for i in self.theirs}
        self.table = []                                                # what the program computes, as far as it has been asked for
        self.source = prog.values()
        self.quick_start()
        self.stray = 0                                                 # inputs of the old run, with other values, that the host has already sent when the run ends (it does not know when)
        self.strayed = {}
        self.keep_credits, self.late, self.answer_late = set(), set(), 0
        self.kept = {p: [] for p in self.who}
        self.checked = 0
        self.before_loop = None                                        # a drill that wants to do something at every loop
        self.max_ahead = None
        self.known = (0, 0)                                            # bits of the errors of machine and exchange that the drill has lit on purpose
        self.skip = set()                                              # lots of the real one that must not arrive

    def at(self, k):
        while len(self.table) <= k:
            self.table.append(next(self.source))
        return self.table[k]

    # ---------------------------------------------------------------- the board
    def image(self, run):
        """the loading of ISA §5.6, for a start from Vcycle j0"""
        out = []
        for a, d in self.car.scritture(self.real, 0):
            if a == REG(B.M_J):
                d = self.j0 & U32
            if a == REG(B.M_RUN):
                d = (run - 1) & 0xFFFF
            if not a >> 31 and a >> 18 & 3 == B.C4.SP_CTL and a & 0x3FFFF >= B.C4.CTL_CAS and self.j0 & 1:
                a ^= 1                                                  # the mailboxes of an odd Vcycle are the other copy
            out.append((a, d))
        if self.still:                                                 # nobody will send them: they are in both copies of the mailboxes
            nc = self.p.conf['NX'] * self.p.conf['NY']
            out += [(B.C4.a_core(q % nc, B.C4.SP_CTL, B.C4.CTL_CAS + 2 * self.p.input_post(self.real, q) + b), int(v)) for q, v in enumerate(self.p.input(self.real, 0)) for b in (0, 1)]
        return out

    def quick_start(self):
        """nothing has been done yet. The Vcycles are counted from here, whatever the number of the first one (j0) and however many runs they are divided into"""
        self.flying = {i: 0 for i in self.theirs}                      # copies sent to the real one and not given back
        self.next, self.arrived = {i: 0 for i in self.theirs}, {i: 0 for i in self.mine}
        self.runs, self.end = [], 0                                    # [(first Vcycle, run number)]; the Vcycles asked for so far

    def load(self, run):
        self.b.load(self.image(run))
        self.quick_start()

    def start(self, run, vcycles, write=True, ask=None):
        """a run of `vcycles` more; the machine goes on from where it is. ask: what the host asks for, when a stop word comes first"""
        self.plan(run, vcycles)
        if write:
            for r, v in ((B.M_N, ask or vcycles), (B.M_MASK, self.mask), (B.M_STILL, int(self.still))):
                self.b.put(REG(r), v)
            self.done_before = self.b.get(REG(B.M_DONE)) - (self.end - vcycles)
            self.b.put(REG(B.M_START), run & 0xFFFF)

    def plan(self, run, vcycles):
        self.runs.append((self.end, run & 0xFFFF))
        self.end += vcycles

    def run_of(self, k):
        return next(run for first, run in reversed(self.runs) if first <= k)

    # ---------------------------------------------------------------- what the others do
    def errors(self):
        e, x = self.b.get(REG(B.M_ERR)) & ~self.known[0], self.b.reg(B.ERRORS) & ~self.known[1]
        return f'machine errors {e:#x}, exchange errors {x:#x}' if e or x else ''

    def wrong(self, text):
        lit = self.errors()
        raise Seen('stops', f'{text} ({lit})') if lit else Seen('silent', text)

    def whole(self, p):
        """Vcycles of which p has every lot of the real one"""
        n = [self.arrived[i] for i in self.mine if self.p.lots[i]['to'] == p and i not in self.skip]
        return min(n) if n else self.end

    def may_send(self, i):
        o, k = self.p.lots[i], self.next[i]
        if k >= self.end or self.flying[i] >= self.p.Q or i in self.late:
            return False
        if self.max_ahead is not None and k > self.max_ahead():
            return False
        if o['frm'] == HOST:
            return True
        stops = [self.arrived[z] for z in self.mine if self.p.lots[z]['to'] == o['frm'] and self.p.lots[z]['type'] == 'fermata']
        return self.whole(o['frm']) + 1 >= k and all(s >= k for s in stops)

    def give(self, p, number):
        (self.kept[p] if p in self.keep_credits else self.party[p].owed).append(number)

    def release(self):
        self.keep_credits = set()
        for p in self.who:
            self.party[p].owed.extend(self.kept[p])
            self.kept[p] = []

    def arrives(self, p, m):
        i = self.by_number.get((p, m.lot))
        if m.lines == 0:
            return
        if i is None or i in self.skip:
            self.wrong(f'{p} got lot number {m.lot}, not one of its own')
        k, want = self.arrived[i], self.p.lots[i]
        if k >= self.end:
            self.wrong(f'lot {i} for {p}: one Vcycle more than {self.end}')
        if m.run != self.run_of(k):
            self.wrong(f'lot {i} for {p}: run {m.run} instead of {self.run_of(k)}')
        if m.k != (self.j0 + k) & U32:
            self.wrong(f'lot {i} for {p}: Vcycle {m.k} instead of {(self.j0 + k) & U32}')
        if m.lines != self.p.lines[i]:
            self.wrong(f'lot {i} for {p}: {m.lines} lines')
        words = self.p.lot_words(i, k, *self.at(k))
        got = m.data[:want['entries']]
        if (got != words).any():
            q = int((got != words).argmax())
            self.wrong(f'lot {i} ({want["type"]}) for {p}, Vcycle {k}, word {q}: {int(got[q])} instead of {int(words[q])}')
        self.arrived[i] += 1
        self.checked += len(words)
        waiting = sum(x == want['at_from'] for x in self.kept[p]) + sum(x == want['at_from'] for x in self.party[p].owed)
        if waiting >= self.p.Q:
            raise Seen('stops', f'lot {i} for {p}, Vcycle {k}: {waiting + 1} copies without a credit, {self.p.Q} allowed: who receives them lights error 7')
        self.give(p, want['at_from'])

    def loop(self):
        """one turn of everybody. How much has moved"""
        moved = 0
        if self.before_loop:
            self.before_loop()
        for p in self.who:
            x = self.party[p]
            try:
                for m in x.read():
                    moved += 1
                    self.arrives(p, m)
            except Broken as e:
                raise Seen('stops', str(e))
            while x.got:
                n = x.got.popleft()
                i = self.credit_of.get((p, n))
                if i is None or not self.flying[i]:
                    self.wrong(f'{p} got a credit for its lot {n} that nobody owed')
                self.flying[i] -= 1
                moved += 1
        for i in self.theirs:
            while self.may_send(i):
                o, k = self.p.lots[i], self.next[i]
                if not self.party[o['frm']].send(o['at_to'], self.run_of(k), (self.j0 + k) & U32, self.p.lot_words(i, k, *self.at(k))):
                    break
                self.next[i] += 1
                self.flying[i] += 1
                moved += 1
        for i in self.theirs if self.stray else ():
            o, n = self.p.lots[i], self.strayed.get((i, self.end), 0)
            if o['type'] == 'ingresso' and self.next[i] == self.end and n < self.stray and self.flying[i] < self.p.Q:
                self.party[HOST].send(o['at_to'], self.runs[-1][1], (self.j0 + self.end + n) & U32, self.p.lot_words(i, self.end + n, None, 0) ^ 0x2AAA)
                self.strayed[i, self.end] = n + 1
                self.flying[i] += 1
                moved += 1
        for p in self.who:
            self.party[p].flush()
        self.b.wait(self.b_gap())
        return moved

    def b_gap(self):
        return self.gap

    def over(self):
        return all(n == self.end for n in (*self.next.values(), *(n for i, n in self.arrived.items() if i not in self.skip))) and not any(self.flying.values()) and not any(x.owed for x in self.party.values())

    def play(self, patience=60000, until=None):
        """until the end of the run (or `until()`): every lot out and right, every credit back"""
        last = self.b.cycle
        while not (until() if until else self.over()):
            if self.loop():
                last = self.b.cycle
            elif self.b.cycle - last > patience:
                raise Seen('stops', f'nothing moves: {self.waiting()}{" (" + self.errors() + ")" if self.errors() else ""}')

    def waiting(self):
        missing = [f'{self.end - n} copies of lot {i} for {self.p.lots[i]["to"]}' for i, n in self.arrived.items() if n < self.end and i not in self.skip][:3]
        credits = [f'{n} credits of lot {i}' for i, n in self.flying.items() if n][:3]
        return ', '.join(missing + credits) or 'something is not over'

    def finish(self, state=True, errors_too=False):
        """after the last lot: the machine stops where it must, without errors, with the registers of the program"""
        for _ in range(4000):
            if self.b.get(REG(B.M_STATE)) == 0:
                break
            self.b.wait(20)
        else:
            raise Seen('stops', 'the machine does not stop')
        if self.errors() and not errors_too:
            raise Seen('stops', self.errors())
        done = (self.b.get(REG(B.M_DONE)) - self.done_before) & U32
        if done != self.end:
            raise Seen('silent', f'{done} Vcycles instead of {self.end}')
        j = self.b.get(REG(B.M_J))
        if j != (self.j0 + self.end) & U32:
            raise Seen('silent', f'stopped at Vcycle {j}')
        if state:
            self.state()

    def state(self):
        x, _ = self.at(self.end - 1)
        nc = self.p.conf['NX'] * self.p.conf['NY']
        a = [B.C4.a_core(q % nc, B.C4.SP_REG, 20 + q // nc) for q in range(self.p.words)]
        for q, (got, want) in enumerate(zip(self.b.dump(a), x[self.real])):
            if got & 0xFFFF != int(want):
                self.wrong(f'at the end x[{q}] is {got & 0xFFFF} instead of {int(want)}')
        for c, got in enumerate(self.b.dump([B.C4.a_core(c, B.C4.SP_REG, 11) for c in range(nc)])):
            if f'n{self.real}_{c}' in self.p.doc['registri'] and got & 0xFFFF != self.end & 0xFFFF:
                self.wrong(f'core {c} has counted {got} Vcycles instead of {self.end}')

        for (f, c), what in self.p.at_the_end.items():
            if f == self.real:
                got = self.b.dump([B.C4.a_core(c, B.C4.SP_REG, 15)])[0] & 0xFFFF
                before = self.at(self.end - 2)[0] if self.end > 1 else {g: self.p.first(g) for g in range(self.p.F)}
                want = int(self.p.input(f, self.end - 1)[1] if what == 'input' else before[what][0])
                if got != want:
                    self.wrong(f'the last read of core {c} is {got} instead of {want}')

    def round(self, run, vcycles, load=True, **k):
        if load:
            self.load(run)
        self.start(run, vcycles)
        self.play(**k)
        self.finish()


__all__ = ['Play', 'Seen', 'MASK']
