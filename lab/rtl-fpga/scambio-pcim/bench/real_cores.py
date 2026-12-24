"""Real v4 cores attached to the exchange, seen from Python with the same interface as `core-v4/banco/rtl4.Macchina`: the program generators
and the random runs are those of `core-v4/prove4.py`, used from outside. Each run is done first by the C++ model of the v4 core
(which the core's own tests compare with the Python one), then by the machines; what is compared is every output, the word of the stop, the
Vcycle at which it stops and, at the end, the whole state read through the host port."""
import ctypes
import fcntl
import os
import random
import shutil
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..'))
CORE = os.path.normpath(os.path.join(ROOT, '..', 'core-v4'))
BUILD = os.environ.get('FNXS_BUILD', os.path.join(ROOT, 'build'))
os.environ.setdefault('FNX4_CARTELLA', os.path.join(BUILD, 'core-v4'))        # nothing is written in the folder of the core
sys.path[:0] = [CORE, os.path.join(CORE, 'modello'), os.path.join(CORE, 'banco')]
import carica4 as C4  # noqa: E402
import motore4  # noqa: E402
import prove4  # noqa: E402
import rtl4  # noqa: E402

RTL = os.environ.get('FNXS_RTL', os.path.join(ROOT, 'rtl'))
I, U32, U64, P, L = ctypes.c_int, ctypes.c_uint32, ctypes.c_uint64, ctypes.c_void_p, ctypes.c_long
FUNCTIONS = {'v_new': (P, [I, U64, I, P, I]), 'v_error': (ctypes.c_char_p, []), 'v_free': (None, [P]), 'v_lots': (None, [P, I, P, I]),
             'v_writes': (I, [P, I, P, P, L]), 'v_read': (I, [P, I, U32, P]), 'v_read_many': (I, [P, I, P, P, L]), 'v_turn_on': (I, [P]),
             'v_prepare': (I, [P, U32, U32, I, P, L, L, U32, I, U32]), 'v_run': (I, [P, U32, ctypes.c_int64]), 'v_output': (I, [P, U32, I, P]),
             'v_pass': (I, [P, ctypes.c_int64]), 'v_drain': (I, [P]), 'v_crash': (I, [P, I, I]), 'v_count': (U64, [P, I])}
_LIB = {}


class Difference(Exception):
    pass


def library(conf, W, lim):
    par = dict({k: conf[k] for k in ('NX', 'NY', 'L', 'DP')}, W=W, **{rtl4.PARAMETRI[k]: v for k, v in lim.items() if k in rtl4.PARAMETRI})
    source = [os.path.join(rtl4.RTL, 'fnx4.vlt'), *rtl4.FUORI, *(os.path.join(rtl4.RTL, n) for n in rtl4.NOSTRI),
              *(os.path.join(RTL, n) for n in ('fnxs_exchange.sv', 'fnxs_send.sv', 'fnxs_receive.sv')), os.path.join(HERE, 'real_cores_top.sv')]
    others = [os.path.join(RTL, 'fnxs_crc.svh'), os.path.join(HERE, 'real_cores.cpp'), os.path.join(HERE, 'memory.h'), os.path.join(ROOT, 'host', 'fnxs_host.h')]
    key = motore4.sha(*source, *others) + '-' + '-'.join(f'{k}{v}' for k, v in par.items())
    if key in _LIB:
        return _LIB[key]
    folder = os.path.join(BUILD, 'real_cores-' + key)
    os.makedirs(folder, exist_ok=True)
    lib = os.path.join(folder, 'libreal_cores.so')
    with open(os.path.join(folder, 'lock'), 'w') as f:
        fcntl.flock(f, fcntl.LOCK_EX)
        if not os.path.exists(lib):
            obj = os.path.join(folder, 'obj')
            rtl4._esegui(['verilator', '--cc', '--build', '-j', '2', '--Mdir', obj, '--top-module', 'real_cores_top', '-Wno-fatal', '--x-assign', 'unique',
                          '--x-initial', 'unique', *(f'-G{k}={v}' if k != 'SENZA_MEM' else f"-G{k}=2048'h{v:x}" for k, v in par.items()),
                          f'-I{RTL}', '-CFLAGS', '-fPIC -O2', *source])
            inc = os.path.join(rtl4._esegui(['verilator', '--getenv', 'VERILATOR_ROOT']), 'include')
            rtl4._esegui(['g++', '-std=c++17', '-O2', '-msse4.2', '-shared', '-fPIC', '-I', obj, '-I', inc, '-I', os.path.join(inc, 'vltstd'),
                          os.path.join(HERE, 'real_cores.cpp'), os.path.join(obj, 'Vreal_cores_top__ALL.a'), os.path.join(obj, 'libverilated.a'),
                          '-Wl,-Bsymbolic', '-pthread', '-latomic', '-o', lib + '.tmp'])
            os.replace(lib + '.tmp', lib)
            shutil.rmtree(obj, ignore_errors=True)
    _LIB[key] = motore4.tipi(ctypes.CDLL(lib), FUNCTIONS)
    return _LIB[key]


