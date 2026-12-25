"""FERMO dal 24/12/2026, con prove_cl4.py, che era il solo a usarlo: la CL di oggi si prova con lab/rtl-fpga/cl-v4-exchange/bench/cl_cores.py.

La CL con il core v4 e l'anello, vista da Python (PIANO-sintesi-v4.md §3.1).

`Macchina` è il modello C++ della v4 (`core-v4/modello/motore4.py`) che fa rifare ogni corsa anche alla CL, solo attraverso
OCL e PCIS, con la shell finta e l'host in C della fase 3. Dopo ogni corsa: stato 0, nessun errore (macchina e CL), stesso j,
stessa parola della fermata. `confronta()` legge tutto lo stato della FPGA 0 con XDMA.
"""
import ctypes
import fcntl
import os
import re
import shutil
import subprocess
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
RADICE = os.path.normpath(os.path.join(QUI, '..', '..', '..', '..'))
CORE4, FASE3 = (os.path.join(RADICE, 'lab', 'rtl-fpga', x) for x in ('core-v4', 'fase3'))
sys.path[:0] = [os.path.join(CORE4, 'modello')]
import carica4 as C4  # noqa: E402
import motore4  # noqa: E402

CARTELLA = os.environ.get('FNX4CL_CARTELLA', os.path.join(QUI, '..', 'costruito'))
MIO_RTL = os.environ.get('FNX4CL_RTL', os.path.join(QUI, '..', 'rtl'))      # guasti_cl4.py ne usa una copia con un guasto
BANCO_CPP = os.path.join(QUI, 'banco_cl4.cpp')
FINTA = os.path.join(FASE3, 'banco', 'piattaforma_cl.cpp')
HOST = os.path.join(FASE3, 'host')
DT, DP = 2, 3                                                   # come fnx4_per_cl.sv; `controlla_misure` li rilegge dal circuito
Z_ANELLO, AN_FRENO, AN_RIGHE, AN_HOST, AN_PIENA = 6, 0, 1, 2, 3
U32, U64, I, P, N_ = ctypes.c_uint32, ctypes.c_uint64, ctypes.c_int, ctypes.POINTER, ctypes.c_size_t


class DifferenzaCL(Exception):
    pass


def sorgenti():
    out = [os.path.join(RADICE, x.strip()) for x in open(os.path.join(QUI, '..', 'sorgenti.txt')) if x.strip() and x[0] != '#']
    mio = lambda x: os.path.join(MIO_RTL, os.path.basename(x))  # la copia con il guasto ha anche il file del core cambiato
    return [mio(x) if os.path.dirname(x).endswith('core-v4-shell/rtl') or os.path.exists(mio(x)) else x for x in out]


def _con_fila(percorso, fila):
    testo, vero = open(percorso).read(), 'parameter int FILA = 5 '
    assert testo.count(vero) == 1
    nuovo = os.path.join(CARTELLA, f'{motore4.sha(percorso)}-fila{fila}', os.path.basename(percorso))
    os.makedirs(os.path.dirname(nuovo), exist_ok=True)
    with open(f'{nuovo}.{os.getpid()}', 'w') as f:
        f.write(testo.replace(vero, f'parameter int FILA = {fila} '))
    os.replace(f.name, nuovo)
    return nuovo


def _esegui(cmd):
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode:
        raise RuntimeError(f'{cmd[0]} fallito:\n{r.stdout[-3000:]}\n{r.stderr[-5000:]}')
    return r.stdout.strip()


