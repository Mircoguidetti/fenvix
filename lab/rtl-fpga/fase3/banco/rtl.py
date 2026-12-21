"""Core RTL della fase 3 visto da Python, con la stessa interfaccia di `modello/veloce.py` (P4, PROGETTO-fase3.md §2).

`Macchina(prog)` costruisce (una volta per configurazione) la libreria del banco: Verilator sul RTL di `../rtl/` con
il banco dei registri N4 così com'è, più `banco.cpp`, che include la copia v2 del modello C++. A ogni `vcycle()` il
modello e il RTL fanno lo stesso Vcycle; il banco confronta gli effetti ciclo per ciclo e tutto lo stato a fine
Vcycle (e con la porta dell'host ogni `ogni_n1` Vcycle). Una differenza alza `DifferenzaRTL`; un programma che il
modello rifiuta alza `ErroreModello`, come in veloce.py.

Uso: `m = rtl.Macchina(prog); m.scrivi_ingressi({...}); stato = m.vcycle()`.
"""
import ctypes
import hashlib
import os
import shutil
import subprocess
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
FASE3 = os.path.dirname(QUI)
MOD = os.path.join(FASE3, 'modello')
sys.path.insert(0, MOD)
import veloce  # noqa: E402
import esporta  # noqa: E402
import isa as ISA  # noqa: E402
from modello_rif import ErroreModello  # noqa: E402,F401

RTL = os.path.join(FASE3, 'rtl')
BANCO_N4 = os.path.normpath(os.path.join(FASE3, '..', 'n4-memoria', 'banco-diviso', 'rf_diviso_rete256_lutram.v'))
SORGENTI_RTL = [os.path.join(RTL, 'fnx.vlt'), BANCO_N4] + [os.path.join(RTL, n) for n in
                                                            ('fnx_core.sv', 'fnx_nodo.sv', 'fnx_macchina.sv')]
BANCO_CPP = os.path.join(QUI, 'banco.cpp')
CARTELLA = os.environ.get('FNXR_CARTELLA', os.path.join(QUI, 'costruito'))
OPZIONI = os.environ.get('FNXR_OPZIONI', '-O2')
R, RN = 2048, 256


class DifferenzaRTL(Exception):
    """il core RTL ha dato un effetto o uno stato diverso dal modello (o un suo errore interno)."""


class NonAdatto(Exception):
    """il programma non si può eseguire su questo core (R, Rn, isa o L fuori da quelli del RTL): non è una
    differenza, la prova non riguarda il core."""


class _CoreRTL(veloce._Core):
    """V o C di un core: una scrittura fra due Vcycle è dell'host, va nel modello e nel RTL (porta dell'host)."""

    def __setitem__(self, r, x):
        super().__setitem__(r, x)
        r = self._indice(r)
        f, c = list(self.m.p.core)[self.i]
        d = (self.m.so.fnxm_leggi_c(self.m.h, self.i, r) << 16) | self.m.so.fnxm_leggi_v(self.m.h, self.i, r)
        if self.m.so.br_scrivi(self.m.b, f, (c << 20) | r, d):
            raise DifferenzaRTL('porta dell\'host: scrittura senza risposta')


class _RegistriRTL(veloce._Registri):
    def __getitem__(self, fc):
        if fc not in self.m.indice:
            raise KeyError(fc)
        return _CoreRTL(self.m, self.m.indice[fc], self.quale)


def _sha(percorsi):
    h = hashlib.sha256()
    for p in percorsi:
        with open(p, 'rb') as f:
            h.update(f.read())
    return h.hexdigest()


