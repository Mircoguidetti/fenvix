"""fenvixd, prima versione (prototipo per il banco della prova 6).

Per ogni sandbox (container Docker, cgroup v1) offre due comandi, che non bloccano chi li chiama:
  dormi(sb)   1 s dopo (se nel frattempo non arriva sveglia): [F: congela] -> uscita in swap della memoria anonima
              (process_madvise MADV_PAGEOUT) -> svuotamento del cgroup (v1: memory.force_empty; v2: memory.reclaim,
              scritto ma NON provato: questa macchina ha la memoria su cgroup v1)
  sveglia(sb) scongela subito (F) e rilegge in sottofondo le pagine finite in swap, al massimo 2 riletture insieme.
Modi: "F" (congela + swap + svuota), "S" (swap + svuota, senza congelare), "nulla" (N e K: i comandi non fanno niente).

Stato per sandbox, protetto da un lock; ogni comando porta un numero di generazione, così una sveglia annulla un
dormi in corso (il dormi controlla la generazione prima di ogni passo).

        sveglia                 dormi (dopo 1 s)
  SVEGLIA <------------ ADDORMENTATA <------------ SVEGLIA
     |  ^                                            |
     |  +--------- sveglia (annulla) ----------------+ IN_DORMI (passi: congela, swap, svuota)
"""
import ctypes
import numpy as np, os, threading, time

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


def pageout(pidlist):
    for p in pidlist:
        fd = libc.syscall(SYS_pidfd_open, p, 0)
        if fd < 0:
            continue
        try:
            aree = aree_anon(p)
            for i in range(0, len(aree), 512):
                pezzo = aree[i:i + 512]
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
                    try:
                        os.pread(mem, int(j - i) * 4096, a + int(i) * 4096)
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
        try:
            with s.lock:
                if not self._ancora(s, g):
                    return
                s.stato = "IN_DORMI"
                s.conta["dormi"] += 1
                if self.modo == "F":
                    _scrivi(f"{s.fr}/freezer.state", "FROZEN")
            t = time.time()
            if not self._ancora(s, g):
                return
            pageout(s.pids())
            s.conta["pageout_s"] += time.time() - t
            if not self._ancora(s, g):
                return
            t = time.time()
            try:
                if CGV2:
                    _scrivi(f"{s.mem}/memory.reclaim", str(1 << 40))  # non provato su questa macchina
                else:
                    _scrivi(f"{s.mem}/memory.force_empty", "1")
            except OSError:
                pass
            s.conta["svuota_s"] += time.time() - t
            with s.lock:
                if self._ancora(s, g):
                    s.stato = "ADDORMENTATA"
        finally:
            self._cpu(c0)

    def _rileggi(self, s):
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
        return tot