def libreria(NX, NY, L, W, senza_mem=0, fila=5):
    """`fila`: log2 dei posti delle file dell'anello; con 2 si riempiono con pochi lotti (il testo del modulo cambia solo in quel numero)."""
    par = dict(NX=NX, NY=NY, L=L, W=W, MEM_MASK=~senza_mem & (1 << 2048) - 1)
    sv = [os.path.join(CORE4, 'rtl', 'fnx4.vlt'), *sorgenti()]
    if fila != 5:
        sv = [_con_fila(x, fila) if x.endswith('fnx4_anello.sv') else x for x in sv]
    nome = motore4.sha(*sv, BANCO_CPP, FINTA, *(os.path.join(HOST, x) for x in sorted(os.listdir(HOST)) if x.endswith(('.c', '.h'))))
    dove = os.path.join(CARTELLA, f'{nome}-{NX}x{NY}-L{L}-W{W}-S{senza_mem:x}')
    os.makedirs(dove, exist_ok=True)
    lib = os.path.join(dove, 'libcl4.so')
    with open(os.path.join(dove, 'lucchetto'), 'w') as f:
        fcntl.flock(f, fcntl.LOCK_EX)
        if not os.path.exists(lib):
            obj = os.path.join(dove, 'obj')
            _esegui(['verilator', '--cc', '--build', '-j', '2', '--Mdir', obj, '--top-module', 'fnx_cl', '-Wno-fatal', '-Werror-USERFATAL',
                     '--x-assign', 'unique', '--x-initial', 'unique',
                     *(f'-G{k}={v}' if k != 'MEM_MASK' else f"-G{k}=2048'h{v:x}" for k, v in par.items()), '-CFLAGS', '-fPIC -O2', *sv])
            inc = os.path.join(_esegui(['verilator', '--getenv', 'VERILATOR_ROOT']), 'include')
            _esegui(['gcc', '-std=c11', '-O2', '-fPIC', '-I', HOST, '-c', os.path.join(HOST, 'fnx_host.c'), '-o', os.path.join(obj, 'fnx_host.o')])
            _esegui(['g++', '-std=c++17', '-O2', '-shared', '-fPIC', '-I', obj, '-I', HOST, '-I', os.path.dirname(FINTA), '-I', inc,
                     '-I', os.path.join(inc, 'vltstd'), BANCO_CPP, FINTA, os.path.join(obj, 'fnx_host.o'),
                     os.path.join(obj, 'Vfnx_cl__ALL.a'), os.path.join(obj, 'libverilated.a'), '-Wl,-Bsymbolic', '-pthread', '-latomic', '-o', lib + '.tmp'])
            os.replace(lib + '.tmp', lib)
            shutil.rmtree(obj, ignore_errors=True)
    so = ctypes.CDLL(lib)
    for nome, r, a in (('cl4_nuova', I, [I, I]), ('cl4_reset', None, []), ('cl4_passa', None, [ctypes.c_long]), ('cl4_errore', ctypes.c_char_p, []),
                       ('cl4_protocollo', ctypes.c_long, []), ('fnxh_scrivi', I, [I, U32, U64]), ('fnxh_leggi', I, [I, U32, P(U64)]),
                       ('fnxh_macch_scrivi', I, [I, I, U32]), ('fnxh_macch_leggi', I, [I, I, P(U32)]),
                       ('fnxh_scrivi_blocco', I, [I, U32, P(U64), N_]), ('fnxh_leggi_blocco', I, [I, U32, P(U64), N_]),
                       ('fnxh_errori', I, [I, P(U32), P(U32)])):
        getattr(so, nome).restype, getattr(so, nome).argtypes = r, a
    return so


def _da_solo(nome, sv, cpp, modulo, par, seme, cicli):
    """costruisce una volta un banco in C++ con dentro solo `modulo` e lo lancia: i conti che stampa, o l'errore."""
    cpp = os.path.join(QUI, cpp)
    dove = os.path.join(CARTELLA, f'{nome}-{motore4.sha(*sv, cpp)}')
    os.makedirs(dove, exist_ok=True)
    prog = os.path.join(dove, f'V{modulo}')
    with open(os.path.join(dove, 'lucchetto'), 'w') as f:
        fcntl.flock(f, fcntl.LOCK_EX)
        if not os.path.exists(prog):
            _esegui(['verilator', '--cc', '--exe', '--build', '-j', '2', '--Mdir', dove, '--top-module', modulo, '-Wno-fatal', '--x-assign', 'unique', '--x-initial', 'unique', *par, *sv, cpp])
    r = subprocess.run([prog, str(seme), str(cicli)], capture_output=True, text=True)
    if r.returncode:
        raise DifferenzaCL(f'{nome} da solo: {r.stdout.strip()}')
    return [int(x) for x in re.findall(r'\d+', r.stdout)]


