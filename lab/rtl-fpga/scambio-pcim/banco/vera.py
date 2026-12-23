"""Macchine v4 vere attaccate allo scambio, viste da Python con la stessa interfaccia di `core-v4/banco/rtl4.Macchina`: i generatori di
programmi e le corse a caso sono quelli di `core-v4/prove4.py`, usati da fuori. Ogni corsa la fa prima il modello C++ del core v4
(che le prove del core confrontano con quello Python), poi le macchine; si confrontano tutte le uscite, la parola della fermata, il
Vcycle in cui ci si ferma e, alla fine, lo stato intero letto dalla porta dell'host."""
import ctypes
import fcntl
import os
import random
import shutil
import subprocess
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
RAD = os.path.normpath(os.path.join(QUI, '..'))
CORE = os.path.normpath(os.path.join(RAD, '..', 'core-v4'))
CARTELLA = os.environ.get('FNXS_CARTELLA', os.path.join(RAD, 'costruito'))
os.environ.setdefault('FNX4_CARTELLA', os.path.join(CARTELLA, 'core-v4'))        # niente si scrive nella cartella del core
sys.path[:0] = [CORE, os.path.join(CORE, 'modello'), os.path.join(CORE, 'banco')]
import carica4 as C4  # noqa: E402
import motore4  # noqa: E402
import prove4  # noqa: E402
import rtl4  # noqa: E402

RTL = os.environ.get('FNXS_RTL', os.path.join(RAD, 'rtl'))
I, U32, U64, P, L = ctypes.c_int, ctypes.c_uint32, ctypes.c_uint64, ctypes.c_void_p, ctypes.c_long
FUNZIONI = {'v_nuovo': (P, [I, U64, I, P, I]), 'v_errore': (ctypes.c_char_p, []), 'v_libera': (None, [P]), 'v_lotti': (None, [P, I, P, I]),
            'v_scritture': (I, [P, I, P, P, L]), 'v_leggi': (I, [P, I, U32, P]), 'v_leggi_tanti': (I, [P, I, P, P, L]), 'v_accendi': (I, [P]),
            'v_prepara': (I, [P, U32, U32, I, P, L, L, U32, I, U32]), 'v_corsa': (I, [P, U32, ctypes.c_int64]), 'v_uscita': (I, [P, U32, I, P]),
            'v_passa': (I, [P, ctypes.c_int64]), 'v_svuota': (I, [P]), 'v_cade': (I, [P, I, I]), 'v_conto': (U64, [P, I])}
_LIB = {}


class Differenza(Exception):
    pass


def libreria(conf, W, lim):
    par = dict({k: conf[k] for k in ('NX', 'NY', 'L', 'DP')}, W=W, **{rtl4.PARAMETRI[k]: v for k, v in lim.items() if k in rtl4.PARAMETRI})
    sorg = [os.path.join(rtl4.RTL, 'fnx4.vlt'), *rtl4.FUORI, *(os.path.join(rtl4.RTL, n) for n in rtl4.NOSTRI),
            *(os.path.join(RTL, n) for n in ('fnxs_scambio.sv', 'fnxs_manda.sv', 'fnxs_ricevi.sv')), os.path.join(QUI, 'vera_top.sv')]
    altri = [os.path.join(RTL, 'fnxs_crc.svh'), os.path.join(QUI, 'vera.cpp'), os.path.join(QUI, 'memoria.h'), os.path.join(RAD, 'host', 'fnxs_host.h')]
    chiave = motore4.sha(*sorg, *altri) + '-' + '-'.join(f'{k}{v}' for k, v in par.items())
    if chiave in _LIB:
        return _LIB[chiave]
    dove = os.path.join(CARTELLA, 'vera-' + chiave)
    os.makedirs(dove, exist_ok=True)
    lib = os.path.join(dove, 'libvera.so')
    with open(os.path.join(dove, 'lucchetto'), 'w') as f:
        fcntl.flock(f, fcntl.LOCK_EX)
        if not os.path.exists(lib):
            obj = os.path.join(dove, 'obj')
            rtl4._esegui(['verilator', '--cc', '--build', '-j', '2', '--Mdir', obj, '--top-module', 'vera_top', '-Wno-fatal', '--x-assign', 'unique',
                          '--x-initial', 'unique', *(f'-G{k}={v}' if k != 'SENZA_MEM' else f"-G{k}=2048'h{v:x}" for k, v in par.items()),
                          f'-I{RTL}', '-CFLAGS', '-fPIC -O2', *sorg])
            inc = os.path.join(rtl4._esegui(['verilator', '--getenv', 'VERILATOR_ROOT']), 'include')
            rtl4._esegui(['g++', '-std=c++17', '-O2', '-msse4.2', '-shared', '-fPIC', '-I', obj, '-I', inc, '-I', os.path.join(inc, 'vltstd'),
                          os.path.join(QUI, 'vera.cpp'), os.path.join(obj, 'Vvera_top__ALL.a'), os.path.join(obj, 'libverilated.a'),
                          '-Wl,-Bsymbolic', '-pthread', '-latomic', '-o', lib + '.tmp'])
            os.replace(lib + '.tmp', lib)
            shutil.rmtree(obj, ignore_errors=True)
    _LIB[chiave] = motore4.tipi(ctypes.CDLL(lib), FUNZIONI)
    return _LIB[chiave]


