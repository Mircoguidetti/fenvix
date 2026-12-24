"""Check of a finished program, written apart from the compiler. It reads only the document and the instruction words, follows the NAME of
every value cycle by cycle (one number per expression: instruction, constants, names of the operands) and compares the end of the Vcycle with
the FNX-W of the chip. It never looks at data: what it accepts is right for every input and every state, as long as the contract checks of
`modello_v5` accept the program too (`compile_lane.check` asks both). Ports, banks, links and the format of the words are looked at only there.

If one Vcycle turns the names of the old state into the names of the next state, and the first state is right, then all Vcycles are right.
The rules it looks at are those of `compilatore-v4/controlla4.py` (which reads only ISA v2), plus the lane, the cassettes and the batches.

    errors, counts = check(doc, words, data, W, every)      # errors: {what: [where, ...]}, empty when the program is right; memories only in
                                                            # one core out of `every`
"""
import collections

import controlla4
import paths

SUMS = {'ADD', 'ADDC', 'SUB', 'SUBB'}
CARRY = {'ADDC': 'c', 'SUBB': 'c', 'GETC': 'a'}
OPERANDS = ('a', 'b', 'c', 'd')
NOT_IN_NAME = {'rd', 'mem', 'nome', 'base', 'i', 'u', *OPERANDS}
SHOWN = 6                               # places written for each kind of error


class Names:
    """the same number for the same expression"""

    def __init__(self):
        self.number = {}

    def __call__(self, *key):
        return self.number.setdefault(key, len(self.number))

    def result(self, op, fields, operands, table, memory=None):
        """name of what an instruction computes. A copy has the name of the original; a LUT is known by its truth table, not by its number"""
        if op == 'SET':
            return self('constant', fields['v'])
        if op == 'OR' and operands[0] == operands[1]:
            return operands[0]
        if op == 'LUT':
            return self('LUT', table[fields['f']], *operands)
        if op == 'LLD':
            return self('LLD', memory, *operands)
        return self(op, *sorted((k, v) for k, v in fields.items() if k not in NOT_IN_NAME), *operands)


def word_of(value, j):
    return value >> 16 * j & 0xFFFF


def expected(W, names):
    """from the FNX-W: names of the next state {(register, word)}, of the outputs {(output, word)}, and the memory writes in order"""
    v, writes = {}, collections.defaultdict(list)
    for kind, items in (('state', W.stato), ('input', W.ingressi)):
        for s in items.values():
            for j, x in enumerate(s['parole']):
                v[x] = names(kind, s['nome'], j)
    for d in W.istr:
        operands = [v[d[f]] for f in OPERANDS if f in d]
        memory = (W.memorie[d['mem']]['nome'], d['i']) if 'mem' in d else None
        if d['nome'] == 'LST':
            writes[memory[0]].append((d['i'], *operands))
        else:
            v[d['rd']] = names.result(d['nome'], d, operands, W.tabella, memory)
    state = {(s['nome'], j): v[x] for s in W.stato.values() for j, x in enumerate(s['next'])}
    return state, {(n, j): v[x] for n, _w, xs in W.uscite for j, x in enumerate(xs)}, dict(writes)


def decode(doc, words, data):
    """-> [(cycle, core, instruction, fields)] in order of cycle, lane included, and {core: cycles of its program}"""
    out, length, base = [], collections.Counter(), doc['NX'] * doc['NY']
    streams = [(c, [paths.ISA.decodifica(paths.TABLE4, w) for w in ws]) for (_f, c), ws in words.items()]
    for lane in doc.get('corsie', ()):
        for first, n in lane['posti']:
            streams.append((base, [paths.LANE_ISA.decodifica(paths.LANE_TABLE, int.from_bytes(data[16 * i:16 * i + 16], 'little'))
                                   for i in range(first, first + n)]))
    for c, stream in streams:
        t = 0
        for name, v in stream:
            if name != 'NOP':
                out.append((t, c, name, v))
            t += v['n'] if name == 'NOP' else 1
        length[c] = max(length[c], t)
    out.sort(key=lambda x: x[:2])
    return out, length