def anello(seme, cicli):
    """l'anello da solo, con righe e crediti a caso (banco_anello.cpp): (righe, righe per l'host, crediti, cicli con la fila
    delle righe piena, cicli con quella dei crediti piena)."""
    return _da_solo('anello', [os.path.join(MIO_RTL, 'fnx4_anello.sv')], 'banco_anello.cpp', 'fnx4_anello', [], seme, cicli)


def porta(seme, cicli):
    """la porta dell'host da sola, con un core (banco_porta.cpp): (letture, avvii, comandi dopo l'avvio rifiutati, presi, reset)."""
    sv = [os.path.join(CORE4, 'rtl', 'fnx4.vlt'), *(x for x in sorgenti() if not x.endswith('fnx4_cl.sv'))]
    return _da_solo('porta', sv, 'banco_porta.cpp', 'fnx_macchina', ['-GNX=1', '-GNY=1', '-GL=4', '-GW=64'], seme, cicli)


class CL:
    """la CL e basta: scritture e letture della porta dell'host, corse."""

    def __init__(self, so, seme):
        self.so = so
        self._bene(so.cl4_nuova(seme % 0x7FFFFFFF + 1, seme % 2), 'apertura')

    def _bene(self, e, cosa):
        if e or self.so.cl4_protocollo():
            raise DifferenzaCL(f'{cosa}: errore {e} dell\'host, {self.so.cl4_errore().decode("utf-8", "replace")}')

    def scrivi(self, a, d):
        self._bene(self.so.fnxh_scrivi(0, a, d), f'scrittura {a:#x}')

    def leggi(self, a):
        d = U64()
        self._bene(self.so.fnxh_leggi(0, a, ctypes.byref(d)), f'lettura {a:#x}')
        return d.value

    def reg(self, k):
        d = U32()
        self._bene(self.so.fnxh_macch_leggi(0, k, ctypes.byref(d)), f'registro {k}')
        return d.value

    def scrivi_reg(self, k, v):
        self._bene(self.so.fnxh_macch_scrivi(0, k, v), f'registro {k}')

    def scrivi_tutto(self, coppie):
        """scritture in ordine: quelle con indirizzi di fila vanno insieme con XDMA, le altre una per una con l'OCL."""
        i = 0
        while i < len(coppie):
            j = i + 1
            while j < len(coppie) and coppie[j][0] == coppie[j - 1][0] + 1:
                j += 1
            if j - i >= 4:
                self._bene(self.so.fnxh_scrivi_blocco(0, coppie[i][0], (U64 * (j - i))(*[d for _a, d in coppie[i:j]]), j - i), f'blocco {coppie[i][0]:#x}')
            else:
                for a, d in coppie[i:j]:
                    self.scrivi(a, d)
            i = j

    def blocco(self, a, n):
        d = (U64 * n)()
        self._bene(self.so.fnxh_leggi_blocco(0, a, d, n), f'lettura del blocco {a:#x}')
        return list(d)

    def errori(self):
        m, c = U32(), U32()
        self._bene(self.so.fnxh_errori(0, ctypes.byref(m), ctypes.byref(c)), 'errori')
        return m.value, c.value

    def corsa(self, numero, N, maschera, letture=200000):
        self.scrivi_reg(C4.M_N, N)
        self.scrivi_reg(C4.M_MASCHERA, maschera)
        self.scrivi_reg(C4.M_FERMI, 1)
        self.scrivi_reg(C4.M_AVVIO, numero)
        for _ in range(letture):
            if not self.reg(C4.M_STATO):
                return
        raise DifferenzaCL(f'la corsa non finisce: stato {self.reg(C4.M_STATO)}, j {self.reg(C4.M_J)}, t {self.reg(C4.M_CICLO)}, errori {self.errori()}')

    def anello(self, k, v=None):
        a = C4.a_macchina(Z_ANELLO, k)
        return self.leggi(a) if v is None else self.scrivi(a, v)


