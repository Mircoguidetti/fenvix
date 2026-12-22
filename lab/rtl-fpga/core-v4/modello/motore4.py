"""Il modello C++ `motore4.cpp` visto da Python, con la stessa interfaccia di `isa-v4/modello_v4.Macchina`: `corsa`,
lettura e deposito per nome, fotografia e ripristino. Quelle per nome sono proprio le funzioni di `modello_v4` (ereditate,
non copiate), che qui leggono e scrivono la memoria del C++ attraverso delle viste.
"""
import ctypes
import hashlib
import os
import random
import subprocess
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import carica4  # noqa: E402
from carica4 import MV  # noqa: E402

SORGENTE = os.path.join(QUI, 'motore4.cpp')
CARTELLA = os.environ.get('FNX4_CARTELLA', os.path.join(QUI, '..', 'costruito'))
FUNZIONI = {'m4_nuovo': (ctypes.c_void_p, [ctypes.c_void_p, ctypes.c_long]), 'm4_errore_nuovo': (ctypes.c_char_p, []),
            'm4_errore': (ctypes.c_char_p, [ctypes.c_void_p]), 'm4_libera': (None, [ctypes.c_void_p]),
            'm4_vcycle': (ctypes.c_int, [ctypes.c_void_p, ctypes.c_void_p]), 'm4_dimentica': (None, [ctypes.c_void_p]),
            'm4_parola': (ctypes.c_int, [ctypes.c_void_p]),
            'm4_lotto': (ctypes.c_int, [ctypes.c_void_p, ctypes.c_int, ctypes.c_void_p]),
            'm4_j': (ctypes.c_uint32, [ctypes.c_void_p]), 'm4_scrivi_j': (None, [ctypes.c_void_p, ctypes.c_uint32]),
            'm4_reg': (ctypes.c_uint32, [ctypes.c_void_p] + [ctypes.c_int] * 3),
            'm4_scrivi_reg': (None, [ctypes.c_void_p] + [ctypes.c_int] * 3 + [ctypes.c_uint32]),
            'm4_mem': (ctypes.c_int, [ctypes.c_void_p] + [ctypes.c_int] * 3),
            'm4_scrivi_mem': (None, [ctypes.c_void_p] + [ctypes.c_int] * 4),
            'm4_cas': (ctypes.c_int, [ctypes.c_void_p] + [ctypes.c_int] * 3),
            'm4_scrivi_cas': (None, [ctypes.c_void_p] + [ctypes.c_int] * 4)}


class ErroreModello(Exception):
    pass


def tipi(so, funzioni):
    for n, (r, a) in funzioni.items():
        getattr(so, n).restype, getattr(so, n).argtypes = r, a
    return so


def sha(*percorsi):
    h = hashlib.sha256()
    for q in percorsi:
        with open(q, 'rb') as f:
            h.update(f.read())
    return h.hexdigest()[:16]


_SO = None


def libreria():
    global _SO
    if _SO is None:
        os.makedirs(CARTELLA, exist_ok=True)
        lib = os.path.join(CARTELLA, f'motore4-{sha(SORGENTE)}.so')
        if not os.path.exists(lib):
            tmp = f'{lib}.{os.getpid()}'
            subprocess.run(['g++', '-std=c++17', '-O2', '-Wall', '-Wextra', '-Werror', '-shared', '-fPIC', SORGENTE, '-o', tmp], check=True)
            os.replace(tmp, lib)
        _SO = tipi(ctypes.CDLL(lib), FUNZIONI)
    return _SO


class _Vista:
    """lista di `n` elementi letti e scritti con due funzioni."""

    def __init__(self, n, leggi, scrivi):
        self.n, self.leggi, self.scrivi = n, leggi, scrivi

    def _indici(self, i):
        return range(self.n)[i]

    def __getitem__(self, i):
        q = self._indici(i)
        return [self.leggi(x) for x in q] if isinstance(i, slice) else self.leggi(q)

    def __setitem__(self, i, v):
        q = self._indici(i)
        if isinstance(i, slice):
            assert len(q) == len(v)
            for x, y in zip(q, v):
                self.scrivi(x, y)
        else:
            self.scrivi(q, v)

    def __len__(self):
        return self.n

    def __iter__(self):
        return (self.leggi(x) for x in range(self.n))


class _Fpga:
    """una FPGA con gli stessi nomi di `modello_v4.Fpga` (V, C, M, K per core; j)."""

    def __init__(self, m, f):
        p, self.m, self.f = m.p, m, f
        self.nuclei = [c for (g, c) in p.core if g == f]
        reg, cas = (lambda c, r: m._reg(f, c, r)), (lambda c, q: m._cas(f, c, q))
        self.V = {c: _Vista(p.R, lambda r, c=c: reg(c, r) & 0xFFFF,
                            lambda r, v, c=c: m._scrivi_reg(f, c, r, reg(c, r) & 0x10000 | v)) for c in self.nuclei}
        self.C = {c: _Vista(p.R, lambda r, c=c: reg(c, r) >> 16,
                            lambda r, v, c=c: m._scrivi_reg(f, c, r, reg(c, r) & 0xFFFF | v << 16)) for c in self.nuclei}
        self.M = {c: _Vista(p.W, lambda a, c=c: m._mem(f, c, a), lambda a, v, c=c: m._scrivi_mem(f, c, a, v)) for c in self.nuclei}
        self.K = {c: [_Vista(2, lambda b, c=c, q=q: cas(c, 2 * q + b), lambda b, v, c=c, q=q: m._scrivi_cas(f, c, 2 * q + b, v))
                      for q in range(p.Cp)] for c in self.nuclei}

    @property
    def j(self):
        return self.m._j(self.f)

    @j.setter
    def j(self, v):
        self.m._scrivi_j(self.f, v)


