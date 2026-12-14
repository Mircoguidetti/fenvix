"""Regolatori della prova 18. Un processo per prova, fuori dalle sandbox (la sua CPU si misura a parte).

Modi:
  N                 niente
  A        f        niente qui (il limite fisso lo mette banco.py prima di partire)
  Apadre   f        niente qui (idem, sul padre)
  Binatt   T        ogni 100 ms legge cpuacct.usage di ogni sandbox; dopo T s sotto l'1% di un core svuota la sandbox
                    (una volta per periodo di inattivita')
  Bpress   I,P,C    senpai: tick() di facebookincubator/senpai (senpai.py) su memory.limit_in_bytes di ogni sandbox,
                    intervallo I, max_probe P, costo stimato di un fault C microsecondi; pressione stimata =
                    (pgmajfault + workingset_refault_file) * C; min_size 1 MiB
  C        d        segnale: d s dopo "attesa" (se nel frattempo non e' arrivato "tool") svuota la sandbox
  Cpre     d        come C, piu' rilettura delle pagine anonime in swap al "preavviso" (interrotta da una nuova attesa)

Svuotare = pageout (MADV_PAGEOUT) + memory.force_empty, con le funzioni di lab/exp9-densita-vera/script/fenvixd.py
(importate, non cambiate): e' l'azione della variante S della prova 6.

Uso: regolatori.py MODO PARAMETRO SANDBOX.json SOCKET USCITA.json
SANDBOX.json: {"nome": {"mem": "/sys/fs/cgroup/memory/docker/<id>", "cpu": "/sys/fs/cgroup/cpuacct/docker/<id>"}}
Si ferma con SIGTERM e scrive il riassunto (svuotamenti, riletture, CPU propria).
"""
import json
import os
import resource
import signal
import socket
import sys
import threading
import time

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'exp9-densita-vera', 'script'))
import fenvixd  # noqa: E402  (pageout, rilettura: lette e non cambiate)

FERMO = threading.Event()


def leggi(p):
    with open(p) as f:
        return f.read()


def scrivi(p, v):
    with open(p, 'w') as f:
        f.write(v)


def stat(cg):
    v = {}
    for riga in leggi(cg + '/memory.stat').splitlines():
        k, x = riga.split()
        v[k] = int(x)
    return v


class Sandbox:
    def __init__(self, nome, mem, cpu):
        self.nome, self.mem, self.cpu = nome, mem, cpu
        self.lock = threading.Lock()
        self.gen = 0          # cresce a ogni evento "attesa" o "tool": un timer vecchio non fa niente
        self.in_attesa = False
        self.svuotamenti = 0
        self.svuotamenti_s = 0.0
        self.riletture_pagine = 0
        self.vivo = True

    def pids(self):
        try:
            return [int(x) for x in leggi(self.mem + '/cgroup.procs').split()]
        except OSError:
            self.vivo = False
            return []

    def svuota(self):
        t = time.time()
        p = self.pids()
        if not p:
            return
        fenvixd.pageout(p)
        try:
            scrivi(self.mem + '/memory.force_empty', '0')
        except OSError:
            pass
        with self.lock:
            self.svuotamenti += 1
            self.svuotamenti_s += time.time() - t


def modo_C(sbs, d, sock, pre):
    def dopo(s, g):
        if d > 0:
            time.sleep(d)
        with s.lock:
            if s.gen != g or not s.in_attesa:
                return
        s.svuota()

    def rileggi(s, g):
        def continua():
            with s.lock:
                return s.gen == g
        n = fenvixd.rilettura(s.pids(), continua)
        with s.lock:
            s.riletture_pagine += n

    while not FERMO.is_set():
        try:
            msg = sock.recv(256).decode().split()
        except socket.timeout:
            continue
        if len(msg) != 2 or msg[1] not in sbs:
            continue
        ev, s = msg[0], sbs[msg[1]]
        with s.lock:
            if ev == 'attesa':
                s.gen += 1
                s.in_attesa = True
                g = s.gen
            elif ev in ('tool', 'fine'):
                s.gen += 1
                s.in_attesa = False
                continue
            elif ev == 'preavviso':
                g = s.gen
            else:
                continue
        if ev == 'attesa':
            threading.Thread(target=dopo, args=(s, g), daemon=True).start()
        elif ev == 'preavviso' and pre:
            threading.Thread(target=rileggi, args=(s, g), daemon=True).start()


