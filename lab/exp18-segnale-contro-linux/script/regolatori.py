"""Regolatori della prova 18. Un processo per prova, fuori dalle sandbox (la sua CPU si misura a parte).

Modi:
  N                 niente
  A        f        niente qui (il limite fisso lo mette banco.py prima di partire)
  Apadre   f        niente qui (idem, sul padre)
  Binatt   T        ogni 100 ms legge cpuacct.usage di ogni sandbox. Sandbox "ferma" = negli ultimi T secondi ha usato
                    meno dell'1% di un core (media sulla finestra, cosi' i piccoli picchi del runtime fermo non la
                    azzerano). Quando diventa ferma la svuota, una volta per periodo di inattivita'. Il periodo finisce
                    quando in 100 ms usa almeno il 5% di un core; lo svuotamento in corso si interrompe.
  Bpress   I,P,C    senpai: tick() di facebookincubator/senpai (senpai.py) su memory.limit_in_bytes, un thread per
                    sandbox, intervallo I, max_probe P, costo stimato di un fault C microsecondi; pressione stimata =
                    (pgmajfault + workingset_refault_file) * C; min_size 1 MiB. Il limite interno cambia solo se la
                    scrittura riesce (in v1 il kernel puo' rispondere EBUSY).
  C        d        segnale: d s dopo "attesa", se nel frattempo non e' arrivato "tool", svuota la sandbox; lo
                    svuotamento si interrompe se arriva "tool" (o "preavviso" in Cpre)
  Cpre     d        come C, piu' rilettura delle pagine anonime in swap al "preavviso". La rilettura continua durante
                    il tool e si ferma solo a una nuova "attesa".

Svuotare = pageout (MADV_PAGEOUT) + memory.force_empty, con le funzioni di lab/exp9-densita-vera/script/fenvixd.py
(importate, non cambiate): e' l'azione della variante S della prova 6. force_empty si salta se lo svuotamento e' stato
interrotto.

Uso: regolatori.py MODO PARAMETRO SANDBOX.json SOCKET USCITA.json
SANDBOX.json: {"instance_id": {"mem": "/sys/fs/cgroup/memory/docker/<id>", "cpu": "/sys/fs/cgroup/cpuacct/docker/<id>"}}
Si ferma con SIGTERM e scrive il riassunto (svuotamenti, interruzioni, riletture, errori dei thread, CPU propria).
"""
import collections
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
ERRORI = {}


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


def protetto(nome, f, *a):
    """Esegue f in un thread; un'eccezione si registra (prima nascosta, revisione del codice)."""
    def corpo():
        try:
            f(*a)
        except Exception as e:
            ERRORI[nome] = repr(e)[:300]
    t = threading.Thread(target=corpo, daemon=True, name=nome)
    t.start()
    return t


class Sandbox:
    def __init__(self, nome, mem, cpu):
        self.nome, self.mem, self.cpu = nome, mem, cpu
        self.lock = threading.Lock()
        self.gen = 0          # cambia a ogni evento che rende vecchio uno svuotamento in attesa o in corso
        self.gen_att = 0      # cambia solo a ogni "attesa": ferma la rilettura
        self.in_attesa = False
        self.svuotamenti = 0
        self.interrotti = 0
        self.svuotamenti_s = 0.0
        self.riletture = 0
        self.riletture_pagine = 0

    def pids(self):
        try:
            return [int(x) for x in leggi(self.mem + '/cgroup.procs').split()]
        except OSError:
            return []

    def svuota(self, continua):
        t = time.time()
        p = self.pids()
        if not p or not continua():
            return
        fenvixd.pageout(p, continua)
        ok = continua()
        if ok:
            try:
                scrivi(self.mem + '/memory.force_empty', '0')
            except OSError:
                pass
        with self.lock:
            self.svuotamenti += 1
            self.interrotti += 0 if ok else 1
            self.svuotamenti_s += time.time() - t


class StatoC:
    """Macchina a stati del segnale, senza thread e senza I/O (provata in test_banco.py).
    evento() restituisce le azioni da fare: ('svuota', gen) dopo d secondi, ('rileggi', gen_att)."""

    def __init__(self, pre):
        self.pre = pre

    def evento(self, s, ev):
        with s.lock:
            if ev == 'attesa':
                s.gen += 1
                s.gen_att += 1
                s.in_attesa = True
                return [('svuota', s.gen)]
            if ev == 'preavviso' and self.pre:
                s.gen += 1          # annulla lo svuotamento in attesa o in corso
                s.in_attesa = False
                return [('rileggi', s.gen_att)]
            if ev in ('tool', 'fine'):
                s.gen += 1
                s.in_attesa = False
            return []

    @staticmethod
    def puo_svuotare(s, g):
        with s.lock:
            return s.gen == g and s.in_attesa


def modo_C(sbs, d, sock, pre):
    stato = StatoC(pre)

    def dopo(s, g):
        if d > 0:
            time.sleep(d)
        if stato.puo_svuotare(s, g):
            s.svuota(lambda: stato.puo_svuotare(s, g))

    def rileggi(s, ga):
        def continua():
            with s.lock:
                return s.gen_att == ga
        n = fenvixd.rilettura(s.pids(), continua)
        with s.lock:
            s.riletture += 1
            s.riletture_pagine += n

    while not FERMO.is_set():
        try:
            msg = sock.recv(256).decode().split()
        except socket.timeout:
            continue
        if len(msg) != 2 or msg[1] not in sbs:
            ERRORI['messaggi_sconosciuti'] = ERRORI.get('messaggi_sconosciuti', 0) + 1
            continue
        s = sbs[msg[1]]
        for azione, g in stato.evento(s, msg[0]):
            if azione == 'svuota':
                protetto(f'svuota-{s.nome}', dopo, s, g)
            else:
                protetto(f'rileggi-{s.nome}', rileggi, s, g)


