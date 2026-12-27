"""The fake machine (PROGETTO-runtime.md §6): random FNX-IR circuits, their random map of places in the format of ISA v4 §8, a
backend that runs them with the interpreter of phase 1, and the reference: the interpreter on the original circuit, which knows nothing of places."""
import collections
import ctypes as C
import hashlib
import json
import os
import random
import struct
import sys
import traceback

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, '..', '..', x) for x in ('fase1/fnxir', 'fase2/compilatore')]
import anticipa  # noqa: E402
import fnx  # noqa: E402
import split_memories  # noqa: E402
from interprete import Interprete  # noqa: E402
import lib  # noqa: E402

WIDTHS = [1, 2, 5, 8, 15, 16, 17, 31, 32, 33, 48, 63, 64, 65, 100]
P16 = lambda w: (w + 15) // 16
SP_MEM, SP_OUTSIDE = 1 << 18, 3 << 18


# ---------------------------------------------------------------------------------------------- circuits
def circuit(rnd):
    """A random circuit, with all the operations. The addresses of the reads do not depend on the inputs, so `anticipa` can
    move almost all of them ahead, also in a chain."""
    f = fnx.Fnx()
    f.nome, f.clock = 'c', 'clk'
    ins = [f.ingresso(f'i{j}', rnd.choice(WIDTHS)) for j in range(rnd.randint(0, 3))]
    reg = [f.registro(f'r{j}', w := rnd.choice(WIDTHS), rnd.getrandbits(w)) for j in range(rnd.randint(2, 7))]
    mem = [f.memoria(f'm{j}', rnd.choice(WIDTHS), rnd.choice([1, 2, 3, 5, 8, 16, 40]), f'm{j}') for j in range(rnd.randint(0, 3))]
    values, dirty = ins + reg, set(ins)         # dirty: they depend on an input

    def op(name, w, a, i=()):
        y = f.op(name, w, a, i)
        if any(z in dirty for z in (a[1:] if name == 'memr' else a)):
            dirty.add(y)
        return y

    def resize(x, w):
        """x brought to w bits"""
        wx = f.larghezze[x]
        if wx == w:
            return x
        if wx > w:
            return op('extract', w, [x], [rnd.randint(0, wx - w)])
        return op('concat', w, [op('const', w - wx, [], [0]), x])

    pick = lambda clean_only=False: rnd.choice([v for v in values if not (clean_only and v in dirty)])
    binary = ['add', 'sub', 'mul', 'and', 'or', 'xor', 'divu', 'divs', 'modu', 'mods']
    comparisons = ['eq', 'ne', 'ult', 'ule', 'ugt', 'uge', 'slt', 'sle', 'sgt', 'sge']
    for _ in range(rnd.randint(6, 30)):
        if mem and rnd.random() < .35:
            m = rnd.choice(mem)
            values.append(op('memr', f.mems[m]['larghezza'], [m, resize(pick(True), rnd.choice([1, 2, 3, 4, 5, 40]))]))
            continue
        name = rnd.choice(binary + ['shl', 'shru', 'shrs'] + comparisons + ['mux', 'concat', 'extract', 'repl', 'const'])
        clean_only = rnd.random() < .6          # this way the addresses have deep cones too
        a, b = pick(clean_only), pick(clean_only)
        w = f.larghezze[a]
        if rnd.random() < .2:
            b = op('const', w, [], [rnd.choice([0, 1, (1 << w) - 1, 1 << (w - 1), rnd.getrandbits(w)])])
        if name in binary:
            y = op(name, w, [a, resize(b, w)])
        elif name in ('shl', 'shru', 'shrs'):
            y = op(name, w, [a, resize(b, rnd.choice([3, 7, w]))])
        elif name in comparisons:
            y = op(name, 1, [a, resize(b, w)])
        elif name == 'mux':
            y = op('mux', w, [resize(pick(clean_only), 1), a, resize(b, w)])
        elif name == 'concat':
            x = [a, b] + [pick(clean_only) for _ in range(rnd.choice([0, 0, 0, 1, 1, 4, 4, 30]))]
            y = op('concat', sum(f.larghezze[z] for z in x), x)
        elif name == 'const':
            y = op('const', w, [], [rnd.getrandbits(w)])
        elif name == 'repl' and w < 40:
            y = op('repl', 3 * w, [a])
        else:
            lo = rnd.randrange(w)
            y = op('extract', rnd.randint(1, w - lo), [a], [lo])
        values.append(y)
    for r in reg:
        f.prossimo(r, resize(pick(), f.larghezze[r]))
    for m in mem:
        for _ in range(rnd.randint(1, 3)):
            f.scrivi(m, resize(pick(), 1), resize(pick(), rnd.choice([1, 2, 3, 4])), resize(pick(), f.mems[m]['larghezza']))
    for j in range(rnd.randint(0, 4)):
        f.uscita(f'o{j}', pick())
    return fnx.leggi_testo(f.testo())


