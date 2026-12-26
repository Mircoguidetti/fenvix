"""Le macchine RTL v4 viste da Python (PROGETTO-core-v4.md §3): stessa interfaccia del modello C++ (`motore4.Macchina`), ma ogni
corsa la rifà anche l'RTL, con il confronto a ogni ciclo di `banco4.cpp`. Le scritture dell'host (depositi, ripristini,
ingressi fermi) vanno nel modello e, con la porta dell'host, nella macchina RTL.
"""
import ctypes
import fcntl
import os
import shutil
import subprocess
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, '..', 'modello'))
import carica4 as C4  # noqa: E402
import motore4  # noqa: E402

RADICE = os.path.normpath(os.path.join(QUI, '..'))
RTL = os.environ.get('FNX4_RTL', os.path.join(RADICE, 'rtl'))
FUORI = [os.path.normpath(os.path.join(RADICE, '..', x)) for x in
         ('n4-memoria/banco-diviso/rf_diviso_rete256_lutram.v', 'fase3/rtl/fnx_nodo.sv')]
NOSTRI = ['fnx4_alu.sv', 'fnx4_core.sv', 'fnx4_passo.sv', 'fnx4_raccolta.sv', 'fnx4_consegna.sv', 'fnx4_macchina.sv']
PARAMETRI = {'CP': 'CP', 'CN': 'CN', 'XF': 'XF', 'NLOT': 'NLOT', 'NAG': 'NAG', 'NRAC': 'NRAC', 'NCON': 'NCON', 'NRIGHE': 'NRIGHE',
             'DT': 'DT', 'SENZA_MEM': 'SENZA_MEM', 'HR': 'HR', 'LANE': 'LANE', 'LF': 'LF', 'SC': 'SC', 'LPC': 'LPC'}
CORSIA = [os.path.normpath(os.path.join(RADICE, '..', 'lane-circuit', 'rtl', x)) for x in ('fnx5_lane.sv', 'fnx5_crossing.sv')]      # only with LANE = 1
I, U32, U64, P, L64 = ctypes.c_int, ctypes.c_uint32, ctypes.c_uint64, ctypes.c_void_p, ctypes.c_int64
FUNZIONI = {'b4_nuovo': (P, [P, U64]), 'b4_errore_nuovo': (ctypes.c_char_p, []), 'b4_errore': (ctypes.c_char_p, [P]),
            'b4_libera': (None, [P]), 'b4_trasporto': (None, [P, I, I, I, ctypes.c_double, ctypes.c_double]),
            'b4_scritture': (I, [P, I, P, P, ctypes.c_long]), 'b4_memorie_a_zero': (I, [P]), 'b4_leggi': (I, [P, I, U32, P]),
            'b4_corsa': (I, [P, U32, U32, I, P, ctypes.c_long, ctypes.c_long, U32, L64]),
            'b4_passa': (I, [P, L64]), 'b4_azzera': (I, [P, L64]), 'b4_svuota': (I, [P]), 'b4_confronta': (I, [P, I]),
            'b4_comando': (I, [P, I, L64, I, U32, U64]), 'b4_comando_letto': (U64, [P, I, P]),
            'b4_errori_ammessi': (None, [P, I]), 'b4_solo_rtl': (I, [P, U32, L64]), 'b4_riempimento': (I, [P]), 'b4_conto': (L64, [P, I])}
CONTI = ('cicli', 'effetti', 'pause', 'cicli_pausa', 'lotti', 'letture_n1', 'vcycle', 'scambio_max', 'pausa_max')
MODI = {'fermi': 0, 'flusso': 1, 'reattivo': 2}
AVANZO = 6                      # gruppi di ingressi che l'host ha già calcolato oltre la fermata (corse a flusso)


class DifferenzaRTL(Exception):
    pass


def _esegui(cmd):
    if not shutil.which(cmd[0]):
        raise RuntimeError(f'{cmd[0]} non c\'è: prima `bash lab/rtl-fpga/installa.sh` e `source` del suo ambiente.sh')
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode:
        raise RuntimeError(f'{cmd[0]} fallito:\n{r.stdout[-3000:]}\n{r.stderr[-5000:]}')
    return r.stdout.strip()


_LIB = {}