class Macchina(motore4.Macchina):
    """il modello; quello che tocca la FPGA 0 va anche nella CL."""

    def __init__(self, car, seme=0, freno=0, senza_mem=0, fila=5):
        p = car.p
        self.cl = None
        super().__init__(car, seme)
        self.cl = cl = CL(libreria(p.NX, p.NY, p.L, p.W, senza_mem, fila), seme)
        misure = car.controlla_misure(cl.leggi)
        assert misure['DP'] == DP and misure['DT'] == DT, misure
        cl.scrivi_tutto(scritture(car))
        cl.anello(AN_FRENO, freno)

    def _anche(self, f, a, v):
        if f == 0 and self.cl:
            self.cl.scrivi(a, v)

    def _scrivi_reg(self, f, c, r, v):
        super()._scrivi_reg(f, c, r, v)
        self._anche(f, C4.a_core(c, C4.SP_REG, r), v)

    def _scrivi_mem(self, f, c, a, v):
        super()._scrivi_mem(f, c, a, v)
        self._anche(f, C4.a_core(c, C4.SP_MEM, a), v)

    def _scrivi_cas(self, f, c, q, v):
        super()._scrivi_cas(f, c, q, v)
        self._anche(f, C4.a_core(c, C4.SP_CTL, C4.CTL_CAS + q), v)

    def _dopo(self, N, ingressi, maschera, reattivo):
        assert self.fermi, 'con l\'anello gli ingressi sono fermi: nessuno li manda'
        cl = self.cl
        cl.corsa(self.corsa_n & 0xFFFF, N, maschera)
        if cl.errori() != (0, 0):
            raise DifferenzaCL(f'errori accesi (macchina, CL): {cl.errori()}')
        if cl.reg(C4.M_J) != self.j:
            raise DifferenzaCL(f'j = {cl.reg(C4.M_J)}, il modello {self.j}')
        if self.p.ferma and cl.reg(C4.M_PAROLA) != self.parola:
            raise DifferenzaCL(f'parola della fermata {cl.reg(C4.M_PAROLA):#x}, il modello {self.parola:#x}')

    def svuota(self):
        """tutti i crediti tornati."""
        for i in range(len(self.car.partenze[0])):
            for _ in range(2000):
                if not self.cl.leggi(C4.a_macchina(C4.Z_PARTENZE, 2 * i)):
                    break
            else:
                raise DifferenzaCL(f'lotto in partenza {i}: il credito non torna')

    def confronta(self):
        p, cl, n = self.p, self.cl, 0
        for c in range(p.NX * p.NY):
            for r, w in enumerate(cl.blocco(C4.a_core(c, C4.SP_REG, 0), p.R)):
                if w != self._reg(0, c, r):
                    raise DifferenzaCL(f'core {c} registro {r}: CL {w:#x}, modello {self._reg(0, c, r):#x}')
            if not self.car.lim['SENZA_MEM'] >> c & 1:
                for a, w in enumerate(cl.blocco(C4.a_core(c, C4.SP_MEM, 0), p.W)):
                    if w != self._mem(0, c, a):
                        raise DifferenzaCL(f'core {c} memoria {a}: CL {w:#x}, modello {self._mem(0, c, a):#x}')
                n += p.W
            n += p.R
        for x in p.lotti:                                       # cassette: contano i posti dello stato, nella copia di j (ISA §6.2)
            if x['a'] == 0 and x['tipo'] == 'stato':
                for z in x['voci']:
                    for c, posto in z['posti']:
                        q = 2 * posto + (self.j & 1)
                        w = cl.leggi(C4.a_core(c, C4.SP_CTL, C4.CTL_CAS + q))
                        if w != self._cas(0, c, q):
                            raise DifferenzaCL(f'core {c} cassetta {q}: CL {w:#x}, modello {self._cas(0, c, q):#x}')
                        n += 1
        return n


def scritture(car, corsa=0):
    """il caricamento della FPGA 0, con il numero locale nelle partenze verso l'host: è quello che l'anello rimanda come credito."""
    out = dict(car.scritture(0, corsa))
    for i, x in enumerate(car.partenze[0]):
        if car.p.lotti[x.globale]['a'] == 'host':
            out[C4.a_macchina(C4.Z_PARTENZE, 2 * i + 1)] = C4.HOST | i << 8
    return sorted(out.items())


def macchina(doc, istr, seme=0, freno=0, senza_mem=0, fila=5):
    return Macchina(C4.Caricatore(doc, istr, dict(DT=DT, SENZA_MEM=senza_mem)), seme, freno, senza_mem, fila)
