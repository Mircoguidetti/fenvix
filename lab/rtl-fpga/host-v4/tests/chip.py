"""An ISA v4 program as the random sequences of the runtime core want it (`runtime-host/tests/sequences.py`): its names, a reference that does
the same actions, a machine underneath. The sequences are theirs: actions, errors of the bench, snapshots, wrong calls; here only the parts
that change, so what the core promises is tested again on the real backend.

The reference is the C++ model driven by Python (`core-v4/modello/motore4.py`), with its own state; for the circuits of `genera_v4.py` also
their interpreter, which knows nothing of the ISA."""
import collections
import copy
import ctypes as C
import hashlib
import os
import random
import re
import struct
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
os.environ.setdefault('FNXRT_LIB', os.path.join(HERE, '..', 'build', 'tests.so'))
sys.path[:0] = [HERE, os.path.join(HERE, '..', '..', 'runtime-host', 'tests')]
import programs  # noqa: E402
from programs import G, MV, carica4  # noqa: E402
import motore4  # noqa: E402
import sequences  # noqa: E402  (of runtime-host)
import lib  # noqa: E402

u32, u64 = C.c_uint32, C.c_uint64


class Port(C.Structure):
    _fields_ = [('x', C.c_void_p), ('fpgas', u32), ('f', C.c_void_p * 12)]


class Options(C.Structure):
    _fields_ = [('wait_ns', u64), ('poll_ns', u64)]


L = lib.L
L.fnx_v4_open.argtypes = [C.c_void_p] * 3
L.fnx_v4_backend.argtypes = [C.c_void_p] * 2
L.fnx_v4_close.argtypes = [C.c_void_p]
L.v4_test_run_number.argtypes = [C.c_void_p, C.c_uint16]


# ---------------------------------------------------------------------------------------------- programs
def silence(doc, istr, r, everything=False):
    """some outputs no longer travel: they can be read only with the engine stopped (ISA §8). Their XSENDs go too"""
    doc, istr = copy.deepcopy(doc), {k: list(w) for k, w in istr.items()}
    out = {n for n in doc['uscite'] if everything or r.random() < .5}
    for x in doc['lotti']:
        if x['tipo'] == 'uscita':
            x['voci'] = [z for z in x['voci'] if z['uscita'][0] not in out]
    doc['lotti'] = [x for x in doc['lotti'] if x['voci']]
    used = {(x['da'], z['casella']) for x in doc['lotti'] if x['da'] != 'host' for z in x['voci']}
    for (f, _c), w in istr.items():
        for i, x in enumerate(w):
            name, v = MV.ISA.decodifica(programs.denso4.TAB, x)
            if name == 'XSEND' and (f, v['slot']) not in used:
                w[i] = MV.ISA.codifica(programs.denso4.TAB, 'NOP', n=1)
    return doc, istr