def libreria(NX, NY, L, W, DP, limiti, rtl=None):
    """la libreria del banco per una configurazione, costruita una volta sola (un lucchetto per cartella)."""
    rtl = rtl or RTL
    sorgenti = [os.path.join(rtl, 'fnx4.vlt'), *FUORI, *(os.path.join(rtl, n) for n in NOSTRI)]
    if limiti.get('LANE'):
        for x in CORSIA:                                        # a copy next to the others wins: the planted faults put it there
            vicino = os.path.join(rtl, os.path.basename(x))
            sorgenti.append(vicino if os.path.exists(vicino) else x)
    par = dict(NX=NX, NY=NY, L=L, W=W, DP=DP, **{PARAMETRI[k]: v for k, v in limiti.items() if k in PARAMETRI})
    nome = '-'.join(f'{k}{v}' for k, v in par.items())
    chiave = motore4.sha(*sorgenti, os.path.join(QUI, 'banco4.cpp'), motore4.SORGENTE) + '-' + nome
    if chiave in _LIB:
        return _LIB[chiave]
    dove = os.path.join(motore4.CARTELLA, chiave)
    os.makedirs(dove, exist_ok=True)
    lib = os.path.join(dove, 'libbanco4.so')
    with open(os.path.join(dove, 'lucchetto'), 'w') as f:
        fcntl.flock(f, fcntl.LOCK_EX)
        if not os.path.exists(lib):
            obj = os.path.join(dove, 'obj')
            _esegui(['verilator', '--cc', '--build', '-j', '2', '--Mdir', obj, '--top-module', 'fnx4_macchina', '-Wno-fatal', '-Werror-USERFATAL',
                     '--x-assign', 'unique', '--x-initial', 'unique', *(f'-G{k}={v}' if k != 'SENZA_MEM' else f"-G{k}=2048'h{v:x}" for k, v in par.items()),
                     '-CFLAGS', '-fPIC -O2', *sorgenti])
            inc = os.path.join(_esegui(['verilator', '--getenv', 'VERILATOR_ROOT']), 'include')
            _esegui(['g++', '-std=c++17', '-O2', '-shared', '-fPIC', *(f'-DCFG_{k}={par[k]}' for k in ('NX', 'NY', 'L', 'W', 'CP', 'XF')),
                     f'-DCFG_SENZA_MEM="{par["SENZA_MEM"]:x}"', *(['-DCFG_ATTESA=5'] if par.get('HR') else []),
                     *([f'-DCFG_{k}={par[k]}' for k in ('LANE', 'LF', 'SC')] if par.get('LANE') else []),
                     '-I', obj, '-I', inc, '-I', os.path.join(inc, 'vltstd'), os.path.join(QUI, 'banco4.cpp'),
                     os.path.join(obj, 'Vfnx4_macchina__ALL.a'), os.path.join(obj, 'libverilated.a'), '-Wl,-Bsymbolic',
                     '-pthread', '-latomic', '-o', lib + '.tmp'])
            os.replace(lib + '.tmp', lib)
            shutil.rmtree(obj, ignore_errors=True)
    so = motore4.tipi(motore4.tipi(ctypes.CDLL(lib), motore4.FUNZIONI), FUNZIONI)
    _LIB[chiave] = so
    return so