# ---------------------------------------------------------------------------------------------- map of the names
SIGNED, NO_CONST = ('slt', 'sle', 'sgt', 'sge'), ('concat', 'repl')


def cones(f, names, rnd):
    """`derivati` of ISA v4 §8: the cone of the address of every read moved ahead, from the circuit BEFORE anticipa."""
    out = []
    for i, D in names.items():
        nodes, where = [], {}

        def arg(x, may_k):
            if x in f.regs:
                return ['r', f.regs[x]['nome']]
            if x in names:
                return ['r', names[x]]
            op, w, args, ints = f.nodi[x]
            if op == 'const' and may_k and rnd.random() < .5:
                return ['k', ints[0]]
            if x not in where:
                const_args = [f.nodi.get(a, ' ')[0] == 'const' for a in args]
                one_only = op in SIGNED and all(const_args)
                a = [arg(y, op not in NO_CONST and not (one_only and n)) for n, y in enumerate(args)]
                where[x] = len(nodes)
                nodes.append([op, w, a, ints])
            return ['n', where[x]]
        addr = arg(f.nodi[i][2][1], True)
        out.append(dict(registro=D, memoria=f.mems[f.nodi[i][2][0]]['nome'], nodi=nodes, indirizzo=addr))
    return out


class Chip:
    """A circuit, its map of places, the program file."""

    def __init__(self, rnd, alternating, f=None):
        self.f = f = f or circuit(rnd)
        self.g, self.derived_names = g, names = anticipa.anticipa(f)
        self.alternating = alternating
        F, NC = rnd.randint(1, 3), rnd.choice([1, 2, 4])
        self.core = [(p, c) for p in range(F) for c in range(NC)]
        next_free = collections.defaultdict(int)  # in the alternating form a place takes two registers, and the first one is even

        def new_place():
            p = rnd.choice(self.core)
            r = next_free[p]
            next_free[p] += 2 if alternating else rnd.choice([1, 1, 1, 2])
            return [*p, r]
        self.registers, self.packs = {}, {}
        widths = {d['nome']: d['larghezza'] for d in g.regs.values()}
        free = [n for n in widths if n not in names.values()]
        rnd.shuffle(free)
        packs = []
        while len(free) >= 2 and rnd.random() < .5:
            name, bit = f'pack{len(packs)}', rnd.randint(0, 3)
            for _ in range(rnd.randint(1, min(3, len(free)))):
                n = free.pop()
                self.packs[n] = dict(registro=name, bit=bit, w=widths[n])
                bit += widths[n] + rnd.choice([0, 0, 1, 17])
            widths[name] = bit
            packs.append(name)
        order = [n for n in widths if n not in self.packs]
        rnd.shuffle(order)
        self.outside_copy = {}                  # (register, word) -> [(fpga, number)]: copies that only the backend knows
        for n in order:
            master = [new_place() for _ in range(P16(widths[n]))]
            copies = [[p if rnd.random() < .2 else new_place() for p in master] for _ in range(rnd.choice([0, 0, 1, 2]))]
            self.registers[n] = dict(w=widths[n], padrone=master, copie=copies)
            if alternating:
                for q in range(len(master)):
                    self.outside_copy[n, q] = [(rnd.randrange(F), 1000 * len(self.outside_copy) + z) for z in range(rnd.choice([0, 0, 1, 2]))]
        self.outputs, by_value = {}, {}
        for n, v in g.uscite:                   # two outputs with the same value may sit in the same place (ISA §8)
            if v not in by_value or rnd.random() < .3:
                by_value[v] = [new_place() for _ in range(P16(g.larghezze[v]))]
            self.outputs[n] = dict(w=g.larghezze[v], parole=by_value[v])
        self.arrives = [rnd.random() < .75 for _ in self.outputs] if rnd.random() < .6 else [True] * len(self.outputs)
        base = collections.defaultdict(lambda: rnd.randint(0, 3))
        self.memories = {}
        for d in g.mems.values():
            p, n = rnd.choice(self.core), P16(d['larghezza'])
            self.memories[d['nome']] = dict(fpga=p[0], core=p[1], base=base[p], w=d['larghezza'], parole_per_voce=n, profondita=d['profondita'])
            base[p] += n * d['profondita'] + rnd.choice([0, 0, 3])
        self.cut(random.Random(repr(rnd.getstate())))       # its own numbers: the circuits and the places of a seed stay those they were
        self.inputs = {n: w for _i, n, w in f.ingressi}
        # conditions: the first bits of some outputs, also of those that do not arrive
        self.conditions = rnd.sample(list(self.outputs), rnd.randint(0, len(self.outputs)))
        self.derived = cones(f, names, rnd)
        self.doc = dict(isa=4, voli=1, F=F, NX=NC, NY=1, R=2048, Rn=256, Rnd=0, W=16384, P=4096, L=14, Cp=256, X=900, Q=2, vcpl=2000,
                        core=[], registri=self.registers, uscite=self.outputs, ingressi={n: {'w': w} for n, w in self.inputs.items()},
                        memorie=self.memories, pacchi=self.packs, derivati=self.derived, condizioni=self.conditions, lotti=[], note=1.5)
        self.loadable, self.images = list(self.memories), {}
        self.doc['loadable'] = self.loadable
        self.instructions = []
        for p, c in self.core:
            n = rnd.randint(0, 5)
            self.doc['core'].append(dict(fpga=p, core=c, Rd=0, init=[], cassetta=[], tabella=[0] * 32, inizio=len(self.instructions), lunghezza=n))
            self.instructions += [rnd.getrandbits(64) for _ in range(n)]

    def cut(self, rnd):
        """some memories are in pieces (ISA §6): small banks, each piece in the core it likes, above the memories that are whole"""
        base = collections.defaultdict(lambda: 8192 + rnd.randint(0, 3))
        for x in self.memories.values():
            bank, n = 1 << rnd.randint(0, 6), x['parole_per_voce']
            many = -(-x['profondita'] // bank) * n
            if many < 2 or rnd.random() < .5:
                continue
            del x['fpga'], x['core'], x['base']
            x.update(banco=bank, pezzi=[])
            for k in range(many):
                p = rnd.choice(self.core)
                x['pezzi'].append(dict(fpga=p[0], core=p[1], base=base[p]))
                base[p] += min(bank, x['profondita'] - k // n * bank) + rnd.choice([0, 0, 3])

    def add_images(self, rnd):
        """some memories get first contents (isa 104). The first values of the derived registers stay those of memories at 0, on purpose: that they come out
        right is up to the library"""
        names = list(self.memories)
        self.images = {n: self.some_contents(rnd, n) for n in rnd.sample(names, rnd.randint(1, len(names)))}
        self.loadable = [n for n in names if rnd.random() < .7]
        self.doc.update(isa=104, loadable=self.loadable, immagini={
            n: dict(format='hex', lsb=0, start=None, end=None, sha256=None, path=None, words=[[i, f'{v:x}'] for i, v in enumerate(x) if v]) for n, x in self.images.items()})

    def some_contents(self, rnd, name):
        x = self.memories[name]
        return [rnd.choice([0, (1 << x['w']) - 1, rnd.getrandbits(x['w'])]) for _ in range(x['profondita'])]

    def write(self, name):
        write_files(name, self.doc, self.instructions)

    def word(self, outputs):
        return sum((outputs[n] & 1) << i for i, n in enumerate(self.conditions))


def write_files(name, doc, instructions=()):
    data = struct.pack(f'<{len(instructions)}Q', *instructions)
    with open(name + '.fnxp.bin', 'wb') as o:
        o.write(data)
    with open(name + '.fnxp.json', 'w', encoding='utf-8') as o:
        json.dump(dict(doc, bin_sha256=hashlib.sha256(data).hexdigest()), o)


# ---------------------------------------------------------------------------------------------- the backend
class BackendFault(Exception):
    """the backend must return this code"""


class FakeMachine:
    """The places of all the FPGAs, and the interpreter that does the cycles on the circuit after `anticipa`."""

    def __init__(self, chip, rnd, warning=''):
        self.c, self.r = chip, rnd
        self.it = Interprete(chip.g)
        self.places = {}                        # (fpga, address) -> value. A place never written is not here: whoever reads it gets a random number
        self.opened = self.loaded = False
        self.j, self.held = 0, None
        self.calls, self.fault_at, self.fault = 0, 0, 0         # call number fault_at returns `fault`
        self.call_counts = collections.Counter()  # calls per function
        self.asked_cycles = set()               # the k of the questions to `place`
        self.fault_text = None                  # instead of the usual text
        self.errors = []                        # exceptions in the functions called from C: there they stop nothing
        self.warning = C.create_string_buffer(warning.encode())
        self.lookahead = None                   # None: random
        self.lengths = []                       # the N of every run
        self.broken_run = None                  # a function in place of the run, which breaks the rules
        self.dirty = 0                          # sets these bits in the outputs given to the bench
        self.extra_word = 0
        self.reg = [(n, x, [chip.outside_copy.get((n, q), []) for q in range(len(x['padrone']))]) for n, x in chip.registers.items()]
        self.id_reg = {d['nome']: i for i, d in chip.g.regs.items()}
        self.id_mem = {d['nome']: i for i, d in chip.g.mems.items()}
        s = lib.Backend(x=None)
        for name, kind in lib.FUNCTIONS.items():
            if name in ('place', 'outside') and not chip.alternating or name == 'arrives' and all(chip.arrives) or name == 'warnings' and not warning or name == 'lane':        # its programs have none
                continue
            setattr(s, name, kind(self._guarded(name)))
        self.backend = s

    def _guarded(self, name):
        fn, returns_code = getattr(self, '_' + name), name not in ('place', 'outside', 'arrives', 'warnings')

        def f(_x, *a):
            try:
                if returns_code:
                    self.calls += 1
                    self.call_counts[name] += 1
                    if self.calls == self.fault_at:
                        raise BackendFault(self.fault)
                return fn(*a) or 0
            except BackendFault as e:
                text = self.fault_text if self.fault_text is not None else f'backend fault in {name}'.encode() + b'\0'
                C.memmove(a[-1], text, len(text))
                self.loaded = False             # after an error the state is not known: only a load is valid
                return e.args[0]
            except BaseException:
                self.errors.append(traceback.format_exc())
                return lib.EBACKEND if returns_code else 0
        return f

    def check(self):
        if self.errors:
            raise AssertionError('in the fake machine:\n' + self.errors[0])

    # --- places
    def _place(self, f, c, r, k):
        assert (f, c) in self.c.core and r % 2 == 0, 'place that does not exist'
        self.asked_cycles.add(k)
        return r | k & 1

    def physical(self, p, k):
        return p[0], p[1] << 20 | (p[2] | k & 1 if self.c.alternating else p[2])

    @staticmethod
    def outside_copy(p, k):
        return p[0], SP_OUTSIDE | 2 * p[1] + (k & 1)

    def _outside(self, register, q, k, out, count):
        x = self.reg[register][2][q]
        for i, p in enumerate(x[:count]):
            out[i].fpga, out[i].address = self.outside_copy(p, k)
        return len(x)

    def _arrives(self, u):
        return self.c.arrives[u]

    def _warnings(self):
        return C.addressof(self.warning)

    # --- port
    def _program(self, doc, instr, n, err):
        assert doc and instr[:n] == self.c.instructions
        self.opened = True

    def _load(self, err):
        self.places.clear()
        self.loaded, self.j, self.held = True, 0, None
        self.put({n: d['init'] for d in self.c.g.regs.values() for n in [d['nome']]}, 0)
        for x in self.c.memories.values():
            self.memory(x, [0] * x['profondita'])

    def _read(self, f, a, d, n, err):
        assert self.loaded, 'read before the load'
        assert n > 0
        for i in range(n):
            assert (f, a + i) in self.places, f'read a place that has no value: {f} {a + i:#x}'
            d[i] = self.places[f, a + i]

    def _write(self, f, a, d, n, err):
        assert self.loaded, 'write before the load'
        assert n > 0
        for i in range(n):
            assert (f, a + i) in self.places, f'wrote a place that belongs to nobody: {f} {a + i:#x}'
            assert d[i] < 1 << 16, 'carry or something else above the 16 bits'
            self.places[f, a + i] = d[i]

    def _write_cycle(self, j, err):
        assert self.loaded, 'cycle written before the load'
        self.j = j
        self.make_places()

    def _held_inputs(self, val, err):
        assert self.loaded, 'inputs written before the load'
        self.held = self.inputs(val)

    # --- state in the places
    def carry(self):
        return self.r.getrandbits(1) << 16

    def make_places(self):
        """after a change of cycle every place exists, with a random value"""
        for k in (self.j, self.j + 1):
            for _n, x, outside in self.reg:
                for ps in [x['padrone'], *x['copie']]:
                    for p in ps:
                        self.places[self.physical(p, k)] = self.r.getrandbits(17)
                for ps in outside:
                    for p in ps:
                        self.places[self.outside_copy(p, k)] = self.r.getrandbits(16)
            for x in self.c.outputs.values():
                for p in x['parole']:
                    self.places[self.physical(p, k)] = self.r.getrandbits(17)

    def put(self, regs, k, outputs=None):
        """the registers of cycle k and the outputs of k - 1, in all their places; the rest at random"""
        self.j = k
        self.make_places()
        val = {n: v for n, v in regs.items() if n not in self.c.packs}
        for n, x in self.c.packs.items():
            val[x['registro']] = val.get(x['registro'], 0) | regs[n] << x['bit']
        for n, x, outside in self.reg:
            for ps in [x['padrone'], *x['copie']]:
                for q, p in enumerate(ps):
                    self.places[self.physical(p, k)] = val[n] >> 16 * q & 0xffff
            for q, ps in enumerate(outside):
                for p in ps:
                    self.places[self.outside_copy(p, k)] = val[n] >> 16 * q & 0xffff
            for ps in [x['padrone'], *x['copie']]:                  # afterwards: a copy may use the master's words
                for p in ps:
                    self.places[self.physical(p, k)] |= self.carry()
        for n, v in (outputs or {}).items():
            for q, p in enumerate(self.c.outputs[n]['parole']):
                self.places[self.physical(p, k - 1)] = v >> 16 * q & 0xffff | self.carry()

    def memory(self, x, entries):
        for i, v in enumerate(entries):
            for q in range(x['parole_per_voce']):
                self.places[self.word(x, i, q)] = v >> 16 * q & 0xffff

    @staticmethod
    def word(x, i, q):
        """the place of word q of entry i of a memory, whole or cut"""
        y, a = split_memories.place(x, i, q)
        return y['fpga'], y['core'] << 20 | SP_MEM | a

    def take_state(self):
        """the state of the chip, from the places: every copy must say the same thing"""
        val = {}
        for n, x, outside in self.reg:
            v = 0
            for q, p in enumerate(x['padrone']):
                copies_seen = [self.places[self.physical(ps[q], self.j)] & 0xffff for ps in [x['padrone'], *x['copie']]]
                copies_seen += [self.places[self.outside_copy(z, self.j)] for z in outside[q]]
                assert len(set(copies_seen)) == 1, f'{n}: a copy of word {q} is not up to date'
                v |= copies_seen[0] << 16 * q
            val[n] = v
        for n, x in self.c.packs.items():
            val[n] = val[x['registro']] >> x['bit'] & (1 << x['w']) - 1
        for n, i in self.id_reg.items():
            self.it.R[i] = val[n]
        for n, x in self.c.memories.items():
            self.it.M[self.id_mem[n]] = [sum(self.places[self.word(x, i, q)] << 16 * q for q in range(x['parole_per_voce'])) for i in range(x['profondita'])]

    # --- run
    def inputs(self, val):
        o, p = {}, 0
        for n, w in self.c.inputs.items():
            o[n] = lib.from_words(val, lib.words(w), p)
            assert o[n] >> w == 0
            p += lib.words(w)
        return o

    def _run(self, run_ptr, done, err):
        assert self.loaded, 'run before the load'
        c, r = run_ptr.contents, self.r
        if self.broken_run:
            return self.broken_run(c, done)
        assert c.j0 == self.j and c.N >= 1
        self.lengths.append(c.N)
        end, nb = c.j0 + c.N, sum(lib.words(w) for w in self.c.inputs.values())
        self.take_state()
        queue, asked, to_deliver = collections.deque(), c.j0, collections.deque()
        nu = sum(lib.words(x['w']) for x, s in zip(self.c.outputs.values(), self.c.arrives) if s)

        def deliver():
            k, u = to_deliver.popleft()
            v, p = 0, 0
            for (n, x), s in zip(self.c.outputs.items(), self.c.arrives):
                if s:
                    v |= u[n] << 32 * p
                    p += lib.words(x['w'])
            if c.outputs(c.n, k, lib.to_words(v | self.dirty, nu), self.c.word(u) | self.extra_word):
                raise BackendFault(lib.EBACKEND)
        k = c.j0
        while True:
            if not c.held:
                if c.reactive:
                    while to_deliver:
                        deliver()
                ahead = 0 if c.reactive else r.randint(0, 4) if self.lookahead is None else self.lookahead
                while asked <= min(k + ahead, end - 1):
                    b = (lib.u32 * (nb + 1))(*[0xaaaaaaaa] * nb, 0xdeadbeef)
                    if c.group(c.n, asked, b):
                        raise BackendFault(lib.EBACKEND)
                    assert b[nb] == 0xdeadbeef
                    queue.append(self.inputs(b))
                    asked += 1
                self.it.imposta(queue.popleft())
            else:
                assert self.held is not None or not self.c.inputs, 'held inputs never written'
                self.it.imposta(self.held or {})
            u = self.it.valuta()
            self.it.fronte()
            to_deliver.append((k, u))
            k += 1
            if k == end or self.c.word(u) & c.mask:
                break
            while to_deliver and r.random() < .5:
                deliver()
        while to_deliver:
            deliver()
        self.put({n: self.it.R[i] for n, i in self.id_reg.items()}, k, u)
        for n, x in self.c.memories.items():
            self.memory(x, self.it.M[self.id_mem[n]])
        if not c.held:
            self.held = None                    # a streaming run uses the same place
        done[0] = k - c.j0


# ---------------------------------------------------------------------------------------------- the reference
class Reference:
    """The interpreter on the original circuit, and the same actions by name."""

    def __init__(self, chip):
        self.c = chip
        self.it = Interprete(chip.f)
        self.id_reg = {d['nome']: i for i, d in chip.f.regs.items()}
        self.id_mem = {d['nome']: i for i, d in chip.f.mems.items()}
        self.load()

    def load(self):
        self.j, self.outputs = 0, None
        for i, d in self.c.f.regs.items():
            self.it.R[i] = d['init']
        for i, d in self.c.f.mems.items():
            self.it.M[i] = list(self.c.images.get(d['nome'], [0] * d['profondita']))

    def snap(self):
        return self.j, self.outputs, dict(self.it.R), {i: list(m) for i, m in self.it.M.items()}

    def put_back(self, snap):
        self.j, self.outputs = snap[:2]
        self.it.R.update(snap[2])
        self.it.M.update({i: list(m) for i, m in snap[3].items()})

    def cycle(self, inputs):
        self.it.imposta(inputs)
        self.outputs = self.it.valuta()
        self.it.fronte()
        self.j += 1
        return self.c.word(self.outputs)

    def register(self, n):
        """by name: a chip register, a pack, a derived register"""
        if n in self.id_reg:
            return self.it.R[self.id_reg[n]]
        inside = [(m, x) for m, x in self.c.packs.items() if x['registro'] == n]
        if inside:
            return sum(self.register(m) << x['bit'] for m, x in inside)
        return self.value_of({v: k for k, v in self.c.derived_names.items()}[n], {})

    def value_of(self, i, done):
        """a node of the original circuit, on the current state (without inputs)"""
        f = self.c.f
        if i in f.regs:
            return self.it.R[i]
        if i not in done:
            op, w, a, ints = f.nodi[i]
            if op == 'memr':
                m, x = self.it.M[a[0]], self.value_of(a[1], done)
                done[i] = m[x] if x < len(m) else 0
            else:
                done[i] = fnx.OPS[op][2](w, [f.larghezze[x] for x in a], [self.value_of(x, done) for x in a], ints)
        return done[i]

    def deposit(self, items):
        for n, entry, values in items:
            if n in self.id_mem:
                self.it.M[self.id_mem[n]][entry:entry + len(values)] = values
            elif n in self.id_reg:
                self.it.R[self.id_reg[n]] = values[0]
            else:
                for m, x in self.c.packs.items():
                    if x['registro'] == n:
                        self.it.R[self.id_reg[m]] = values[0] >> x['bit'] & (1 << x['w']) - 1
