"""Modello C++ del motore visto da Python, con la stessa interfaccia di `motore/modello_rif.py` (MODELLO-CPP.md §2).

`Programma`, `ErroreModello` e `scrivi_file` sono quelli di modello_rif (il caricamento e i controlli del documento
restano in Python); `Macchina` esporta il programma nel formato `.fnxm` quando nasce ed esegue i Vcycle nella
libreria C++ `libmotore.so`, che si compila da sola con g++ quando manca o non è del sorgente di oggi (la libreria
porta lo sha256 di motore.cpp con cui è nata).

Uso: come modello_rif (`m = Macchina(prog); m.scrivi_ingressi({...}); stato = m.vcycle()`).
"""
import collections.abc
import ctypes
import hashlib
import os
import subprocess
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)                     # fase 3: tutti i moduli nella stessa cartella
import modello_rif  # noqa: E402
from modello_rif import ErroreModello, Programma, intero, scrivi_file  # noqa: E402,F401
import esporta  # noqa: E402

M16 = 0xFFFF
SORGENTE = os.path.join(QUI, 'motore.cpp')
CARTELLA = os.environ.get('FNXM_CARTELLA', os.path.join(QUI, 'costruito'))
OPZIONI = os.environ.get('FNXM_OPZIONI', '-O2')        # le prove con i controlli di memoria: '-O1 -g -fsanitize=...'


def sha_sorgente(percorso=SORGENTE):
    with open(percorso, 'rb') as f:
        return hashlib.sha256(f.read()).hexdigest()


def costruisci(percorso=SORGENTE, cartella=CARTELLA, opzioni=OPZIONI):
    """compila motore.cpp in una libreria condivisa (una per sorgente e opzioni) e la carica."""
    sha = sha_sorgente(percorso)
    os.makedirs(cartella, exist_ok=True)
    etichetta = hashlib.sha256((sha + opzioni).encode()).hexdigest()[:16]
    lib = os.path.join(cartella, f'libmotore-{etichetta}.so')
    if not os.path.exists(lib):
        tmp = lib + f'.{os.getpid()}.tmp'
        cmd = ['g++', '-std=c++17', *opzioni.split(), '-shared', '-fPIC', f'-DSORGENTE_SHA="{sha}"', percorso, '-o', tmp]
        r = subprocess.run(cmd, capture_output=True, text=True)
        if r.returncode:
            raise RuntimeError(f'compilazione di motore.cpp fallita:\n{r.stderr}')
        os.replace(tmp, lib)
    so = ctypes.CDLL(lib)
    return tipi(so, sha, lib)


def tipi(so, sha, lib):
    """tipi delle funzioni fnxm_* (anche per la libreria del banco RTL della fase 3, che include motore.cpp)."""
    so.fnxm_sorgente.restype = ctypes.c_char_p
    if so.fnxm_sorgente().decode() != sha:              # una libreria vecchia non gira mai in silenzio
        raise RuntimeError(f'{lib} non è del sorgente di oggi')
    so.fnxm_carica.restype = ctypes.c_void_p
    so.fnxm_carica.argtypes = [ctypes.c_char_p]
    so.fnxm_carica_images.restype = ctypes.c_void_p
    so.fnxm_carica_images.argtypes = [ctypes.c_char_p]
    so.fnxm_errore_caricamento.restype = ctypes.c_char_p
    so.fnxm_libera.argtypes = [ctypes.c_void_p]
    so.fnxm_vcycle.argtypes = [ctypes.c_void_p]
    so.fnxm_errore.restype = ctypes.c_void_p             # letto con la lunghezza: un nome può contenere NUL
    so.fnxm_errore.argtypes = [ctypes.c_void_p]
    so.fnxm_errore_lunghezza.restype = ctypes.c_long
    so.fnxm_errore_lunghezza.argtypes = [ctypes.c_void_p]
    for n in ('fnxm_leggi_v', 'fnxm_leggi_c'):
        getattr(so, n).argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_int]
    for n in ('fnxm_scrivi_v', 'fnxm_scrivi_c'):
        getattr(so, n).argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_int, ctypes.c_int]
    so.fnxm_parole_stato.restype = ctypes.c_long
    so.fnxm_parole_stato.argtypes = [ctypes.c_void_p]
    so.fnxm_stato.argtypes = [ctypes.c_void_p, ctypes.c_void_p]
    so.fnxm_solo_veloce.argtypes = [ctypes.c_void_p]
    so.fnxm_traccia_attiva.argtypes = [ctypes.c_void_p, ctypes.c_int]
    so.fnxm_traccia_n.restype = ctypes.c_long
    so.fnxm_traccia_n.argtypes = [ctypes.c_void_p]
    so.fnxm_traccia.argtypes = [ctypes.c_void_p, ctypes.c_void_p]
    return so