def modo_Binatt(sbs, T):
    ultimo = {n: None for n in sbs}
    fermo_da = {n: None for n in sbs}
    svuotata = {n: False for n in sbs}
    passo = 0.1
    while not FERMO.is_set():
        t = time.time()
        for n, s in sbs.items():
            if not s.vivo:
                continue
            try:
                u = int(leggi(s.cpu + '/cpuacct.usage'))
            except OSError:
                s.vivo = False
                continue
            if ultimo[n] is not None:
                if u - ultimo[n] < 0.01 * passo * 1e9:  # sotto l'1% di un core nell'ultimo passo
                    if fermo_da[n] is None:
                        fermo_da[n] = t
                    if not svuotata[n] and t - fermo_da[n] >= T:
                        svuotata[n] = True
                        threading.Thread(target=s.svuota, daemon=True).start()
                else:
                    fermo_da[n] = None
                    svuotata[n] = False
            ultimo[n] = u
        FERMO.wait(max(0.0, passo - (time.time() - t)))


def modo_Bpress(sbs, intervallo, max_probe, costo_us):
    # Copia di Senpai.tick() / adjust() / Cgroup.scale_limit() (facebookincubator/senpai, senpai.py), con la
    # pressione stimata dai contatori del cgroup v1 al posto di memory.pressure (che in v1 non esiste).
    PRESSIONE = 10 * 1000      # --pressure predefinito (us)
    MAX_BACKOFF = 1.0
    COEFF_PROBE, COEFF_BACKOFF = 10, 20
    MIN_SIZE, MAX_SIZE = 1 << 20, 100 << 30
    st = {}
    for n, s in sbs.items():
        v = stat(s.mem)
        st[n] = {'ultimo': (v['total_pgmajfault'] + v['total_workingset_refault_file']) * costo_us,
                 'integrale': 0.0, 'grazia': intervallo,
                 'limite': min(MAX_SIZE, max(MIN_SIZE, v['total_rss'] + v['total_cache']))}
        scrivi(s.mem + '/memory.limit_in_bytes', str(st[n]['limite']))

    def scala(n, s, fattore):
        x = st[n]
        x['limite'] = int(min(MAX_SIZE, max(MIN_SIZE, x['limite'] + x['limite'] * fattore)))
        try:
            scrivi(s.mem + '/memory.limit_in_bytes', str(x['limite']))
        except OSError:
            pass  # EBUSY: in v1 il kernel rifiuta un limite sotto l'uso se non riesce a liberare; si riprova al giro dopo
        x['integrale'] = 0.0

    while not FERMO.wait(1.0):
        for n, s in sbs.items():
            if not s.vivo:
                continue
            try:
                v = stat(s.mem)
            except OSError:
                s.vivo = False
                continue
            x = st[n]
            tot = (v['total_pgmajfault'] + v['total_workingset_refault_file']) * costo_us
            x['integrale'] += tot - x['ultimo']
            x['ultimo'] = tot
            if x['integrale'] > PRESSIONE:
                err = x['integrale'] / PRESSIONE
                adj = min((err / COEFF_BACKOFF) ** 2 * MAX_BACKOFF, MAX_BACKOFF)
                scala(n, s, adj)
                x['grazia'] = intervallo - 1
                continue
            if x['grazia']:
                x['grazia'] -= 1
                continue
            err = PRESSIONE / max(x['integrale'], 1)
            adj = min((err / COEFF_PROBE) ** 2 * max_probe, max_probe)
            scala(n, s, -adj)
            x['grazia'] = intervallo - 1


def main():
    modo, param, sb_path, sock_path, uscita = sys.argv[1:]
    sbs = {n: Sandbox(n, v['mem'], v['cpu']) for n, v in json.load(open(sb_path)).items()}
    signal.signal(signal.SIGTERM, lambda *a: FERMO.set())
    sock = socket.socket(socket.AF_UNIX, socket.SOCK_DGRAM)
    if os.path.exists(sock_path):
        os.unlink(sock_path)
    sock.bind(sock_path)
    sock.settimeout(0.2)
    t0 = time.time()
    if modo in ('C', 'Cpre'):
        th = threading.Thread(target=modo_C, args=(sbs, float(param), sock, modo == 'Cpre'), daemon=True)
    elif modo == 'Binatt':
        th = threading.Thread(target=modo_Binatt, args=(sbs, float(param)), daemon=True)
    elif modo == 'Bpress':
        i, p, c = param.split(',')
        th = threading.Thread(target=modo_Bpress, args=(sbs, int(i), float(p), float(c)), daemon=True)
    else:
        th = None  # N, A, Apadre: il socket riceve e scarta
    if th:
        th.start()
    while not FERMO.is_set():
        if th is None:
            try:
                sock.recv(256)
            except socket.timeout:
                pass
        else:
            FERMO.wait(0.5)
    r = resource.getrusage(resource.RUSAGE_SELF)
    json.dump({'modo': modo, 'parametro': param, 'durata_s': time.time() - t0,
               'cpu_s': r.ru_utime + r.ru_stime, 'rss_max_kib': r.ru_maxrss,
               'sandbox': {n: {'svuotamenti': s.svuotamenti, 'svuotamenti_s': s.svuotamenti_s,
                               'riletture_pagine': s.riletture_pagine} for n, s in sbs.items()}},
              open(uscita, 'w'), indent=1)


if __name__ == '__main__':
    main()