class Machine(rtl4.Macchina):
    """times: (shortest read, longest, longest delay of a write, in order, in pieces, ready/8, times measured in phase 3a).
    The methods keep the Italian names of `rtl4.Macchina`: `prove4.py` calls them."""

    def __init__(self, car, seed, conf, times=(50, 300, 100, 1, 0, 8, 0), A=9, host_every=20, stagger=0, no_rst=0):
        self.b = None
        motore4.Macchina.__init__(self, car, seed)
        # the Italian words in the seeds of `random.Random` stay: with others the runs would be different ones
        self.v, self.stagger, self.no_rst, self.rnd2 = library(conf, car.p.W, car.lim), stagger, no_rst, random.Random(f'vera {seed}')
        self.b = self.v.v_new(car.p.F, seed, A, (ctypes.c_double * 7)(*times), host_every)
        if not self.b:
            raise Difference(self.v.v_error().decode())
        p, entries = car.p, []
        for i, x in enumerate(p.lotti):
            f = lambda q: -1 if q == 'host' else q
            entries += [C4.TIPI[x['tipo']], f(x['da']), f(x['a']), car.locale_a.get(i, -1), car.locale_da.get(i, -1), len(x['voci'])]
        self.v.v_lots(self.b, len(p.lotti), (I * len(entries))(*entries), p.Q)
        self._bene(self.v.v_turn_on(self.b))
        self.carica()

    def __del__(self):
        if self.b:
            self.v.v_free(self.b)
            self.b = None
        motore4.Macchina.__del__(self)

    def _bene(self, r):
        if r:
            raise Difference(self.v.v_error().decode('utf-8', 'replace'))

    def scrivi_host(self, f, coppie):
        n = len(coppie)
        self._bene(self.v.v_writes(self.b, f, (U32 * n)(*[a for a, _d in coppie]), (U64 * n)(*[d for _a, d in coppie]), n))

    def leggi_host(self, f, a):
        d = U64()
        self._bene(self.v.v_read(self.b, f, a, ctypes.byref(d)))
        return d.value

    def carica(self):
        for f in range(self.p.F):
            self.car.controlla_misure(lambda a, f=f: self.leggi_host(f, a))
            self.scrivi_host(f, self.car.scritture(f, self.corsa_n))

    def corsa(self, N, ingressi=None, maschera=0, reattivo=None):
        j0 = self.j
        outputs = super().corsa(N, ingressi, maschera, reattivo)          # the model, then `_dopo`
        for k in range(j0, j0 + self.fatti):
            for i, entries in self.lotti_usc:
                assert not self.v.v_output(self.b, k & 0xFFFFFFFF, i, self.buf)
                for q, x in zip(entries, self.buf):
                    if outputs[k][q] != x:
                        raise Difference(f'Vcycle {k}, output {q}: machine {x}, model {outputs[k][q]}')
        if self.p.ferma:
            i = next(i for i, x in enumerate(self.p.lotti) if x['tipo'] == 'fermata' and x['a'] == 'host')
            assert not self.v.v_output(self.b, (j0 + self.fatti - 1) & 0xFFFFFFFF, i, self.buf)
            if self.buf[0] != self.parola:
                raise Difference(f'word of the stop {self.buf[0]}, model {self.parola}')
        return outputs

    def _prepare(self, N, inputs, mask, reactive, j0):
        g = list(self.gruppi)
        if inputs:
            g += [self._parole_ingressi(inputs(self.j + i)) for i in range(min(N - self.fatti, rtl4.AVANZO))]
        mode = 2 if reactive else 1 if inputs else 0
        n = len(self.voci_ing)
        self._w = (ctypes.c_uint16 * max(1, n * len(g)))(*[x for y in g if y is not None for x in y[:n]]) if n and mode else None
        self._bene(self.v.v_prepare(self.b, N, mask, mode if self._w else 0 if mode == 0 else mode, self._w, len(g) if self._w else 0, n,
                                    self.corsa_n & 0xFFFF, self.stagger, j0 & 0xFFFFFFFF))

    def _dopo(self, N, ingressi, maschera, reattivo):
        self._prepare(N, ingressi, maschera, reattivo, self.j - self.fatti)
        self._bene(self.v.v_run(self.b, self.j & 0xFFFFFFFF, 100000 + 40000 * self.fatti))

    def passa(self, cicli):
        self._bene(self.v.v_pass(self.b, cicli))

    def svuota(self):
        self._bene(self.v.v_drain(self.b))

    def confronta_n1(self):
        """registers, memories and live mailboxes (ISA §6.2), read through the host port."""
        self.svuota()
        p = self.p
        for (f, c) in p.core:
            boxes = sorted({q for x in p.lotti if x['tipo'] == 'stato' and x['a'] == f for z in x['voci'] for d, q in z['posti'] if d == c})
            a = [C4.a_core(c, C4.SP_REG, r) for r in range(p.R)] + ([C4.a_core(c, C4.SP_MEM, x) for x in range(p.W)] if not self.car.lim['SENZA_MEM'] >> c & 1 else [])
            a += [C4.a_core(c, C4.SP_CTL, C4.CTL_CAS + 2 * q + (self.j & 1)) for q in boxes]
            v = [self._reg(f, c, r) for r in range(p.R)] + ([self._mem(f, c, x) for x in range(p.W)] if not self.car.lim['SENZA_MEM'] >> c & 1 else [])
            v += [self._cas(f, c, 2 * q + (self.j & 1)) for q in boxes]
            d = (U64 * len(a))()
            self._bene(self.v.v_read_many(self.b, f, (U32 * len(a))(*a), d, len(a)))
            for i, (x, y) in enumerate(zip(d, v)):
                if x != y:
                    raise Difference(f'different state, FPGA {f} core {c}, address {a[i]:#x}: machine {x}, model {y}')

    def azzera(self, cicli):
        """the host program crashes in the middle of a run, or with the FPGAs stopped and the inputs of the next run already delivered; a new one starts from scratch."""
        self.svuota()
        n = len(self.voci_ing)
        inp = (lambda k: {q: self.rnd2.getrandbits(x['w']) for q, x in self.p.ingressi.items()})
        w = (ctypes.c_uint16 * max(1, 4 * n))(*[x for k in range(4) for x in list(self._parole_ingressi(inp(k)))[:n]])
        stopped = self.rnd2.random() < .5
        # the first run of the new program has the same number: the old inputs, without rst, would look like its own
        self._bene(self.v.v_prepare(self.b, 1000, 0, 1 if n else 0, w if n else None, 4 if n else 0, n, (self.corsa_n + 1) & 0xFFFF,
                                    (1 << 30) if stopped else 0, 0))
        self.passa(cicli + 1500 * stopped)
        self._bene(self.v.v_crash(self.b, self.rnd2.random() < .5, self.no_rst))
        self.ricarica()

    @property
    def conti(self):
        return dict(cicli=self.v.v_count(self.b, 0), lotti=self.v.v_count(self.b, 1), rereads=self.v.v_count(self.b, 2), pause=0)


