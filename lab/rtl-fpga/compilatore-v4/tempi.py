"""Tempi di una FPGA (PIANO §3.5): i nodi e le dipendenze li fa `calendario.pianifica` della fase 2, i tempi `../quota-scambio/lista.cpp`,
che dà gli stessi cicli del calendario della fase 2 ed è molto più svelto. Tutti e due usati da fuori."""
import ctypes
import hashlib
import os
import subprocess
import tempfile

import numpy as np

import percorsi
import calendario as CAL

SORGENTE = os.path.join(percorsi.LAB, 'quota-scambio', 'lista.cpp')
COSTRUITI = os.environ.get('FNX_COSTRUITI', os.path.join(tempfile.gettempdir(), 'fnx-compilatore-v4'))
RETE = ('invio', 'copia')
_so = None


def libreria():
    global _so
    if _so is None:
        with open(SORGENTE, 'rb') as h:
            nome = os.path.join(COSTRUITI, f'lista-{hashlib.sha256(h.read()).hexdigest()[:16]}.so')
        if not os.path.exists(nome):
            os.makedirs(COSTRUITI, exist_ok=True)
            tmp = f'{nome}.{os.getpid()}'
            subprocess.run([os.environ.get('CXX', 'g++'), '-O2', '-shared', '-fPIC', '-o', tmp, SORGENTE], check=True)
            os.replace(tmp, nome)
        _so = ctypes.CDLL(nome)
    return _so


def nodi(W, div, L, esporta, exchange=0):
    """il Piano della fase 2 (nodi, padroni, copie, costanti, ingressi) senza tempi né registri. exchange: cicli che contano dopo l'arrivo di un
    `XSEND` (PIANO-lotti-invii.md §2.2)."""
    vecchi = CAL._calendario, CAL._registri
    CAL._calendario = CAL._registri = lambda *_a: None
    try:
        P = CAL.pianifica(W, div, L, esporta)
    finally:
        CAL._calendario, CAL._registri = vecchi
    P.exchange = exchange
    return P


def durata(z, L):
    """cicli da quando il nodo parte a quando il suo effetto è visibile."""
    return L + z.h + 1 if z.tipo in RETE else L


def _p(a):
    return a.ctypes.data_as(ctypes.POINTER(ctypes.c_int32))


def tempi(P, NX, NY, L, testa=None):
    """scrive t e prio in ogni nodo e P.vcpl. testa: {numero del nodo: ciclo prima del quale non parte}."""
    zs = P.nodi
    n = len(zs)
    P.vcpl = 1
    if not n:
        return
    i32 = lambda v: np.ascontiguousarray(np.fromiter(v, dtype=np.int32))
    core, dest = i32(z.core for z in zs), i32(z.dest if z.tipo in RETE else -1 for z in zs)
    inizio = np.zeros(n + 1, dtype=np.int32)
    inizio[1:] = np.cumsum(i32(len(z.succ) for z in zs))
    succ, peso = i32(s.n for z in zs for s, _c in z.succ), i32(c for z in zs for _s, c in z.succ)
    dura, ta = i32(durata(z, L) for z in zs), np.zeros(n, dtype=np.int32)
    coda = dura + P.exchange * i32(z.tipo == 'xinvio' for z in zs)          # only the order depends on it, not the VCPL
    for i, q in (testa or {}).items():
        ta[i] = q
    prio, t = np.zeros(n, dtype=np.int32), np.zeros(n, dtype=np.int32)
    so = libreria()
    if so.priorita(n, _p(inizio), _p(succ), _p(peso), _p(coda), _p(prio)) < 0:
        raise CAL.ErroreCalendario('dipendenze in cerchio')
    if so.calendario(n, NX, NY, L, _p(core), _p(dest), _p(inizio), _p(succ), _p(peso), _p(ta), _p(prio), _p(t)) < 0:
        raise CAL.ErroreCalendario('nodi mai pronti')
    P.vcpl = max(1, int((t + dura).max()))
    for z, a, b in zip(zs, t.tolist(), prio.tolist()):
        z.t, z.prio = a, b