def modo_Binatt(sbs, T):
    passo = 0.1
    storia = {n: collections.deque() for n in sbs}
    svuotata = {n: False for n in sbs}
    attivita = {n: 0 for n in sbs}   # cambia a ogni passo con attivita': interrompe lo svuotamento
    while not FERMO.is_set():
        t = time.time()
        for n, s in sbs.items():
            try:
                u = int(leggi(s.cpu + '/cpuacct.usage'))
            except OSError:
                continue
            h = storia[n]
            if h and u - h[-1][1] >= 0.05 * passo * 1e9:
                attivita[n] += 1
                svuotata[n] = False
            h.append((t, u))
            while len(h) > 1 and t - h[1][0] >= T:
                h.popleft()
            if not svuotata[n] and t - h[0][0] >= T * 0.999 and u - h[0][1] < 0.01 * (t - h[0][0]) * 1e9:
                svuotata[n] = True
                a0 = attivita[n]
                protetto(f'svuota-{n}', s.svuota, lambda n=n, a0=a0: attivita[n] == a0)
        FERMO.wait(max(0.0, passo - (time.time() - t)))


def modo_Bpress(sbs, intervallo, max_probe, costo_us):
    # Copia di Senpai.tick() / adjust() / Cgroup.scale_limit() (facebookincubator/senpai, senpai.py), con la
    # pressione stimata dai contatori del cgroup v1 al posto di memory.pressure (che in v1 non esiste).
    PRESSIONE = 10 * 1000      # --pressure predefinito (us)
    MAX_BACKOFF = 1.0
    COEFF_PROBE, COEFF_BACKOFF = 10, 20
    MIN_SIZE, MAX_SIZE = 1 << 20, 100 << 30

    def senpai(s):
        v = stat(s.mem)
        x = {'ultimo': (v['total_pgmajfault'] + v['total_workingset_refault_file']) * costo_us,
             'integrale': 0.0, 'grazia': intervallo,
             'limite': min(MAX_SIZE, max(MIN_SIZE, v['total_rss'] + v['total_cache']))}
        scrivi(s.mem + '/memory.limit_in_bytes', str(x['limite']))

        def scala(fattore):
            nuovo = int(min(MAX_SIZE, max(MIN_SIZE, x['limite'] + x['limite'] * fattore)))
            try:
                scrivi(s.mem + '/memory.limit_in_bytes', str(nuovo))
                x['limite'] = nuovo
            except OSError:
                pass  # EBUSY: il limite resta quello vero; si riprova al giro dopo
            x['integrale'] = 0.0

        while not FERMO.wait(1.0):
            try:
                v = stat(s.mem)
            except OSError:
                return
            tot = (v['total_pgmajfault'] + v['total_workingset_refault_file']) * costo_us
            x['integrale'] += tot - x['ultimo']
            x['ultimo'] = tot
            if x['integrale'] > PRESSIONE:
                err = x['integrale'] / PRESSIONE
                scala(min((err / COEFF_BACKOFF) ** 2 * MAX_BACKOFF, MAX_BACKOFF))
                x['grazia'] = intervallo - 1
                continue
            if x['grazia']:
                x['grazia'] -= 1
                continue
            err = PRESSIONE / max(x['integrale'], 1)
            scala(-min((err / COEFF_PROBE) ** 2 * max_probe, max_probe))
            x['grazia'] = intervallo - 1

    for n, s in sbs.items():
        protetto(f'senpai-{n}', senpai, s)
    FERMO.wait()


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
        th = protetto('principale', modo_C, sbs, float(param), sock, modo == 'Cpre')
    else:
        # i modi senza segnale leggono e scartano i datagrammi, altrimenti la coda si riempie (revisione)
        def scarta():
            while not FERMO.is_set():
                try:
                    sock.recv(256)
                except socket.timeout:
                    pass
        protetto('scarta', scarta)
        if modo == 'Binatt':
            th = protetto('principale', modo_Binatt, sbs, float(param))
        elif modo == 'Bpress':
            i, p, c = param.split(',')
            th = protetto('principale', modo_Bpress, sbs, int(i), float(p), float(c))
        else:
            th = None
    while not FERMO.is_set():
        FERMO.wait(0.5)
    principale_vivo = th.is_alive() if th else None
    r = resource.getrusage(resource.RUSAGE_SELF)
    json.dump({'modo': modo, 'parametro': param, 'durata_s': time.time() - t0,
               'cpu_s': r.ru_utime + r.ru_stime, 'rss_max_kib': r.ru_maxrss,
               'principale_vivo_alla_fine': principale_vivo, 'errori': ERRORI,
               'sandbox': {n: {'svuotamenti': s.svuotamenti, 'interrotti': s.interrotti,
                               'svuotamenti_s': s.svuotamenti_s, 'riletture': s.riletture,
                               'riletture_pagine': s.riletture_pagine} for n, s in sbs.items()}},
              open(uscita, 'w'), indent=1)
    sock.close()
    os.unlink(sock_path)


if __name__ == '__main__':
    main()