class Macchina(rtl4.Macchina):
    """tempi: (lettura minima, massima, ritardo massimo di una scrittura, in ordine, a pezzi, ready/8, tempi misurati nella 3a)."""

    def __init__(self, car, seme, conf, tempi=(50, 300, 100, 1, 0, 8, 0), A=9, host_ogni=20, sfalsa=0, senza_rst=0):
        self.b = None
        motore4.Macchina.__init__(self, car, seme)
        self.v, self.sfalsa, self.senza_rst, self.rnd2 = libreria(conf, car.p.W, car.lim), sfalsa, senza_rst, random.Random(f'vera {seme}')
        self.b = self.v.v_nuovo(car.p.F, seme, A, (ctypes.c_double * 7)(*tempi), host_ogni)
        if not self.b:
            raise Differenza(self.v.v_errore().decode())
        p, voci = car.p, []
        for i, x in enumerate(p.lotti):
            f = lambda q: -1 if q == 'host' else q
            voci += [C4.TIPI[x['tipo']], f(x['da']), f(x['a']), car.locale_a.get(i, -1), car.locale_da.get(i, -1), len(x['voci'])]
        self.v.v_lotti(self.b, len(p.lotti), (I * len(voci))(*voci), p.Q)
        self._bene(self.v.v_accendi(self.b))
        self.carica()

    def __del__(self):
        if self.b:
            self.v.v_libera(self.b)
            self.b = None
        motore4.Macchina.__del__(self)

    def _bene(self, r):
        if r:
            raise Differenza(self.v.v_errore().decode('utf-8', 'replace'))

    def scrivi_host(self, f, coppie):
        n = len(coppie)
        self._bene(self.v.v_scritture(self.b, f, (U32 * n)(*[a for a, _d in coppie]), (U64 * n)(*[d for _a, d in coppie]), n))

    def leggi_host(self, f, a):
        d = U64()
        self._bene(self.v.v_leggi(self.b, f, a, ctypes.byref(d)))
        return d.value

    def carica(self):
        for f in range(self.p.F):
            self.car.controlla_misure(lambda a, f=f: self.leggi_host(f, a))
            self.scrivi_host(f, self.car.scritture(f, self.corsa_n))

    def corsa(self, N, ingressi=None, maschera=0, reattivo=None):
        j0 = self.j
        uscite = super().corsa(N, ingressi, maschera, reattivo)          # il modello, poi `_dopo`
        for k in range(j0, j0 + self.fatti):
            for i, voci in self.lotti_usc:
                assert not self.v.v_uscita(self.b, k & 0xFFFFFFFF, i, self.buf)
                for q, x in zip(voci, self.buf):
                    if uscite[k][q] != x:
                        raise Differenza(f'Vcycle {k}, uscita {q}: macchina {x}, modello {uscite[k][q]}')
        if self.p.ferma:
            i = next(i for i, x in enumerate(self.p.lotti) if x['tipo'] == 'fermata' and x['a'] == 'host')
            assert not self.v.v_uscita(self.b, (j0 + self.fatti - 1) & 0xFFFFFFFF, i, self.buf)
            if self.buf[0] != self.parola:
                raise Differenza(f'parola della fermata {self.buf[0]}, modello {self.parola}')
        return uscite

    def _parte(self, N, ingressi, maschera, reattivo, j0):
        g = list(self.gruppi)
        if ingressi:
            g += [self._parole_ingressi(ingressi(self.j + i)) for i in range(min(N - self.fatti, rtl4.AVANZO))]
        modo = 2 if reattivo else 1 if ingressi else 0
        n = len(self.voci_ing)
        self._w = (ctypes.c_uint16 * max(1, n * len(g)))(*[x for y in g if y is not None for x in y[:n]]) if n and modo else None
        self._bene(self.v.v_prepara(self.b, N, maschera, modo if self._w else 0 if modo == 0 else modo, self._w, len(g) if self._w else 0, n,
                                    self.corsa_n & 0xFFFF, self.sfalsa, j0 & 0xFFFFFFFF))

    def _dopo(self, N, ingressi, maschera, reattivo):
        self._parte(N, ingressi, maschera, reattivo, self.j - self.fatti)
        self._bene(self.v.v_corsa(self.b, self.j & 0xFFFFFFFF, 100000 + 40000 * self.fatti))

    def passa(self, cicli):
        self._bene(self.v.v_passa(self.b, cicli))

    def svuota(self):
        self._bene(self.v.v_svuota(self.b))

    def confronta_n1(self):
        """registri, memorie e cassette vive (ISA §6.2), letti dalla porta dell'host."""
        self.svuota()
        p = self.p
        for (f, c) in p.core:
            cas = sorted({q for x in p.lotti if x['tipo'] == 'stato' and x['a'] == f for z in x['voci'] for d, q in z['posti'] if d == c})
            a = [C4.a_core(c, C4.SP_REG, r) for r in range(p.R)] + ([C4.a_core(c, C4.SP_MEM, x) for x in range(p.W)] if not self.car.lim['SENZA_MEM'] >> c & 1 else [])
            a += [C4.a_core(c, C4.SP_CTL, C4.CTL_CAS + 2 * q + (self.j & 1)) for q in cas]
            v = [self._reg(f, c, r) for r in range(p.R)] + ([self._mem(f, c, x) for x in range(p.W)] if not self.car.lim['SENZA_MEM'] >> c & 1 else [])
            v += [self._cas(f, c, 2 * q + (self.j & 1)) for q in cas]
            d = (U64 * len(a))()
            self._bene(self.v.v_leggi_tanti(self.b, f, (U32 * len(a))(*a), d, len(a)))
            for i, (x, y) in enumerate(zip(d, v)):
                if x != y:
                    raise Differenza(f'stato diverso, FPGA {f} core {c}, indirizzo {a[i]:#x}: macchina {x}, modello {y}')

    def azzera(self, cicli):
        """il programma host cade in mezzo a una corsa, o a FPGA ferme con gli ingressi della corsa dopo già consegnati; uno nuovo riparte da capo."""
        self.svuota()
        n = len(self.voci_ing)
        inp = (lambda k: {q: self.rnd2.getrandbits(x['w']) for q, x in self.p.ingressi.items()})
        w = (ctypes.c_uint16 * max(1, 4 * n))(*[x for k in range(4) for x in list(self._parole_ingressi(inp(k)))[:n]])
        fermi = self.rnd2.random() < .5
        # la corsa che il programma nuovo farà per prima ha lo stesso numero: gli ingressi vecchi, senza rst, sembrerebbero i suoi
        self._bene(self.v.v_prepara(self.b, 1000, 0, 1 if n else 0, w if n else None, 4 if n else 0, n, (self.corsa_n + 1) & 0xFFFF,
                                    (1 << 30) if fermi else 0, 0))
        self.passa(cicli + 1500 * fermi)
        self._bene(self.v.v_cade(self.b, self.rnd2.random() < .5, self.senza_rst))
        self.ricarica()

    @property
    def conti(self):
        return dict(cicli=self.v.v_conto(self.b, 0), lotti=self.v.v_conto(self.b, 1), riletture=self.v.v_conto(self.b, 2), pause=0)


