"""fenvixd, prima versione (prototipo per il banco della prova 6).

Per ogni sandbox (container Docker, cgroup v1) offre due comandi, che non bloccano chi li chiama:
  dormi(sb)   1 s dopo (se nel frattempo non arriva sveglia): [F: congela] -> uscita in swap della memoria anonima
              (process_madvise MADV_PAGEOUT) -> svuotamento del cgroup (v1: memory.force_empty; v2: memory.reclaim,
              scritto ma NON provato: questa macchina ha la memoria su cgroup v1)
  sveglia(sb) scongela subito (F) e rilegge in sottofondo le pagine finite in swap, al massimo 2 riletture insieme.
Modi: "F" (congela + swap + svuota), "S" (swap + svuota, senza congelare), "nulla" (N e K: i comandi non fanno niente).

Stato per sandbox, protetto da un lock; ogni comando porta un numero di generazione, così una sveglia annulla un
dormi in corso (il dormi controlla la generazione prima di ogni passo, tra un pezzo e l'altro del pageout, e durante
lo svuotamento, che gira in un processo figlio e viene interrotto con un segnale). La rilettura parte solo quando il
dormi interrotto si è fermato, così non si rilegge mentre lo svuotamento rimanda in swap.

Gira come processo a sé (python3 fenvixd.py MODO SOCKET), con un'interfaccia su socket unix, così non divide la CPU
del processo di chi lo chiama (revisione esterna, punto 9). Client: classe Cliente.

        sveglia                 dormi (dopo 1 s)
  SVEGLIA <------------ ADDORMENTATA <------------ SVEGLIA
     |  ^                                            |
     |  +--------- sveglia (annulla) ----------------+ IN_DORMI (passi: congela, swap, svuota)
"""
import ctypes
import json, numpy as np, os, resource, socket, socketserver, subprocess, sys, threading, time

MADV_PAGEOUT = 21
SYS_pidfd_open, SYS_process_madvise = 434, 440
libc = ctypes.CDLL(None, use_errno=True)
CGV2 = os.path.exists("/sys/fs/cgroup/cgroup.controllers") and not os.path.isdir("/sys/fs/cgroup/memory")


class Iovec(ctypes.Structure):
    _fields_ = [("base", ctypes.c_void_p), ("len", ctypes.c_size_t)]


def _leggi(p):
    with open(p) as f:
        return f.read()


def _scrivi(p, v):
    with open(p, "w") as f:
        f.write(v)


def aree_anon(p):
    out = []
    try:
        for l in open(f"/proc/{p}/maps"):
            f = l.split()
            path = f[5] if len(f) > 5 else ""
            if "r" not in f[1]:
                continue
            if path == "" or path.startswith(("[heap", "[stack", "[anon")):
                a, b = (int(x, 16) for x in f[0].split("-"))
                out.append((a, b - a))
    except OSError:
        pass
    return out


def pageout(pidlist, continua=lambda: True):
    for p in pidlist:
        if not continua():
            return
        fd = libc.syscall(SYS_pidfd_open, p, 0)
        if fd < 0:
            continue
        try:
            aree = aree_anon(p)
            for i in range(0, len(aree), 64):
                if not continua():
                    return
                pezzo = aree[i:i + 64]
                arr = (Iovec * len(pezzo))(*[Iovec(a, s) for a, s in pezzo])
                if libc.syscall(SYS_process_madvise, fd, arr, len(pezzo), MADV_PAGEOUT, 0) != sum(x[1] for x in pezzo):
                    for a, s in pezzo:
                        libc.syscall(SYS_process_madvise, fd, (Iovec * 1)(Iovec(a, s)), 1, MADV_PAGEOUT, 0)
        finally:
            os.close(fd)