class Macchina(motore4.Macchina):
    """ritardo: (minimo, massimo) cicli di ogni lotto e di ogni credito nel trasporto finto; sfalsa: cicli fra l'avvio di
    una FPGA e l'altra; pronta: probabilità che le due porte in uscita siano pronte."""

    def __init__(self, car, seme=0, ritardo=(1, 1), sfalsa=0, pronta=1.0, DP=2, corsa_n=0, rtl=None):
        p = car.p
        super().__init__(car, seme, libreria(p.NX, p.NY, p.L, p.W, DP, car.lim, rtl))
        self.b = self.so.b4_nuovo(self.m, seme)
        if not self.b:
            raise DifferenzaRTL(self.so.b4_errore_nuovo().decode())
        self.corsa_n, self.ritardo, self.sfalsa = corsa_n, ritardo, sfalsa
        self.so.b4_trasporto(self.b, *ritardo, sfalsa, pronta, pronta)
        self.carica()

    def __del__(self):
        if getattr(self, 'b', None):
            self.so.b4_libera(self.b)
            self.b = None
        super().__del__()

    def _bene(self, r):
        if r:
            raise DifferenzaRTL(self.so.b4_errore(self.b).decode('utf-8', 'replace'))

    def scrivi_host(self, f, coppie):
        n = len(coppie)
        self._bene(self.so.b4_scritture(self.b, f, (U32 * n)(*[a for a, _d in coppie]), (U64 * n)(*[d for _a, d in coppie]), n))

    def leggi_host(self, f, a):
        d = U64()
        self._bene(self.so.b4_leggi(self.b, f, a, ctypes.byref(d)))
        return d.value

    def carica(self):
        for f in range(self.p.F):
            self.car.controlla_misure(lambda a, f=f: self.leggi_host(f, a))
            self.scrivi_host(f, self.car.scritture(f, self.corsa_n))
        self._bene(self.so.b4_confronta(self.b, 0))

    # scritture dell'host: nel modello e nell'RTL
    def _scrivi_reg(self, f, c, r, v):
        super()._scrivi_reg(f, c, r, v)
        self.scrivi_host(f, [(C4.a_core(c, C4.SP_REG, r), v)])

    def _scrivi_mem(self, f, c, a, v):
        super()._scrivi_mem(f, c, a, v)
        self.scrivi_host(f, [(C4.a_core(c, C4.SP_MEM, a), v)])

    def _scrivi_cas(self, f, c, q, v):
        super()._scrivi_cas(f, c, q, v)
        self.scrivi_host(f, [(C4.a_core(c, C4.SP_CTL, C4.CTL_CAS + q), v)])

    def _scrivi_j(self, f, v):
        super()._scrivi_j(f, v)
        self.scrivi_host(f, [(C4.a_macchina(C4.Z_REG, C4.M_J), v & 0xFFFFFFFF)])

    def _numero_di_corsa(self):
        for f in range(self.p.F):
            self.scrivi_host(f, [(C4.a_macchina(C4.Z_REG, C4.M_CORSA), self.corsa_n & 0xFFFF)])

    def _dopo(self, N, ingressi, maschera, reattivo):
        g = list(self.gruppi)
        if ingressi:                                            # l'host non sa dove il motore si fermerà
            g += [self._parole_ingressi(ingressi(self.j + i)) for i in range(min(N - self.fatti, AVANZO))]
        modo = 'reattivo' if reattivo else 'flusso' if ingressi else 'fermi'
        n = len(self.voci_ing)
        w = (ctypes.c_uint16 * max(1, n * len(g)))(*[x for y in g if y is not None for x in y[:n]]) if n and modo != 'fermi' else None
        limite = 200 + 20 * (self.ritardo[1] + self.sfalsa + self.p.L + self.p.hmax) + self.p.vcpl
        limite += 4 * sum(len(self.car.consegna[f]) + len(self.car.raccolta[f]) for f in range(self.p.F))
        self._bene(self.so.b4_corsa(self.b, N, maschera, MODI[modo] if w else 0 if modo == 'fermi' else MODI[modo], w, len(g) if w else 0, n,
                                    self.corsa_n & 0xFFFF, limite))

    def passa(self, cicli):
        self._bene(self.so.b4_passa(self.b, cicli))

    def svuota(self):
        self._bene(self.so.b4_svuota(self.b))

    def confronta_n1(self):
        self._bene(self.so.b4_confronta(self.b, 1))

    def ricarica(self):
        """§5.6 del contratto: a trasporto vuoto si riscrive tutto, qui e nel modello."""
        self.svuota()
        a = super()
        for (f, c), k in self.p.core.items():
            v, cas = dict(k['init']), dict(k['cassetta'])
            for r in range(self.p.R):
                a._scrivi_reg(f, c, r, v.get(r, 0))
            for q in range(self.car.lim['CP']):
                a._scrivi_cas(f, c, 2 * q, cas.get(q, 0))
                a._scrivi_cas(f, c, 2 * q + 1, 0)
            for x in range(self.p.W):
                a._scrivi_mem(f, c, x, 0)
        a._scrivi_j(0, 0)
        self.pronti = self.senza_ingressi
        self.carica()

    def azzera(self, cicli):
        """reset in mezzo a una corsa del solo RTL, dopo `cicli` cicli; poi un caricamento intero."""
        self.svuota()
        self._bene(self.so.b4_azzera(self.b, cicli))
        self.ricarica()

    def errori_ammessi(self, si):
        self.so.b4_errori_ammessi(self.b, int(si))

    def solo_rtl(self, N):
        """una corsa del solo RTL, senza confronti: dopo, la macchina non serve più (per le prove dei segnali di errore)."""
        self._bene(self.so.b4_solo_rtl(self.b, N, 100000))

    def riempimento_max(self):
        return self.so.b4_riempimento(self.b)

    def comando(self, f, fra, scrive, a, d=0):
        return self.so.b4_comando(self.b, f, fra, int(scrive), a, d)

    def letto(self, i):
        fatto = I()
        v = self.so.b4_comando_letto(self.b, i, ctypes.byref(fatto))
        return v if fatto.value else None

    @property
    def conti(self):
        return {n: self.so.b4_conto(self.b, i) for i, n in enumerate(CONTI)}