def small():
    """[(name, document, instructions)]: programs without batches in, without batches out, without any"""
    import prove_v4
    I, K, Z = prove_v4.I, prove_v4.K, (0, 0)
    q = dict(q=dict(w=16, padrone=[[0, 0, 600]], copie=[]))
    par = dict(voli=1, Rnd=0, NX=2, NY=1, registri=q)
    out = [('counter', *prove_v4.doc_a_mano({Z: [(0, I('ADD', rd=600, a=600, b=K))]}, **par))]
    two = dict(q, p=dict(w=16, padrone=[[1, 1, 602]], copie=[]))
    out.append(('two counters', *prove_v4.doc_a_mano({Z: [(0, I('ADD', rd=600, a=600, b=K))], (1, 1): [(3, I('SUB', rd=602, a=602, b=K))]}, **dict(par, registri=two, F=2))))
    inp = dict(ingressi=dict(i=dict(w=16)), lotti=[dict(tipo='ingresso', da='host', a=0, scadenza=2, voci=[dict(ingresso=['i', 0], posti=[[0, 5]])])])
    out.append(('sum of the inputs', *prove_v4.doc_a_mano({Z: [(2, I('XRCV', rd=700, posto=5)), (6, I('ADD', rd=600, a=600, b=700))]}, **par, **inp)))
    wide = dict(ingressi=dict(i=dict(w=40)), registri=dict(q=dict(w=48, padrone=[[0, 0, 600 + n] for n in range(3)], copie=[])),
                lotti=[dict(tipo='ingresso', da='host', a=0, scadenza=2, voci=[dict(ingresso=['i', n], posti=[[0, 5 + n]]) for n in range(3)]),
                       dict(tipo='uscita', da=0, a='host', voci=[dict(casella=n, uscita=['o', n]) for n in range(3)])],
                uscite=dict(o=dict(w=48, parole=[[0, 0, 610 + n] for n in range(3)])))
    out.append(('wide input and output', *prove_v4.doc_a_mano({Z: [(t + n, x(n)) for t, x in (
        (2, lambda n: I('XRCV', rd=700 + n, posto=5 + n)), (6, lambda n: I('ADD', rd=600 + n, a=600 + n, b=700 + n)), (9, lambda n: I('ADD', rd=610 + n, a=700 + n, b=K)),
        (15, lambda n: I('XSEND', slot=n, a=610 + n)))
        for n in range(3)]}, **dict(par, vcpl=80, **wide))))
    large = dict(memorie=dict(m=dict(fpga=0, core=0, base=300, w=16, parole_per_voce=1, profondita=1500)), W=2048)
    doc, istr = copy.deepcopy(out[0][1:])
    out.append(('names of conditions, and no batch for them', dict(doc, condizioni=['full']), istr))
    # FPGA 0 tells the host, FPGA 1 tells nobody: only its registers say when it has finished
    out.append(('one FPGA that tells nobody', *prove_v4.doc_a_mano({Z: [(0, I('ADD', rd=600, a=600, b=K)), (4, I('ADD', rd=610, a=600, b=K)), (9, I('XSEND', slot=0, a=610))],
                                                                  (1, 1): [(3, I('SUB', rd=602, a=602, b=K))]}, **dict(
        par, registri=two, F=2, uscite=dict(o=dict(w=16, parole=[[0, 0, 610]])), lotti=[dict(tipo='uscita', da=0, a='host', voci=[dict(casella=0, uscita=['o', 0])])]))))
    each = [(0, I('ADD', rd=600, a=600, b=K)), (4, I('ADD', rd=610, a=600, b=K)), (9, I('XSEND', slot=0, a=610))]
    out.append(('two FPGAs that tell the host, and not each other', *prove_v4.doc_a_mano({Z: each, (1, 0): each}, **dict(
        par, registri=dict(q, p=dict(w=16, padrone=[[1, 0, 600]], copie=[])), F=2, uscite={f'o{f}': dict(w=16, parole=[[f, 0, 610]]) for f in range(2)},
        lotti=[dict(tipo='uscita', da=f, a='host', voci=[dict(casella=0, uscita=[f'o{f}', 0])]) for f in range(2)]))))
    # the three words of a register go to different mailboxes of two FPGAs; an output of each does not travel
    places = (0, [5]), (1, [1, 7]), (2, [2])
    there = [(40 + n, I('XRCV', rd=700 + n, posto=p)) for n, p in enumerate((5, 1, 7, 2))] + [(45 + n, I('ADD', rd=610 + n, a=700 + n, b=K)) for n in range(4)]
    there += [(55 + n, I('XSEND', slot=n, a=610 + n)) for n in range(1, 4)]
    out.append(('a wide register for two FPGAs', *prove_v4.doc_a_mano({
        Z: [(t + n, x(n)) for t, x in ((2, lambda n: I('XRCV', rd=700 + n, posto=n)), (6, lambda n: I('ADD', rd=600 + n, a=600 + n, b=700 + n)),
                                       (12, lambda n: I('XSEND', slot=n, a=600 + n))) for n in range(3)], (1, 0): there, (2, 1): there}, **dict(
        par, F=3, vcpl=90, ingressi=dict(i=dict(w=48)), registri=dict(q=dict(w=48, padrone=[[0, 0, 600 + n] for n in range(3)], copie=[])),
        uscite={n: x for f in (1, 2) for n, x in ((f'silent{f}', dict(w=16, parole=[[f, f - 1, 610]])), (f'o{f}', dict(w=48, parole=[[f, f - 1, 611 + n] for n in range(3)])))},
        lotti=[dict(tipo='ingresso', da='host', a=0, scadenza=2, voci=[dict(ingresso=['i', n], posti=[[0, n]]) for n in range(3)])]
        + [dict(tipo='stato', da=0, a=f, scadenza=38, voci=[dict(casella=n, stato=['q', n], posti=[[f - 1, p] for p in ps]) for n, ps in places]) for f in (1, 2)]
        + [dict(tipo='uscita', da=f, a='host', voci=[dict(casella=n + 1, uscita=[f'o{f}', n]) for n in range(3)]) for f in (1, 2)]))))
    out.append(('large memory', *prove_v4.doc_a_mano({Z: [(0, I('ADD', rd=600, a=600, b=K))]}, **dict(par, **large))))
    return out