class Macchina(MV.Macchina):
    """`corsa(N, ingressi, maschera, reattivo)` come nel modello Python, senza trasporto: con V = 1 il risultato non ne
    dipende (ISA §2.1), ed è proprio quello che il banco RTL deve far vedere."""

    def __init__(self, car, seme=0, so=None):
        self.car, self.p, self.rnd = car, car.p, random.Random(seme)
        self.so = so or libreria()
        b = car.blocco()
        self.m = self.so.m4_nuovo((ctypes.c_int64 * len(b))(*[x - (1 << 64) if x >> 63 > 0 else x for x in b]), len(b))
        if not self.m:
            raise ErroreModello(self.so.m4_errore_nuovo().decode())
        self.in_corsa, self.corsa_n = False, 0
        self.pronti = self.senza_ingressi = not any(x['tipo'] == 'ingresso' for x in self.p.lotti)
        self.fpga = [_Fpga(self, f) for f in range(self.p.F)]
        self.parola = None
        self.buf = (ctypes.c_uint16 * (1 + max([len(x['voci']) for x in self.p.lotti], default=0)))()
        self.voci_ing = [z['ingresso'] for x in self.p.lotti if x['tipo'] == 'ingresso' for z in x['voci']]
        self.lotti_usc = [(i, [tuple(z['uscita']) for z in x['voci']]) for i, x in enumerate(self.p.lotti) if x['tipo'] == 'uscita']
        for nome in self.p.registri:                            # ISA §8, come nel modello Python: padrone, copie e cassette
            MV.Macchina.leggi_registro(self, nome)              # partono dallo stesso valore

    def __del__(self):
        if getattr(self, 'm', None):
            self.so.m4_libera(self.m)
            self.m = None

    # accesso allo stato: il banco RTL ridefinisce le scritture per farle anche nella macchina
    def _reg(self, f, c, r):
        return self.so.m4_reg(self.m, f, c, r)

    def _mem(self, f, c, a):
        return self.so.m4_mem(self.m, f, c, a)

    def _cas(self, f, c, q):
        return self.so.m4_cas(self.m, f, c, q)

    def _j(self, _f):
        return self.so.m4_j(self.m)

    def _scrivi_reg(self, f, c, r, v):
        self.so.m4_scrivi_reg(self.m, f, c, r, v)

    def _scrivi_mem(self, f, c, a, v):
        self.so.m4_scrivi_mem(self.m, f, c, a, v)

    def _scrivi_cas(self, f, c, q, v):
        self.so.m4_scrivi_cas(self.m, f, c, q, v)

    def _scrivi_j(self, _f, v):
        self.so.m4_scrivi_j(self.m, v)

    def _numero_di_corsa(self):
        pass

    def _parole_ingressi(self, val):
        w = [self._parola_ingresso(val, *z) for z in self.voci_ing]
        return (ctypes.c_uint16 * max(1, len(w)))(*w)

    def _vcycle(self, ingressi):
        """un Vcycle del modello; `ingressi`: parole (ctypes) o None se fermi. Torna {(uscita, parola): valore}."""
        if self.so.m4_vcycle(self.m, ingressi):
            raise ErroreModello(self.so.m4_errore(self.m).decode())
        out = {}
        for i, voci in self.lotti_usc:
            self.so.m4_lotto(self.m, i, self.buf)
            out.update(zip(voci, self.buf))
        return out

    def corsa(self, N, ingressi=None, maschera=0, reattivo=None):
        p, j0 = self.p, self.j
        MV.esige(1 <= N < 1 << 32 and 0 <= maschera <= 0xFFFF and (not maschera or p.ferma), 'corsa: N o maschera sbagliati')
        self.fermi = ingressi is None and reattivo is None
        MV.esige(not self.fermi or self.pronti, 'ingressi fermi da scrivere prima della corsa (§5.5)')
        self.pronti = self.fermi or self.senza_ingressi
        self.corsa_n += 1
        self.so.m4_dimentica(self.m)
        uscite, k = {}, j0
        self.gruppi = []                                        # parole mandate, per il banco RTL
        while True:
            w = None if self.fermi else self._parole_ingressi(reattivo(k, uscite.get(k - 1)) if reattivo else ingressi(k))
            self.gruppi.append(w)
            uscite[k] = self._vcycle(w)
            self.parola = self.so.m4_parola(self.m)
            k += 1
            if k - j0 == N or p.ferma and self.parola & maschera:
                break
        if not p.ferma:
            self.parola = None
        self.fatti = k - j0
        self._dopo(N, ingressi, maschera, reattivo)
        return uscite

    def _dopo(self, N, ingressi, maschera, reattivo):
        """il banco RTL fa qui la stessa corsa."""