def costruisci_corri():
    """compila corri.cpp (copia di `fase2/modello/prova_rocket_cpp.costruisci_corri`, qui per la fase 3)."""
    sha = sha_sorgente()
    corri_cpp = os.path.join(QUI, 'corri.cpp')
    etichetta = hashlib.sha256((sha + sha_sorgente(corri_cpp) + OPZIONI).encode()).hexdigest()[:16]
    os.makedirs(CARTELLA, exist_ok=True)
    eseguibile = os.path.join(CARTELLA, f'corri-{etichetta}')
    if not os.path.exists(eseguibile):
        r = subprocess.run(['g++', '-std=c++17', *OPZIONI.split(), f'-DSORGENTE_SHA="{sha}"', '-I', QUI,
                            corri_cpp, '-o', eseguibile + '.tmp'], capture_output=True, text=True)
        if r.returncode:
            raise SystemExit(f'compilazione di corri fallita:\n{r.stderr}')
        os.replace(eseguibile + '.tmp', eseguibile)
    return eseguibile


_SO = None


def libreria():
    global _SO
    if _SO is None:
        _SO = costruisci()
    return _SO


class _Core(collections.abc.Sequence):
    """registri V o C di un core, leggibili e scrivibili come la lista di modello_rif (indice anche negativo o bool,
    fette in lettura, len, iterazione, index, count, in, == con una lista; revisione T4 giri 5 e 6); un valore scritto
    deve stare in 16 bit (V) o in un bit (C), più stretto della lista Python, e le fette non si scrivono."""

    def __init__(self, m, i, quale):
        self.m, self.i, self.quale = m, i, quale

    def __len__(self):
        return self.m.p.R

    def _indice(self, r):
        if isinstance(r, bool):
            r = int(r)
        if isinstance(r, int) and not isinstance(r, bool) and -self.m.p.R <= r < 0:
            r += self.m.p.R
        if isinstance(r, int) and not isinstance(r, bool) and not 0 <= r < self.m.p.R:
            raise IndexError(f'registro {r} fuori 0-{self.m.p.R - 1}')   # come la lista: list() si ferma qui
        intero(r, 'registro', 0, self.m.p.R - 1)
        return r

    def __iter__(self):
        return (self[r] for r in range(self.m.p.R))

    def __eq__(self, altro):
        return list(self) == (list(altro) if isinstance(altro, _Core) else altro)

    __hash__ = None

    def __getitem__(self, r):
        if isinstance(r, slice):
            return [self[i] for i in range(*r.indices(len(self)))]
        r = self._indice(r)
        return getattr(self.m.so, f'fnxm_leggi_{self.quale}')(self.m.h, self.i, r)

    def __setitem__(self, r, x):
        r = self._indice(r)
        intero(x, 'valore', 0, M16 if self.quale == 'v' else 1)
        getattr(self.m.so, f'fnxm_scrivi_{self.quale}')(self.m.h, self.i, r, x)


class _Registri:
    def __init__(self, m, quale):
        self.m, self.quale = m, quale

    def __getitem__(self, fc):
        if fc not in self.m.indice:
            raise KeyError(fc)
        return _Core(self.m, self.m.indice[fc], self.quale)