def life(seed, r, confs=programs.CONF, kinds=('circuit', 'circuit', 'ahead', 'ahead', 'dense', 'dense', 'silent', 'mute', 'small')):
    """(name, document, instructions, sizes, circuit or None) of a program to run"""
    while True:
        conf = r.choice(confs)
        kind = r.choice(kinds)
        cir = None
        try:
            if kind == 'small':
                name, doc, istr = r.choice(small())
                conf = {}
            elif kind in ('circuit', 'ahead') or kind != 'dense' and r.random() < .5:
                name = f'circuit {seed}'
                x = programs.circuit(seed, conf, kind == 'ahead')
                if not x or x[1]['Rn'] != carica4.RN:
                    seed += 100000
                    continue
                cir, (_c, doc, istr) = G.Circuito(seed), x
            else:
                name = f'dense {seed}'
                doc, istr = programs.dense(seed, conf)
            if kind in ('silent', 'mute'):
                doc, istr = silence(doc, istr, r, kind == 'mute')
        except programs.denso4.NonSta:
            seed += 100000
            continue
        some = random.Random(f'loadable {seed}')                # of the others the contents cannot be changed: a deposit is refused
        doc = dict(doc, loadable=[n for n in doc.get('loadable', []) if some.random() < .8])
        return f'{kind} {name}', doc, istr, programs.prove4.limiti(conf) if conf else {}, cir


class Program:
    """the names, as `sequences.Scenario` wants them"""

    def __init__(self, name, doc, istr, lim, circuit=None):
        self.title, self.doc, self.instructions, self.circuit = name, doc, istr, circuit
        self.car = self.loader(doc, istr, lim)
        self.p = p = self.car.p
        self.registers, self.packs, self.outputs = doc['registri'], doc.get('pacchi', {}), doc['uscite']
        self.memories, self.loadable = doc['memorie'], doc.get('loadable', [])
        self.images = {}                                        # programs with images, or with memories cut in pieces: `filled.py`
        self.inputs = {n: x['w'] for n, x in doc['ingressi'].items()}
        self.conditions = doc.get('condizioni', [])            # with no batch that carries them a run can only ask for none
        self.derived_names = {i: d['registro'] for i, d in enumerate(p.derivati)}
        there = {z['uscita'][0] for x in doc['lotti'] if x['tipo'] == 'uscita' for z in x['voci']}
        self.arrives = [n in there for n in self.outputs]
        self.streams = any(x['tipo'] == 'ingresso' for x in doc['lotti'])

    lane = 0                                                    # register 21 of the machine: it has no lane (`host-lane/chip5.py` has other programs)

    def loader(self, doc, istr, lim):
        return carica4.Caricatore(doc, istr, lim)

    def write(self, name):
        programs.write(name, self.doc, self.instructions)

    def reference(self, so):
        return Reference(self, so)

    def sizes(self):
        d, m = self.doc, self.car.lim
        return (u64 * 3)(d['L'] | d['NX'] << 8 | d['NY'] << 16 | d['W'] << 24 | m['CP'] << 40,
                         m['CN'] | m['NLOT'] << 8 | m['NAG'] << 16 | m['XF'] << 32 | m['NRIGHE'] << 48,
                         m['NRAC'] | m['NCON'] << 16 | carica4.P << 32 | m['DT'] << 48 | 2 << 56)


# ---------------------------------------------------------------------------------------------- the reference
class Memories:
    def __init__(self, ref):
        self.ref = ref

    def __getitem__(self, n):
        return self.ref.m.leggi_memoria(n)