def costruisci(NX, NY, L, W, senza_mem=()):
    """libreria del banco per una configurazione del core (parametri fissi nel RTL)."""
    senza_mem = tuple(sorted(set(senza_mem)))
    sha_mod = veloce.sha_sorgente()
    etichetta = hashlib.sha256((_sha(SORGENTI_RTL + [BANCO_CPP]) + sha_mod + OPZIONI +
                                repr((NX, NY, L, W, senza_mem))).encode()).hexdigest()[:16]
    dove = os.path.join(CARTELLA, f'rtl-{etichetta}')
    lib = os.path.join(dove, 'libbanco.so')
    if not os.path.exists(lib):
        obj = os.path.join(dove, f'obj-{os.getpid()}')      # uno per processo: due costruzioni insieme non si pestano
        os.makedirs(obj, exist_ok=True)
        maschera = (1 << 2048) - 1
        for c in senza_mem:
            maschera &= ~(1 << c)
        cfg = [f'-DCFG_NX={NX}', f'-DCFG_NY={NY}', f'-DCFG_L={L}', f'-DCFG_W={W}']
        if senza_mem:
            cfg.append('-DCFG_SENZA_MEM=' + ','.join(map(str, senza_mem)))
        cmd = ['verilator', '--cc', '--build', '-j', '2', '--Mdir', obj, '--top-module', 'fnx_macchina',
               '-Wno-fatal', '--x-assign', '0', '--x-initial', '0', f'-GNX={NX}', f'-GNY={NY}', f'-GL={L}',
               f'-GW={W}', f"-GMEM_MASK=2048'h{maschera:x}", '-CFLAGS', f'-fPIC {OPZIONI}', *SORGENTI_RTL]
        r = subprocess.run(cmd, capture_output=True, text=True)
        if r.returncode:
            raise RuntimeError(f'Verilator fallito:\n{r.stdout[-3000:]}\n{r.stderr[-3000:]}')
        root = subprocess.run(['verilator', '--getenv', 'VERILATOR_ROOT'], capture_output=True, text=True).stdout.strip()
        tmp = lib + f'.{os.getpid()}.tmp'
        cmd = ['g++', '-std=c++17', *OPZIONI.split(), '-shared', '-fPIC', f'-DSORGENTE_SHA="{sha_mod}"', *cfg,
               '-I', MOD, '-I', obj, '-I', os.path.join(root, 'include'), '-I', os.path.join(root, 'include', 'vltstd'),
               BANCO_CPP, os.path.join(obj, 'Vfnx_macchina__ALL.a'), os.path.join(obj, 'libverilated.a'),
               '-Wl,-Bsymbolic', '-pthread', '-latomic', '-o', tmp]
        r = subprocess.run(cmd, capture_output=True, text=True)
        if r.returncode:
            raise RuntimeError(f'compilazione del banco fallita:\n{r.stderr[-5000:]}')
        os.replace(tmp, lib)
        shutil.rmtree(obj, ignore_errors=True)
    so = ctypes.CDLL(lib)
    veloce.tipi(so, sha_mod, lib)
    so.br_config.restype = ctypes.c_char_p
    so.br_nuovo.restype = ctypes.c_void_p
    so.br_nuovo.argtypes = [ctypes.c_void_p, ctypes.c_char_p, ctypes.c_int]
    so.br_errore_nuovo.restype = ctypes.c_char_p
    so.br_libera.argtypes = [ctypes.c_void_p]
    so.br_vcycle.argtypes = [ctypes.c_void_p]
    so.br_confronta_n1.argtypes = [ctypes.c_void_p]
    so.br_foto_n.restype = ctypes.c_long
    so.br_foto_n.argtypes = [ctypes.c_void_p]
    so.br_foto.argtypes = [ctypes.c_void_p, ctypes.c_void_p]
    so.br_ripristina.argtypes = [ctypes.c_void_p, ctypes.c_void_p]
    LL = ctypes.POINTER(ctypes.c_longlong)
    so.br_comando_in_corsa.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_uint, ctypes.c_ulonglong, ctypes.c_int,
                                       ctypes.c_int, LL, LL, LL]
    so.br_errore.restype = ctypes.c_char_p
    so.br_errore.argtypes = [ctypes.c_void_p]
    for n in ('br_cicli_rtl', 'br_letture_n1'):
        getattr(so, n).restype = ctypes.c_long
        getattr(so, n).argtypes = [ctypes.c_void_p]
    so.br_leggi.restype = ctypes.c_longlong
    so.br_leggi.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_uint]
    so.br_scrivi.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_uint, ctypes.c_ulonglong]
    return so


_LIBRERIE = {}


def libreria(NX, NY, L, W, senza_mem=()):
    k = (NX, NY, L, W, tuple(sorted(set(senza_mem))))
    if k not in _LIBRERIE:
        _LIBRERIE[k] = costruisci(*k)
    return _LIBRERIE[k]