class Macchina:
    def __init__(self, prog):
        self.p = prog
        self.so = libreria()
        self.indice = {fc: i for i, fc in enumerate(prog.core)}
        self.h = self.so.fnxm_carica_images(esporta.testo(prog, images=True).encode())
        if not self.h:
            raise ErroreModello(self.so.fnxm_errore_caricamento().decode())
        self.V = _Registri(self, 'v')
        self.C = _Registri(self, 'c')
        self.k = 0
        self.rotta = None
        self.scritti = set()
        self.n_stato = self.so.fnxm_parole_stato(self.h)
        self.buf = (ctypes.c_uint16 * max(1, self.n_stato))()

    def __del__(self):
        h = getattr(self, 'h', None)
        if h:
            self.so.fnxm_libera(h)
            self.h = None

    _sana = modello_rif.Macchina._sana

    @property
    def traccia_attiva(self):
        return getattr(self, '_traccia_attiva', False)

    @traccia_attiva.setter
    def traccia_attiva(self, on):
        self._traccia_attiva = bool(on)
        self.so.fnxm_traccia_attiva(self.h, int(bool(on)))

    @property
    def traccia(self):
        """effetti dell'ultimo Vcycle, nella forma di modello_rif.Macchina.traccia."""
        n = self.so.fnxm_traccia_n(self.h)
        buf = (ctypes.c_int32 * max(1, 6 * n))()
        self.so.fnxm_traccia(self.h, buf)
        fc = list(self.p.core)
        return [(buf[6 * i], fc[buf[6 * i + 1]], chr(buf[6 * i + 2]), buf[6 * i + 3], buf[6 * i + 4], buf[6 * i + 5])
                for i in range(n)]

    def scrivi_ingressi(self, valori):
        """ISA.md §6, come modello_rif: prima tutti i controlli, poi le scritture (C = 0)."""
        self._sana()
        if not isinstance(valori, dict):
            raise ErroreModello('gli ingressi vanno dati come dizionario nome -> valore')
        for n, v in valori.items():
            if n not in self.p.ingressi:
                raise ErroreModello(f'ingresso sconosciuto {n}')
            intero(v, f'ingresso {n}')
            if not 0 <= v < 1 << self.p.ingressi[n]['w']:
                raise ErroreModello(f'ingresso {n} = {v} non sta in {self.p.ingressi[n]["w"]} bit')
        for n, v in valori.items():
            for i, posti in enumerate(self.p.ingressi[n]['parole']):
                for f, c, r in posti:
                    j = self.indice[(f, c)]
                    self.so.fnxm_scrivi_v(self.h, j, r, (v >> (16 * i)) & M16)
                    self.so.fnxm_scrivi_c(self.h, j, r, 0)
            self.scritti.add(n)

    vcycle = modello_rif.Macchina.vcycle               # stesso involucro: prefisso "Vcycle k", macchina ferma

    def _errore_modello(self):
        testo = ctypes.string_at(self.so.fnxm_errore(self.h), self.so.fnxm_errore_lunghezza(self.h))
        raise ErroreModello(testo.decode('utf-8', 'surrogatepass'))

    def _passo(self):
        """il Vcycle nella libreria (il banco RTL della fase 3 lo cambia: modello e RTL insieme)."""
        if self.so.fnxm_vcycle(self.h):
            self._errore_modello()

    def _vcycle(self):
        p = self.p
        mancano = sorted(set(p.ingressi) - self.scritti)
        if mancano:
            raise ErroreModello(f'ingressi non scritti per questo ciclo: {mancano[:5]}')
        self.scritti = set()
        self._passo()
        self.so.fnxm_stato(self.h, self.buf)
        parole = self.buf[:self.n_stato]
        stato = {'registri': {}, 'uscite': {}, 'memorie': {}, 'vcpl': p.vcpl}
        i = 0

        def prendi(n):
            nonlocal i
            v = 0
            for j in range(n):
                v |= parole[i + j] << (16 * j)
            i += n
            return v
        for n, d in p.registri.items():
            stato['registri'][n] = prendi(len(d['padrone']))
        for n, d in p.uscite.items():
            stato['uscite'][n] = prendi(len(d['parole']))
        for n, d in p.memories_with_images()[0].items():
            stato['memorie'][n] = [prendi(d['parole_per_voce']) for _j in range(d['profondita'])]
        self.k += 1
        stato['vcycle'] = self.k - 1
        return stato


# ---------------------------------------------------------------------------------------------------------------
# hash dello stato per nome (MODELLO-CPP.md §3 punto 5): lo stesso numero lo calcola corri.cpp

def forma_stato(p, uscite, valori):
    """byte della forma fissa: 'U', poi le uscite in ordine di nome; 'S', poi registri e memorie in ordine di nome.
    Ogni voce: nome in UTF-8, byte 0, le parole a 16 bit in little endian (ceil(w/16) per valore; una memoria tutte
    le voci in ordine). `valori` = registri e memorie insieme (come `Interprete.stato()`)."""
    memorie = p.memories_with_images()[0]                  # qui servono solo i nomi e le misure
    doppi = set(p.registri) & set(memorie)
    if doppi:                 # la forma per nome non distingue un registro da una memoria con lo stesso nome
        raise ValueError(f'forma dello stato: nomi usati sia da un registro sia da una memoria: {sorted(doppi)[:5]}')
    out = bytearray(b'U')

    def parole(v, w):
        n = (w + 15) // 16
        return v.to_bytes(2 * n, 'little')
    for n in sorted(uscite):
        out += n.encode('utf-8', 'surrogatepass') + b'\0' + parole(uscite[n], p.uscite[n]['w'])
    out += b'S'
    for n in sorted(valori):
        out += n.encode('utf-8', 'surrogatepass') + b'\0'
        if n in memorie:
            w = memorie[n]['w']
            for x in valori[n]:
                out += parole(x, w)
        else:
            out += parole(valori[n], p.registri[n]['w'])
    return bytes(out)


def hash_stato(p, uscite, valori):
    return hashlib.sha256(forma_stato(p, uscite, valori)).hexdigest()