class Reference:
    def __init__(self, program, so=None):
        self.c, self.so = program, so
        self.block = [x - (1 << 64) if x >> 63 > 0 else x for x in program.car.blocco()]
        self.m = motore4.Macchina(program.car, so=so)
        self.it, self.held, self.mode = self, None, lambda: sequences.HELD
        self.M, self.id_mem = Memories(self), {n: n for n in program.memories}
        self.other = G.Interprete(program.circuit) if program.circuit else None
        self._j, self.outputs = 0, None

    # the cycle has 64 bits here, 32 in the model
    @property
    def j(self):
        return self._j

    def load(self):
        so = self.m.so
        so.m4_libera(self.m.m)
        self.m.m = so.m4_nuovo((C.c_int64 * len(self.block))(*self.block), len(self.block))
        self._j, self.outputs = 0, None
        if self.other:
            self.other = G.Interprete(self.c.circuit)

    def cycle(self, inputs):
        m, held = self.m, self.mode() == sequences.HELD
        if held and self.c.inputs:
            m.scrivi_ingressi_fermi(inputs)
        m.so.m4_dimentica(m.m)
        streamed = m._vcycle(None if held else m._parole_ingressi(inputs))
        word = m.so.m4_parola(m.m) if self.c.p.ferma else 0
        self._j += 1
        self.outputs = {n: m.leggi_uscita(n) for n in self.c.outputs}
        for (n, q), v in streamed.items():
            assert v == self.outputs[n] >> 16 * q & 0xffff, f'the reference does not agree with itself: {n}'
        if self.other:
            out, stop = self.other.ciclo([inputs[f'i{i}'] for i in range(self.c.circuit.ninp)])
            assert {f'u{i}': v for i, v in enumerate(out)} == self.outputs and (not self.c.conditions or stop == word), 'the interpreter of the circuit does not agree'
            self.same_circuit()
        return word

    def same_circuit(self):
        for i, v in enumerate(self.other.R):
            assert self.m.leggi_registro(f'r{i}') == v, f'the interpreter of the circuit does not agree: r{i}'
        for i, v in enumerate(self.other.M):
            assert self.m.leggi_memoria(f'm{i}') == v, f'the interpreter of the circuit does not agree: m{i}'

    def register(self, n):
        return self.m.leggi_registro(n)

    def deposit(self, items):
        m = self.m
        for n, entry, values in items:
            if n in self.c.memories:
                m._scrivi_voci(m.p.memorie[n], entry, values)
                if self.other:
                    self.other.M[int(n[1:])][entry:entry + len(values)] = values
            else:
                m._scrivi(n, values[0])
                if self.other:
                    self.other.R[int(n[1:])] = values[0]
        m.deposita()                                            # only the derived registers
        if self.other:
            self.same_circuit()

    def snap(self):
        m = self.m
        return (self._j, copy.copy(self.outputs), {n: m.leggi_registro(n) for n in self.c.registers}, {n: list(m.leggi_memoria(n)) for n in self.c.memories},
                copy.deepcopy((self.other.R, self.other.M)) if self.other else None)

    def put_back(self, snap):
        self._j, self.outputs = snap[0], copy.copy(snap[1])
        self.m.ripristina(dict(j=snap[0], registri=snap[2], uscite=snap[1] or {}, memorie=snap[3]))
        if self.other:
            self.other.R, self.other.M = copy.deepcopy(snap[4])


# ---------------------------------------------------------------------------------------------- the sequences
class Bench(sequences.Bench):
    def structure(self, mode):
        self.first = None
        return super().structure(mode)

    def inputs(self, k, val):
        self.first = k if self.first is None else self.first
        near = self.first if self.next_outputs is None else self.next_outputs
        assert k - near <= 64 or not self.use_outputs, f'asked for cycle {k}, the next one to deliver is {near}'
        return super().inputs(k, val)