def random_times(r):
    lr0 = r.choice([5, 50, 200])
    return (lr0, lr0 + r.choice([0, 100, 600]), r.choice([0, 100, 1500]), int(r.random() < .5), int(r.random() < .3), r.choice([8, 8, 4, 2]), int(r.random() < .2))


def machine(doc, istr, conf, seed, **_par):
    """in place of `prove4.macchina`: same programs, real transport."""
    car = C4.Caricatore(doc, istr, prove4.limiti(conf))
    prove4.valida(car, seed)
    r = random.Random(f'scambio {seed}')
    return Machine(car, seed, conf, random_times(r), r.choice([9, 9, 10]), r.choice([5, 100, 800]), r.choice([0, 0, 500]), NO_RST)


NO_RST = 0
prove4.macchina = machine
CONF = [prove4.CONF[0], prove4.CONF[4]]


def run_case(group, seed):
    conf = CONF[seed % len(CONF)]
    if group == 'circuits':
        return prove4.caso_circuito(seed, conf, 4)
    if group == 'dense':
        return prove4.caso_denso(seed, conf, 4, F=random.Random(f'F {seed}').choice([1, 2, 3, 4]))
    if group == 'starts':
        return prove4.caso_partenza(seed, conf, 0xFFFFFFFE, 0xFFFE)
    if group == 'crashes':
        return prove4.caso_ricarica(seed, conf)
    if group == 'outputs':
        return prove4.caso_uscite(seed, conf)
    return prove4.caso_ingressi(seed, conf, False)
