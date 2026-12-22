"""La CL della fase 3 (P9) vista da Python, con la stessa interfaccia di `rtl.py` e `modello/veloce.py`.

`Macchina(prog)` costruisce (una volta per configurazione) la libreria di `banco_cl.cpp`: Verilator su `fnx_cl.sv`
(con dentro fnx_macchina così com'è), la shell finta (`piattaforma_cl.cpp`) e il programma dell'host
(`../host/fnx_host.c`). A ogni `vcycle()` il modello fa un Vcycle e l'host lo fa fare alla CL solo attraverso OCL e
PCIS; il banco confronta come `rtl.py` (ciclo per ciclo e tutto lo stato) e in più legge tutto lo stato con XDMA.

Uso: `m = rtl_cl.Macchina(prog, seme=1); m.scrivi_ingressi({...}); stato = m.vcycle()`.
"""
import ctypes
import hashlib
import os
import shutil
import subprocess

import rtl
from rtl import DifferenzaRTL, NonAdatto, ErroreModello, veloce, esporta  # noqa: F401

QUI = rtl.QUI
HOST = os.path.join(rtl.FASE3, 'host')
SORGENTI_RTL = rtl.SORGENTI_RTL + [os.path.join(rtl.RTL, 'fnx_cl.sv')]
BANCO_CPP = os.path.join(QUI, 'banco_cl.cpp')
FINTA_CPP = os.path.join(QUI, 'piattaforma_cl.cpp')
HOST_C = os.path.join(HOST, 'fnx_host.c')
INTESTAZIONI = [os.path.join(QUI, 'piattaforma_cl.h'), os.path.join(HOST, 'fnx_host.h'),
                os.path.join(HOST, 'fnx_cl_mappa.h'), os.path.join(HOST, 'piattaforma.h')]
CARTELLA = os.environ.get('FNXR_CARTELLA', os.path.join(QUI, 'costruito'))
OPZIONI = rtl.OPZIONI


def costruisci(NX, NY, L, W, senza_mem=()):
    senza_mem = tuple(sorted(set(senza_mem)))
    sha_mod = veloce.sha_sorgente()
    tutti = SORGENTI_RTL + [BANCO_CPP, FINTA_CPP, HOST_C] + INTESTAZIONI
    etichetta = hashlib.sha256((rtl._sha(tutti) + sha_mod + OPZIONI + repr((NX, NY, L, W, senza_mem))).encode()
                               ).hexdigest()[:16]
    dove = os.path.join(CARTELLA, f'cl-{etichetta}')
    lib = os.path.join(dove, 'libbanco_cl.so')
    if not os.path.exists(lib):
        obj = os.path.join(dove, f'obj-{os.getpid()}')
        os.makedirs(obj, exist_ok=True)
        maschera = (1 << 2048) - 1
        for c in senza_mem:
            maschera &= ~(1 << c)
        cfg = [f'-DCFG_NX={NX}', f'-DCFG_NY={NY}', f'-DCFG_L={L}', f'-DCFG_W={W}']
        if senza_mem:
            cfg.append('-DCFG_SENZA_MEM=' + ','.join(map(str, senza_mem)))
        cmd = ['verilator', '--cc', '--build', '-j', '2', '--Mdir', obj, '--top-module', 'fnx_cl',
               '-Wno-fatal', '--x-assign', '0', '--x-initial', '0', f'-GNX={NX}', f'-GNY={NY}', f'-GL={L}',
               f'-GW={W}', f"-GMEM_MASK=2048'h{maschera:x}", '-CFLAGS', f'-fPIC {OPZIONI}', *SORGENTI_RTL]
        r = subprocess.run(cmd, capture_output=True, text=True)
        if r.returncode:
            raise RuntimeError(f'Verilator fallito:\n{r.stdout[-3000:]}\n{r.stderr[-3000:]}')
        root = subprocess.run(['verilator', '--getenv', 'VERILATOR_ROOT'], capture_output=True, text=True).stdout.strip()
        inc = ['-I', rtl.MOD, '-I', obj, '-I', QUI, '-I', HOST, '-I', os.path.join(os.path.dirname(HOST_C)),
               '-I', os.path.join(root, 'include'), '-I', os.path.join(root, 'include', 'vltstd')]
        host_o = os.path.join(obj, 'fnx_host.o')
        r = subprocess.run(['gcc', '-std=c11', *OPZIONI.split(), '-fPIC', '-Wall', '-Wextra', '-Werror', '-I', HOST,
                            '-c', HOST_C, '-o', host_o], capture_output=True, text=True)
        if r.returncode:
            raise RuntimeError(f'compilazione dell\'host fallita:\n{r.stderr[-5000:]}')
        tmp = lib + f'.{os.getpid()}.tmp'
        cmd = ['g++', '-std=c++17', *OPZIONI.split(), '-shared', '-fPIC', f'-DSORGENTE_SHA="{sha_mod}"', *cfg, *inc,
               BANCO_CPP, FINTA_CPP, host_o, os.path.join(obj, 'Vfnx_cl__ALL.a'), os.path.join(obj, 'libverilated.a'),
               '-Wl,-Bsymbolic', '-pthread', '-latomic', '-o', tmp]
        r = subprocess.run(cmd, capture_output=True, text=True)
        if r.returncode:
            raise RuntimeError(f'compilazione del banco fallita:\n{r.stderr[-5000:]}')
        os.replace(tmp, lib)
        shutil.rmtree(obj, ignore_errors=True)
    so = ctypes.CDLL(lib)
    veloce.tipi(so, sha_mod, lib)
    V, I, U, UL, ULL, L_, P = (ctypes.c_void_p, ctypes.c_int, ctypes.c_uint, ctypes.c_ulong, ctypes.c_ulonglong,
                               ctypes.c_long, ctypes.POINTER)
    def t(nome, ris, *arg):
        f = getattr(so, nome)
        f.restype = ris
        f.argtypes = list(arg)
    t('br_config', ctypes.c_char_p)
    t('br_nuovo', V, V, ctypes.c_char_p, I, I, ULL)
    t('br_errore_nuovo', ctypes.c_char_p)
    t('br_libera', None, V)
    t('br_vcycle', I, V)
    t('br_confronta_n1', I, V)
    t('br_foto_n', L_, V)
    t('br_foto', I, V, V)
    t('br_ripristina', I, V, V)
    t('br_errore', ctypes.c_char_p, V)
    t('br_cicli_rtl', L_, V)
    t('br_letture_n1', L_, V)
    t('br_leggi', ctypes.c_longlong, V, I, U)
    t('br_scrivi', I, V, I, U, ULL)
    t('br_tick', None, V, I, L_)
    t('br_finta', None, P(L_))
    t('br_finta_errore', ctypes.c_char_p)
    t('br_finta_azzera', None)
    t('br_finta_opzioni', None, ULL, I)
    t('br_durata', L_, V, I, I)
    t('br_azzera_durata', None, V, I)
    t('br_reset', None, V, I, I)
    t('br_forza', None, I, I)
    t('br_limite', None, L_)
    t('br_perdi_bar4', None, I)
    t('br_canali', I, I, L_, ULL, ULL, P(ctypes.c_uint64), P(ctypes.c_uint64), P(L_))
    t('br_durante', None, V, I)
    t('br_durante_ris', I, V, I)
    t('br_cicli_f', L_, I)
    # piattaforma e host, per le prove dirette
    u32, u64 = ctypes.c_uint32, ctypes.c_uint64
    t('pf_scegli', I, I)
    t('pf_ocl_scrivi', I, u32, u32)
    t('pf_ocl_leggi', I, u32, P(u32))
    t('pf_bar4_scrivi', I, u64, V, ctypes.c_size_t)
    t('pf_bar4_leggi32', I, u64, P(u32))
    t('pf_dma', I, I, V, ctypes.c_size_t, u64)
    t('pf_ns', u64)
    t('fnxh_scrivi', I, I, u32, u64)
    t('fnxh_leggi', I, I, u32, P(u64))
    t('fnxh_macch_scrivi', I, I, I, u32)
    t('fnxh_macch_leggi', I, I, I, P(u32))
    t('fnxh_scrivi_blocco', I, I, u32, V, ctypes.c_size_t)
    t('fnxh_leggi_blocco', I, I, u32, V, ctypes.c_size_t)
    t('fnxh_scrivi_bar4', I, I, u32, V, ctypes.c_size_t, u64)
    t('fnxh_avvia', I, I, P(u32))
    t('fnxh_aspetta', I, I, u32, u64)
    t('fnxh_vcycle', I, I, u64)
    t('fnxh_xsend', I, I, I, V, ctypes.c_size_t, P(ctypes.c_size_t))
    t('fnxh_errori', I, I, P(u32), P(u32))
    t('fnxh_carica_core', I, I, I, V, ctypes.c_size_t, V, V, ctypes.c_size_t)
    del UL
    return so