class Scenario(sequences.Scenario):
    """`machine`: check() raises if something is wrong underneath; calls, lengths as in `fake.FakeMachine`; program(p): the next program;
    v: the fnx_v4; same(ref): text of the first word that is not that of the reference, or ''"""

    def __init__(self, seed, r, program, machine, folder):
        self.r, self.c, self.f, self.folder = r, program, machine, folder
        self.name = os.path.join(folder, f'p{seed}')
        self.c.write(self.name)
        self.tally, self.snaps, self.chunk, self.broken = collections.Counter(), [], 65536, False
        self.rt = lib.Rt(self.name, machine.backend)
        machine.program(program)
        try:
            self.ref = program.reference(machine.so)
            self.b = Bench(program, seed + 2)
            self.ref.mode = lambda: self.b.mode
            self.check_places()
            self.exact = True                                   # the registers without a name are those of the reference too
            self.rt.load()
        except BaseException:
            self.rt.close()
            raise

    def check_places(self):
        """the places that the library tells are those where the bench puts the inputs and looks for the outputs: one after the other"""
        for scope, there in ((lib.INPUT, [True] * len(self.c.inputs)), (lib.OUTPUT, self.c.arrives)):
            x, at = [x for x in self.rt.info if x['scope'] == scope], 0
            assert len(x) == len(there)
            for y, travels in zip(x, there):
                want = at if travels else C.c_size_t(-1).value
                assert y['place'] == want, f'{y["name"]}: place {y["place"]}, it should have been {want}'
                at += lib.words(y['w']) if travels else 0

    def check_same(self):
        super().check_same()
        if self.exact and (x := self.f.same(self.ref)):
            raise AssertionError(x)

    def load(self):
        super().load()
        self.exact = True

    def run(self, n=None, mode=None, mask=None):
        if self.c.conditions and not self.c.p.ferma:
            if self.r.random() < .2:
                self.nobody_carries()
            mask = 0
        got = super().run(n, mode, mask)
        if self.broken:                                         # the machine has gone on, by an unknown number of cycles
            self.exact = False
        return got

    def nobody_carries(self):
        """a mask, and no batch with the word of the conditions (ISA §2.6): not a run that never stops"""
        self.rt.drop()
        if self.c.inputs:
            self.held_inputs()
        code, done, *_ = self.rt.run(5, 1)
        assert (code, done) == (lib.EBACKEND, 0) and 'no batch of the program' in L.fnxrt_error(self.rt.r).decode(), f'a mask that nobody looks at: {code}, {done} cycles'
        self.tally['mask without its batch'] += 1
        self.load()

    def wrong_calls(self):
        if len(self.c.conditions) < 16:                         # with 16 their mask with one bit too many does not fit in the argument
            super().wrong_calls()

    def far(self, j):
        """to cycle j and to a run number near the end of its 16 bits, with a snapshot file written by hand"""
        f = self.rt.snapshot()
        file = os.path.join(self.folder, 'far')
        self.rt.save(f, file)
        L.fnxrt_snap_free(f)
        with open(file, 'r+b') as o:
            d = bytearray(o.read())
            d[40:48] = struct.pack('<Q', j)
            d[-32:] = hashlib.sha256(d[:-32]).digest()
            o.seek(0)
            o.write(d)
        f = self.rt.snap_from(file)
        assert L.v4_test_run_number(self.f.v, 65536 - self.r.randint(1, 6)) == 0, 'the batches do not end their journey'
        self.rt.restore(f)
        L.fnxrt_snap_free(f)
        x = self.ref.snap()
        self.ref.put_back((j, x[1] or dict.fromkeys(self.c.outputs, 0), *x[2:]))
        self.ref.held = None
        self.rt.drop()
        self.b.failed.clear()
        self.b.next_cycle = j
        self.tally['far away'] += 1
        self.check_same()

    def trouble(self, kind, countdown, codes, text='', mask=0, load=True):
        """something goes wrong in the middle of a long run: the library says so, and after a load everything is right. Without the load it is
        for whoever comes after to find the machine as it is"""
        if self.broken:
            self.load()
        if self.rt.queued():
            self.rt.drop()
        self.b.failed.clear()
        for x in (self.b.err_in, self.b.err_out, self.b.too_wide):
            x.clear()
        self.b.next_cycle = self.ref.j
        s = self.b.structure(self.r.choice([sequences.STREAMING, sequences.REACTIVE]))
        self.f.trouble(kind, countdown)
        code, *_ = self.rt.run(self.r.randint(20, 60), mask, s)
        why, fired = L.fnxrt_error(self.rt.r).decode(), self.f.fired()
        self.f.trouble(0, 0)
        assert fired == 'perhaps' or bool(fired) == bool(code), f'trouble {kind}: {"it happened" if fired else "it did not happen"}, the run says {code} {why}'
        assert code in codes or not fired or not code, f'trouble {kind}: code {code}, {why}'
        assert re.search(text, why) or not fired or not code, why
        self.tally['trouble', kind if fired else 0, code] += 1
        if code:
            assert self.rt.run(1)[0] == lib.ESTATE, 'a run after an error, without a load'
        if not load:
            self.broken = True
            return
        before = self.f.resets
        self.load()
        assert fired == 'perhaps' or self.f.resets - before == bool(code), f'{self.f.resets - before} resets to load again after code {code}'
        self.check_same()