def rilettura(pidlist):
    """Rilegge le pagine anonime finite in swap (bit 62 di pagemap)."""
    n = 0
    for p in pidlist:
        try:
            pm = os.open(f"/proc/{p}/pagemap", os.O_RDONLY)
            mem = os.open(f"/proc/{p}/mem", os.O_RDONLY)
        except OSError:
            continue
        try:
            for a, s in aree_anon(p):
                ent = np.frombuffer(os.pread(pm, (s // 4096) * 8, (a // 4096) * 8), dtype=np.uint64)
                sw = ((ent >> np.uint64(62)) & np.uint64(1)).astype(np.int8)
                if not sw.any():
                    continue
                d = np.diff(np.concatenate(([0], sw, [0])))
                for i, j in zip(np.flatnonzero(d == 1), np.flatnonzero(d == -1)):  # tratti consecutivi in swap
                    # a pezzi da 1 MiB: il buffer resta piccolo (revisione: la RAM di fenvixd sta fuori dal limite)
                    for o in range(int(i), int(j), 256):
                        try:
                            os.pread(mem, min(256, int(j) - o) * 4096, a + o * 4096)
                        except OSError:
                            pass
                    n += int(j - i)
        except OSError:
            pass
        finally:
            os.close(pm)
            os.close(mem)
    return n


class Sandbox:
    def __init__(self, nome, mem_cg, freezer_cg):
        self.nome, self.mem, self.fr = nome, mem_cg, freezer_cg
        self.lock = threading.Lock()
        self.gen = 0
        self.stato = "SVEGLIA"
        self.fermo = threading.Event()  # nessun dormi in corso
        self.fermo.set()
        self.conta = dict(dormi=0, annullati=0, sveglie=0, pageout_s=0.0, svuota_s=0.0, rilette=0)

    def pids(self):
        return [int(x) for x in _leggi(f"{self.mem}/cgroup.procs").split()]


class Fenvixd:
    def __init__(self, modo, ritardo=1.0):
        assert modo in ("F", "S", "nulla")
        self.modo, self.ritardo = modo, ritardo
        self.sb = {}
        self.riletture = threading.Semaphore(2)
        self.cpu_s = 0.0  # CPU spesa dai thread di fenvixd (pageout, svuotamento, rilettura)
        self.lock_cpu = threading.Lock()

    def aggiungi(self, nome, mem_cg, freezer_cg):
        self.sb[nome] = Sandbox(nome, mem_cg, freezer_cg)

    def congelate(self):
        return sum(1 for s in self.sb.values() if s.stato in ("IN_DORMI", "ADDORMENTATA"))

    def _cpu(self, c0):
        with self.lock_cpu:
            self.cpu_s += time.thread_time() - c0

    # ----- comandi -----
    def dormi(self, nome):
        if self.modo == "nulla":
            return
        s = self.sb[nome]
        with s.lock:
            if s.stato != "SVEGLIA":  # già addormentata o in corso: niente da fare
                return
            s.gen += 1
            g = s.gen
        threading.Thread(target=self._dormi, args=(s, g), daemon=True).start()

    def sveglia(self, nome):
        if self.modo == "nulla":
            return
        s = self.sb[nome]
        with s.lock:
            s.gen += 1
            prima = s.stato
            if prima == "SVEGLIA":
                return
            if self.modo == "F":
                _scrivi(f"{s.fr}/freezer.state", "THAWED")
            s.stato = "SVEGLIA"
            s.conta["sveglie"] += 1
            if prima == "IN_DORMI":
                s.conta["annullati"] += 1
        threading.Thread(target=self._rileggi, args=(s,), daemon=True).start()

    # ----- lavoro in sottofondo -----
    def _ancora(self, s, g):
        return s.gen == g

    def _dormi(self, s, g):
        time.sleep(self.ritardo)
        c0 = time.thread_time()
        with s.lock:
            if not self._ancora(s, g):
                return
            s.fermo.clear()
            s.stato = "IN_DORMI"
            s.conta["dormi"] += 1
            if self.modo == "F":
                _scrivi(f"{s.fr}/freezer.state", "FROZEN")
        try:
            t = time.time()
            pageout(s.pids(), lambda: self._ancora(s, g))
            s.conta["pageout_s"] += time.time() - t
            if not self._ancora(s, g):
                return
            t = time.time()
            f = f"{s.mem}/memory.reclaim" if CGV2 else f"{s.mem}/memory.force_empty"
            v = str(1 << 40) if CGV2 else "1"  # v2 non provato su questa macchina
            figlio = subprocess.Popen(["sh", "-c", f"echo {v} > {f}"], stderr=subprocess.DEVNULL)
            while figlio.poll() is None:
                if not self._ancora(s, g):
                    figlio.kill()  # il kernel interrompe lo svuotamento quando c'è un segnale in attesa
                    figlio.wait()
                    s.conta["svuota_interrotti"] = s.conta.get("svuota_interrotti", 0) + 1
                    break
                time.sleep(0.005)
            s.conta["svuota_s"] += time.time() - t
            with s.lock:
                if self._ancora(s, g):
                    s.stato = "ADDORMENTATA"
        finally:
            s.fermo.set()
            self._cpu(c0)

    def _rileggi(self, s):
        s.fermo.wait(5)  # non rileggere mentre un dormi interrotto sta ancora finendo
        with self.riletture:
            c0 = time.thread_time()
            try:
                if s.stato == "SVEGLIA":
                    s.conta["rilette"] += rilettura(s.pids())
            finally:
                self._cpu(c0)

    def riassunto(self):
        tot = {}
        for s in self.sb.values():
            for k, v in s.conta.items():
                tot[k] = tot.get(k, 0) + v
        tot["cpu_s"] = round(self.cpu_s, 3)
        a, b = resource.getrusage(resource.RUSAGE_SELF), resource.getrusage(resource.RUSAGE_CHILDREN)
        tot["rss_max_mib"] = round(a.ru_maxrss / 1024, 1)  # picco di RAM di fenvixd, fuori dal limite (revisione)
        tot["cpu_processo_s"] = round(a.ru_utime + a.ru_stime + b.ru_utime + b.ru_stime, 3)  # figli: svuotamenti
        return tot


# ---------------- processo a sé, su socket unix ----------------
class Cliente:
    """Stessa interfaccia di Fenvixd, ma parla col processo fenvixd. Ogni chiamata aspetta la risposta:
    sveglia torna dopo lo scongelamento, dormi subito."""

    def __init__(self, percorso, ritardo=1.0):
        self.percorso, self.ritardo = percorso, ritardo

    def _chiedi(self, *parti):
        with socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as c:
            c.connect(self.percorso)
            c.sendall((" ".join(parti) + "\n").encode())
            return json.loads(c.makefile().readline())

    def aggiungi(self, nome, mem_cg, freezer_cg):
        return self._chiedi("aggiungi", nome, mem_cg, freezer_cg)

    def dormi(self, nome):
        return self._chiedi("dormi", nome)

    def sveglia(self, nome):
        return self._chiedi("sveglia", nome)

    def congelate(self):
        return self._chiedi("congelate")

    def riassunto(self):
        return self._chiedi("riassunto")


def servi(modo, percorso):
    fx = Fenvixd(modo)

    class Gestore(socketserver.StreamRequestHandler):
        def handle(self):
            p = self.rfile.readline().decode().split()
            r = getattr(fx, p[0])(*p[1:])
            self.wfile.write((json.dumps(r) + "\n").encode())

    if os.path.exists(percorso):
        os.unlink(percorso)
    socketserver.ThreadingUnixStreamServer.daemon_threads = True
    with socketserver.ThreadingUnixStreamServer(percorso, Gestore) as srv:
        srv.serve_forever()


if __name__ == "__main__":
    servi(sys.argv[1], sys.argv[2])