class Check:
    def __init__(self, doc, words, data, W, every):
        self.every = every
        self.doc, self.words, self.data, self.W = doc, words, data, W
        self.errors, self.names = collections.defaultdict(list), Names()
        self.lane, self.L, self.end = doc['NX'] * doc['NY'], doc['L'], doc['vcpl']
        self.core = {k['core']: k for k in doc['core']}
        for lane in doc.get('corsie', ()):
            self.core[self.lane] = lane
        self.init = {(c, r): v for c, k in self.core.items() for r, v in k['init']}
        self.next, self.out, self.writes = expected(W, self.names)

    def wrong(self, what, *where):
        if len(self.errors[what]) < SHOWN:
            self.errors[what].append(where)

    def run(self):
        if self.doc['F'] != 1:
            self.wrong('not one FPGA', self.doc['F'])
        self.nothing_missing()
        self.places_at_start()
        self.batches()
        self.instructions()
        self.at_the_end()
        return dict(self.errors), dict(instructions=len(self.program), in_the_lane=sum(c == self.lane for _t, c, _op, _v in self.program), names=len(self.names.number), carries=self.carries)

    # ---- the document against the chip
    def nothing_missing(self):
        doc, W = self.doc, self.W
        for what, have, want in (
                ('registers', {n: x['w'] for n, x in doc['registri'].items()}, {s['nome']: s['w'] for s in W.stato.values()}),
                ('outputs', {n: x['w'] for n, x in doc['uscite'].items()}, {n: w for n, w, _x in W.uscite}),
                ('inputs', {n: x['w'] for n, x in doc['ingressi'].items()}, {d['nome']: d['w'] for d in W.ingressi.values()}),
                ('memories', {n: (x['w'], x['parole_per_voce'], x['profondita']) for n, x in doc['memorie'].items()},
                 {d['nome']: (d['w'], d['n'], d['P']) for d in W.memorie.values()})):
            if have != want:
                self.wrong(f'{what} of the document are not those of the chip', *sorted(set(have.items()) ^ set(want.items()), key=str)[:SHOWN])
        with_memory = controlla4.posti_con_memoria(doc['NX'], doc['NY'], self.every)
        self.memory_at = collections.defaultdict(dict)      # core -> {word: (memory, word of the entry 0)}
        for n, x in doc['memorie'].items():
            size = x['parole_per_voce'] * x['profondita']
            for i in range(x['base'], x['base'] + size):
                if i in self.memory_at[x['core']]:
                    self.wrong('two memories in the same words', n, self.memory_at[x['core']][i][0])
                self.memory_at[x['core']][i] = (n, i - x['base'] if i < x['base'] + x['parole_per_voce'] else None)
            if x['core'] not in with_memory:
                self.wrong('memory in a core without memory', n, x['core'])
            if x['base'] + size > doc['W']:
                self.wrong('memory outside its core', n)

    def places_at_start(self):
        """what each register holds when the Vcycle starts: state, or a constant"""
        self.start, self.state_place = {}, {}
        value = {s['nome']: s['init'] for s in self.W.stato.values()}
        for n, x in self.doc['registri'].items():
            if any(len(copy) != len(x['padrone']) for copy in x['copie']) or n in value and len(x['padrone']) != (x['w'] + 15) // 16:
                self.wrong('register with a wrong number of words', n)
            for places in (x['padrone'], *x['copie']):
                for j, (_f, c, r) in enumerate(places):
                    if self.state_place.setdefault((c, r), (n, j)) != (n, j):
                        self.wrong('two state words in the same register', c, r)
                    self.start[c, r] = self.names('state', n, j)
                    if n in value and self.init.get((c, r)) != word_of(value[n], j):
                        self.wrong('wrong first value', n, j, c, r)
        for (c, r), v in self.init.items():
            if (c, r) not in self.state_place:
                self.start[c, r] = self.names('constant', v)

    def batches(self):
        """the cassette places that the host fills, and which output each slot carries"""
        self.cassette, self.deadline, self.slot = {}, {}, {}
        carried = collections.Counter()
        for b in self.doc['lotti']:
            for v in b['voci']:
                if b['tipo'] == 'ingresso':
                    for c, q in v['posti']:
                        if (c, q) in self.cassette:
                            self.wrong('cassette place filled twice', c, q)
                        self.cassette[c, q], self.deadline[c, q] = self.names('input', *v['ingresso']), b['scadenza']
                elif b['tipo'] == 'uscita':
                    carried[tuple(v['uscita'])] += 1
                    self.slot[v['casella']] = tuple(v['uscita'])
        if carried != collections.Counter({k: 1 for k in self.out}):
            self.wrong('output words not sent exactly once', *sorted(k for k in carried.keys() | self.out.keys() if carried[k] != 1)[:SHOWN])

    # ---- the program
    def read(self, t, c, r, carry):
        """(name) of what register r holds at cycle t"""
        flight = self.flight.get((c, r))
        if flight and t > flight[0]:                        # who reads in the cycle of a rewrite still sees the old value
            if t < flight[1]:
                self.wrong('read while a write is on its way', t, c, r)
            self.now[c, r] = flight[2:]
            del self.flight[c, r]
        name, has_carry = self.now.get((c, r)) or (self.start.get((c, r)), False)
        if name is None:
            self.wrong('read of a register that nobody has written in this Vcycle', t, c, r)
            name = self.names('nothing', c, r)
        if carry:
            self.carries += 1
            if not has_carry:
                self.wrong('carry read where no sum has left one', t, c, r)
        return name

    def write(self, t, c, r, seen, name, carry):
        flight = self.flight.get((c, r))
        if flight:
            if flight[1] > t:
                self.wrong('two writes on their way to the same register', t, c, r)
            self.now[c, r] = flight[2:]
        if seen > self.end:
            self.wrong('effect after the end of the Vcycle', t, c, r)
        if (c, r) in self.init and (c, r) not in self.state_place:
            self.wrong('write over a constant', t, c, r)
        self.flight[c, r] = (t, seen, name, carry)

    def distance(self, a, b):
        if self.lane in (a, b):
            return self.doc.get('Sc', 0)                     # `isa` = 4 has no lane: the SEND is an error already
        NX, NY = self.doc['NX'], self.doc['NY']
        return (b % NX - a % NX) % NX + (b // NX - a // NX) % NY

    def instructions(self):
        self.program, length = decode(self.doc, self.words, self.data)
        self.now, self.flight = {}, {}                      # register -> (name, has a carry); (issue, seen from, name, carry)
        self.done, self.first_store, self.sent, self.carries = collections.defaultdict(list), {}, {}, 0
        loads = []
        for c, t in length.items():
            if t > self.end or c not in self.core:
                self.wrong('program longer than the Vcycle, or in a core that is not in the document', c, t)
        for t, c, op, v in self.program:
            pipe = self.L if c != self.lane else self.doc['Lf']
            operands = [self.read(t, c, v[f], CARRY.get(op) == f) for f in OPERANDS if f in v]
            if op == 'SEND':
                if v['core'] not in self.core:
                    self.wrong('SEND to a core that is not in the document', t, c, v['core'])
                self.write(t, v['core'], v['rd'], t + pipe + self.distance(c, v['core']) + 1, operands[0], False)
            elif op == 'XSEND':
                if v['slot'] in self.sent:
                    self.wrong('slot written twice', t, c, v['slot'])
                if t + self.L > self.end:
                    self.wrong('effect after the end of the Vcycle', t, c, op)
                self.sent[v['slot']] = operands[0]
            elif op == 'XRCV':
                q = (c, v['posto'])
                if q not in self.cassette or self.deadline[q] > t:
                    self.wrong('cassette place read before its value, or never filled', t, *q)
                self.write(t, c, v['rd'], t + pipe, self.cassette.get(q, self.names('nothing', *q)), False)
            elif op in ('LLD', 'LST'):
                m, i = self.memory_at[c].get(v['base'], (None, None))
                if i is None:
                    self.wrong('memory access that starts outside entry 0 of a memory', t, c, v['base'])
                if op == 'LST':
                    self.done[m].append((i, *operands))
                    self.first_store.setdefault(m, t)
                    if t + pipe > self.end:
                        self.wrong('effect after the end of the Vcycle', t, c, op)
                else:
                    loads.append((t, m))
                    self.write(t, c, v['rd'], t + pipe, self.names.result(op, v, operands, None, (m, i)), False)
            else:
                self.write(t, c, v['rd'], t + pipe, self.names.result(op, v, operands, self.core[c]['tabella']), op in SUMS)
        for t, m in loads:
            if t >= self.first_store.get(m, t + 1):
                self.wrong('memory read after it has been written', t, m)

    def at_the_end(self):
        for (c, r), flight in self.flight.items():
            self.now[c, r] = flight[2:]

        def held(c, r):
            return self.now[c, r][0] if (c, r) in self.now else self.start.get((c, r))
        for (c, r), nj in self.state_place.items():
            if held(c, r) != self.next.get(nj):
                self.wrong('state register without its next value', *nj, c, r)
        if set(self.state_place.values()) != set(self.next):
            self.wrong('state words without a register', *sorted(set(self.next) ^ set(self.state_place.values()))[:SHOWN])
        for (n, j), name in self.out.items():
            places = self.doc['uscite'].get(n, {'parole': []})['parole']
            if j >= len(places) or held(*places[j][1:]) != name:
                self.wrong('output register without its value', n, j)
        if set(self.sent) != set(self.slot):
            self.wrong('slots written and slots in the batches are different', *sorted(set(self.sent) ^ set(self.slot))[:SHOWN])
        for s, name in self.sent.items():
            if s in self.slot and self.out.get(self.slot[s]) != name:
                self.wrong('slot with the value of another output', s, *self.slot[s])
        for m in sorted(self.done.keys() | self.writes.keys(), key=str):
            if self.done.get(m, []) != self.writes.get(m, []):
                self.wrong('memory writes that are different or in another order', m)


def check(doc, words, data, W, every):
    return Check(doc, words, data, W, every).run()