def tempi_a_caso(r):
    lr0 = r.choice([5, 50, 200])
    return (lr0, lr0 + r.choice([0, 100, 600]), r.choice([0, 100, 1500]), int(r.random() < .5), int(r.random() < .3), r.choice([8, 8, 4, 2]), int(r.random() < .2))


def macchina(doc, istr, conf, seme, **_par):
    """al posto di `prove4.macchina`: stessi programmi, trasporto vero."""
    car = C4.Caricatore(doc, istr, prove4.limiti(conf))
    prove4.valida(car, seme)
    r = random.Random(f'scambio {seme}')
    return Macchina(car, seme, conf, tempi_a_caso(r), r.choice([9, 9, 10]), r.choice([5, 100, 800]), r.choice([0, 0, 500]), SENZA_RST)


SENZA_RST = 0
prove4.macchina = macchina
CONF = [prove4.CONF[0], prove4.CONF[4]]


def caso(quale, seme):
    conf = CONF[seme % len(CONF)]
    if quale == 'circuiti':
        return prove4.caso_circuito(seme, conf, 4)
    if quale == 'densi':
        return prove4.caso_denso(seme, conf, 4, F=random.Random(f'F {seme}').choice([1, 2, 3, 4]))
    if quale == 'partenze':
        return prove4.caso_partenza(seme, conf, 0xFFFFFFFE, 0xFFFE)
    if quale == 'cadute':
        return prove4.caso_ricarica(seme, conf)
    if quale == 'uscite':
        return prove4.caso_uscite(seme, conf)
    return prove4.caso_ingressi(seme, conf, False)