def parole(prog):
    """parole di programma di ogni core (ricodificate dalle istruzioni decodificate: la codifica è unica, ISA §7)."""
    righe = []
    for (f, c), k in prog.core.items():
        w = [ISA.codifica(prog.tab, nome, **val) for _ciclo, nome, val, _t in k['prog']]
        righe.append(f'{f} {c} {len(w)} ' + ' '.join(f'{x:x}' for x in w))
    return f'PAROLE {len(righe)}\n' + '\n'.join(righe) + '\n'


class Macchina(veloce.Macchina):
    def __init__(self, prog, ogni_n1=1, senza_mem=()):
        if prog.isa != 2 or prog.R != R or prog.Rn != RN or prog.L < 3:
            raise NonAdatto(f'il core RTL ha R = {R} e Rn = {RN} (ISA v2): programma isa {prog.isa}, R {prog.R}, '
                                f'Rn {prog.Rn}, L {prog.L} (il core vuole L >= 3)')
        so = libreria(prog.NX, prog.NY, prog.L, prog.W, senza_mem)
        self._so_banco = so
        self.p = prog
        self.so = so
        self.indice = {fc: i for i, fc in enumerate(prog.core)}
        self.h = so.fnxm_carica(esporta.testo(prog).encode())
        if not self.h:
            raise ErroreModello(so.fnxm_errore_caricamento().decode())
        self.b = so.br_nuovo(self.h, parole(prog).encode(), ogni_n1)
        if not self.b:
            testo = so.br_errore_nuovo().decode()
            so.fnxm_libera(self.h)
            self.h = None
            raise DifferenzaRTL(testo)
        self.V = _RegistriRTL(self, 'v')
        self.C = _RegistriRTL(self, 'c')
        self.k = 0
        self.rotta = None
        self.scritti = set()
        self.n_stato = so.fnxm_parole_stato(self.h)
        self.buf = (ctypes.c_uint16 * max(1, self.n_stato))()

    def __del__(self):
        b = getattr(self, 'b', None)
        if b:
            self.so.br_libera(b)
            self.b = None
        super().__del__()

    def _passo(self):
        r = self.so.br_vcycle(self.b)
        if r == 1:
            self._errore_modello()
        if r == 2:
            raise DifferenzaRTL(self.so.br_errore(self.b).decode('utf-8', 'surrogatepass'))

    def confronta_n1(self):
        """tutto lo stato letto con la porta dell'host, uguale al modello (fuori da un Vcycle)."""
        if self.so.br_confronta_n1(self.b):
            raise DifferenzaRTL(self.so.br_errore(self.b).decode('utf-8', 'surrogatepass'))

    def foto(self):
        """fotografia dello stato letta con la porta dell'host: lista di R + W parole per core del programma."""
        n = self.so.br_foto_n(self.b)
        buf = (ctypes.c_uint32 * max(1, n))()
        if self.so.br_foto(self.b, buf):
            raise DifferenzaRTL(self.so.br_errore(self.b).decode())
        return list(buf[:n])

    def ripristina(self, foto):
        n = self.so.br_foto_n(self.b)
        if len(foto) != n:
            raise ValueError(f'fotografia di {len(foto)} parole, servono {n}')
        buf = (ctypes.c_uint32 * max(1, n))(*foto)
        if self.so.br_ripristina(self.b, buf):
            raise DifferenzaRTL(self.so.br_errore(self.b).decode())

    def comando_in_corsa(self, f, indirizzo, dato, quando, solo_lettura=False):
        x, y, e = ctypes.c_longlong(), ctypes.c_longlong(), ctypes.c_longlong()
        if self.so.br_comando_in_corsa(self.b, f, indirizzo, dato, quando, int(solo_lettura), ctypes.byref(x),
                                       ctypes.byref(y), ctypes.byref(e)):
            raise DifferenzaRTL(self.so.br_errore(self.b).decode())
        return x.value, y.value, e.value

    @property
    def cicli_rtl(self):
        return self.so.br_cicli_rtl(self.b)

    @property
    def letture_n1(self):
        return self.so.br_letture_n1(self.b)

    def leggi_host(self, f, indirizzo):
        return self.so.br_leggi(self.b, f, indirizzo)

    def scrivi_host(self, f, indirizzo, dato):
        return self.so.br_scrivi(self.b, f, indirizzo, dato)