_LIBRERIE = {}


def libreria(NX, NY, L, W, senza_mem=()):
    k = (NX, NY, L, W, tuple(sorted(set(senza_mem))))
    if k not in _LIBRERIE:
        _LIBRERIE[k] = costruisci(*k)
    return _LIBRERIE[k]


class Macchina(rtl.Macchina):
    """come rtl.Macchina, ma l'host passa dalla CL (OCL e PCIS) con la shell finta"""

    def __init__(self, prog, ogni_n1=1, senza_mem=(), seme=1, ogni_dma=1):
        if prog.isa != 2 or prog.R != rtl.R or prog.Rn != rtl.RN or prog.L < 3:
            raise NonAdatto(f'il core RTL ha R = {rtl.R} e Rn = {rtl.RN} (ISA v2): programma isa {prog.isa}, '
                            f'R {prog.R}, Rn {prog.Rn}, L {prog.L}')
        so = libreria(prog.NX, prog.NY, prog.L, prog.W, senza_mem)
        self._so_banco = so
        self.p = prog
        self.so = so
        self.indice = {fc: i for i, fc in enumerate(prog.core)}
        self.h = so.fnxm_carica(esporta.testo(prog).encode())
        if not self.h:
            raise ErroreModello(so.fnxm_errore_caricamento().decode())
        self.b = so.br_nuovo(self.h, rtl.parole(prog).encode(), ogni_n1, ogni_dma, seme)
        if not self.b:
            testo = so.br_errore_nuovo().decode('utf-8', 'surrogatepass')
            so.fnxm_libera(self.h)
            self.h = None
            raise DifferenzaRTL(testo)
        self.V = rtl._RegistriRTL(self, 'v')
        self.C = rtl._RegistriRTL(self, 'c')
        self.k = 0
        self.rotta = None
        self.scritti = set()
        self.n_stato = so.fnxm_parole_stato(self.h)
        self.buf = (ctypes.c_uint16 * max(1, self.n_stato))()

    def comando_in_corsa(self, *a, **k):
        raise NotImplementedError('nella CL: test_cl.py lo prova con fnxh_* e pf_*')

    def finta(self):
        """(transazioni, cicli massimi dall'invio, oltre 8 µs, errori di protocollo) della shell finta"""
        x = (ctypes.c_long * 4)()
        self.so.br_finta(x)
        return tuple(x)
