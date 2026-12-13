"""Esperimento 6 (attese lunghe; condizioni S-libero, F-pigro, R-tardi; CPU del container da cpuacct). Esperimento 4 (copia di exp3 con le condizioni F: swap + congelamento del cgroup). Esperimento 3: una prova (una condizione, una ripetizione) nella sandbox dell'app builder.

Uso (da root sull'host): python3 -I prova.py <condizione> <ripetizione> <cartella_uscita> [attesa_s]
Condizioni:
  N          nessun prodotto
  S-zram-lz4 / S-zram-lzo-rle / S-disco   stile ScaleOps: all'inizio dell'attesa la memoria anonima dei processi va in
             swap (process_madvise MADV_PAGEOUT); 1,5 s prima della fine si rileggono le pagine finite in swap
             (pagemap + /proc/pid/mem), come "brings its memory back into RAM before work resumes".
  S-disco-pigro   come S-disco, ma senza rilettura: le pagine tornano quando servono.
  R-anticipato / R-tardi   nostro metodo: si spegne il dev server (npm, sh, vite, esbuild), il resto va in swap
             (zram lz4); si riaccende 1,5 s prima della fine (anticipato) o a fine attesa (tardi).
Misure: campioni ogni 100 ms di memoria anonima del cgroup (total_rss), cache (total_cache), swap del cgroup,
RAM della zram (mem_used_total), CPU di tutta la macchina (/proc/stat), pswpin/pswpout (/proc/vmstat).
Prontezza: tempo dalla fine dell'attesa a quando tutti i file dell'anteprima (urls.txt, presi con Playwright)
rispondono 200, scaricati con 8 connessioni in parallelo.
"""
import ctypes, json, os, signal, subprocess, sys, threading, time, urllib.request, urllib.error
from concurrent.futures import ThreadPoolExecutor

IMG = "exp3app:1"
NOME = "sb"
PORTA = 8080
URLS = []
CATTURA = "/home/user/fenvix/lab/exp3-contro-scaleops/script/cattura_url.cjs"
RICARICA = "/home/user/fenvix/lab/exp3-contro-scaleops/script/ricarica.cjs"
SWAPFILE = "/home/user/exp3/swapfile"
ANTICIPO = 1.5
MADV_PAGEOUT = 21
libc = ctypes.CDLL(None, use_errno=True)
SYS_pidfd_open, SYS_process_madvise = 434, 440


class Iovec(ctypes.Structure):
    _fields_ = [("base", ctypes.c_void_p), ("len", ctypes.c_size_t)]


def sh(cmd, check=True):
    r = subprocess.run(cmd, shell=True, capture_output=True, text=True)
    if check and r.returncode != 0:
        raise RuntimeError(f"{cmd}: {r.stderr.strip()}")
    return r.stdout


def leggi(p):
    with open(p) as f:
        return f.read()


def scrivi(p, v):
    with open(p, "w") as f:
        f.write(v)


# ---------------- swap ----------------
def prepara_swap(tipo):
    sh("swapoff -a", check=False)
    if tipo.startswith("zram"):
        alg = tipo.split(":")[1]
        scrivi("/sys/block/zram0/reset", "1")
        scrivi("/sys/block/zram0/comp_algorithm", alg)
        scrivi("/sys/block/zram0/disksize", str(2 << 30))
        sh("mkswap /dev/zram0 >/dev/null && swapon /dev/zram0")
    else:
        if not os.path.exists(SWAPFILE):
            sh(f"dd if=/dev/zero of={SWAPFILE} bs=1M count=2048 status=none && chmod 600 {SWAPFILE}")
        sh(f"mkswap {SWAPFILE} >/dev/null && swapon {SWAPFILE}")
    attivi = sh("swapon --show=NAME,USED --bytes --noheadings").split()
    atteso = "/dev/zram0" if tipo.startswith("zram") else SWAPFILE
    assert attivi[:1] == [atteso] and attivi[1] == "0" and len(attivi) == 2, attivi


def zram_ram():
    try:
        return int(leggi("/sys/block/zram0/mm_stat").split()[2])  # mem_used_total
    except Exception:
        return 0


# ---------------- container ----------------
def avvia_container():
    sh(f"docker rm -f {NOME} >/dev/null 2>&1", check=False)
    sh(f"docker run -d --name {NOME} --network host {IMG} sleep infinity >/dev/null")
    cid = sh(f"docker inspect -f '{{{{.Id}}}}' {NOME}").strip()
    global FREEZER
    FREEZER = f"/sys/fs/cgroup/freezer/docker/{cid}/freezer.state"
    global CPUACCT
    CPUACCT = f"/sys/fs/cgroup/cpuacct/docker/{cid}/cpuacct.usage"
    return f"/sys/fs/cgroup/memory/docker/{cid}"


def congela(stato):
    scrivi(FREEZER, stato)
    t = time.time()
    while leggi(FREEZER).strip() != stato:  # FREEZING -> FROZEN
        if time.time() - t > 5:
            raise RuntimeError("freezer bloccato")
        time.sleep(0.005)


def sposta_appena_nato(cg, mc, segno, limite=10.0):
    """Mette in mc (figlio di memoria) il processo appena lanciato che porta il segno nella riga di comando, mentre
    dorme prima di partire: così tutta la sua memoria (e quella dei figli) è addebitata a mc fin dall'inizio.
    Serve perché il kernel 6.x non sposta più la memoria già usata (move_charge_at_immigrate non esiste più)."""
    t = time.time()
    while time.time() - t < limite:
        for p in pids(cg):
            if segno in cmdline(p) and "sleep" in cmdline(p):
                scrivi(f"{mc}/cgroup.procs", str(p))
                return p
        time.sleep(0.01)
    raise RuntimeError(f"processo {segno} non trovato")


def avvia_dev():
    sh(f"docker exec -d {NOME} bash -c 'sleep 2; cd /app && exec npm run dev -- --host 127.0.0.1 --port {PORTA} --strictPort >/tmp/vite.log 2>&1'")


def pids(cg):
    """Processi del cgroup e del figlio di memoria "sel" (in cgroup v1 cgroup.procs elenca solo i diretti)."""
    l = [int(x) for x in leggi(f"{cg}/cgroup.procs").split()]
    if os.path.isfile(f"{cg}/sel/cgroup.procs"):
        l += [int(x) for x in leggi(f"{cg}/sel/cgroup.procs").split()]
    return l


def cmdline(p):
    try:
        return open(f"/proc/{p}/cmdline", "rb").read().replace(b"\0", b" ").decode(errors="replace")
    except OSError:
        return ""


def pid_dev(cg):
    return [p for p in pids(cg) if any(k in cmdline(p) for k in ("npm run dev", "vite", "esbuild", "sh -c vite"))]


def spegni_dev(cg):
    v = pid_dev(cg)
    for p in v:
        try:
            os.kill(p, signal.SIGTERM)
        except ProcessLookupError:
            pass
    t = time.time()
    while pid_dev(cg) and time.time() - t < 3:
        time.sleep(0.02)
    for p in pid_dev(cg):
        try:
            os.kill(p, signal.SIGKILL)
        except ProcessLookupError:
            pass
    t = time.time()
    while pid_dev(cg):
        if time.time() - t > 5:
            raise RuntimeError("dev server non spento")
        time.sleep(0.02)
    return len(v)


# ---------------- memoria dei processi ----------------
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


def pageout(cg, sel=None):
    n = 0
    for p in (sel if sel is not None else pids(cg)):
        fd = libc.syscall(SYS_pidfd_open, p, 0)
        if fd < 0:
            continue
        try:
            aree = aree_anon(p)
            for i in range(0, len(aree), 512):
                pezzo = aree[i:i + 512]
                arr = (Iovec * len(pezzo))(*[Iovec(a, s) for a, s in pezzo])
                r = libc.syscall(SYS_process_madvise, fd, arr, len(pezzo), MADV_PAGEOUT, 0)
                if r != sum(x[1] for x in pezzo):  # blocco fallito o fatto a metà: si rifà area per area
                    for a, s in pezzo:
                        one = (Iovec * 1)(Iovec(a, s))
                        if libc.syscall(SYS_process_madvise, fd, one, 1, MADV_PAGEOUT, 0) == s:
                            n += 1
                else:
                    n += len(pezzo)
        finally:
            os.close(fd)
    return n


def anon_proc(cg, sel=None):
    """Somma di Anonymous e Swap (KiB) da smaps_rollup di tutti i processi del cgroup."""
    a = sw = 0
    for p in (sel if sel is not None else pids(cg)):
        try:
            for l in open(f"/proc/{p}/smaps_rollup"):
                if l.startswith("Anonymous:"):
                    a += int(l.split()[1])
                elif l.startswith("Swap:"):
                    sw += int(l.split()[1])
        except OSError:
            pass
    return a, sw


def richiama(cg, sel=None):
    """Rilegge le pagine anonime finite in swap (bit 62 di pagemap)."""
    pagine = 0
    for p in (sel if sel is not None else pids(cg)):
        try:
            pm = os.open(f"/proc/{p}/pagemap", os.O_RDONLY)
            mem = os.open(f"/proc/{p}/mem", os.O_RDONLY)
        except OSError:
            continue
        try:
            for a, s in aree_anon(p):
                npag = s // 4096
                raw = os.pread(pm, npag * 8, (a // 4096) * 8)
                ent = memoryview(raw).cast("Q")
                i = 0
                while i < len(ent):
                    if ent[i] >> 62 & 1:
                        j = i
                        while j < len(ent) and ent[j] >> 62 & 1:
                            j += 1
                        try:
                            os.pread(mem, (j - i) * 4096, a + i * 4096)
                        except OSError:
                            pass
                        pagine += j - i
                        i = j
                    else:
                        i += 1
        finally:
            os.close(pm)
            os.close(mem)
    return pagine


def richiama_parallelo(sel, fili=8):
    """Come richiama, ma a pezzi da 4 MiB letti da 8 thread insieme (pread lascia il GIL), così il disco lavora
    in parallelo. Variante per tornare pronti senza preavviso (revisione prova 4: H-tardi 0,8 s)."""
    from concurrent.futures import ThreadPoolExecutor
    lavori = []
    fds = []
    for p in sel:
        try:
            pm = os.open(f"/proc/{p}/pagemap", os.O_RDONLY)
            mem = os.open(f"/proc/{p}/mem", os.O_RDONLY)
        except OSError:
            continue
        fds += [pm, mem]
        for a, s in aree_anon(p):
            for o in range(0, s, 4 << 20):
                lavori.append((pm, mem, a + o, min(4 << 20, s - o)))

    def uno(l):
        pm, mem, a, s = l
        n = 0
        try:
            ent = memoryview(os.pread(pm, (s // 4096) * 8, (a // 4096) * 8)).cast("Q")
        except OSError:
            return 0
        i = 0
        while i < len(ent):
            if ent[i] >> 62 & 1:
                j = i
                while j < len(ent) and ent[j] >> 62 & 1:
                    j += 1
                try:
                    os.pread(mem, (j - i) * 4096, a + i * 4096)
                except OSError:
                    pass
                n += j - i
                i = j
            else:
                i += 1
        return n
    try:
        with ThreadPoolExecutor(fili) as ex:
            return sum(ex.map(uno, lavori))
    finally:
        for fd in fds:
            os.close(fd)


def stringi(cg, altro):
    """Come ScaleOps abbassa la memoria data al container: si abbassa il limite del cgroup fino a quello che resta
    davvero in uso (anon + cache + 16 MiB). Serve perché con lo swap su disco le pagine scritte restano in RAM
    come 'swap cache' finché il kernel non è costretto a liberarle."""
    fine = time.time() + 2.0
    lim = 0
    while True:  # le pagine ancora in scrittura sul disco non si possono liberare subito: si riprova per 2 s
        m = memstat(cg)
        # altro = usage - rss - cache misurato prima dell'uscita in swap (memoria del kernel; swap cache ancora 0)
        lim = m["total_rss"] + m["total_cache"] + altro + (8 << 20)
        try:
            scrivi(f"{cg}/memory.limit_in_bytes", str(lim))
            if memstat(cg)["usage"] <= lim or time.time() > fine:
                return lim
        except OSError:
            if time.time() > fine:
                break
        time.sleep(0.05)
    for _ in range(200):
        lim += 8 << 20
        try:
            scrivi(f"{cg}/memory.limit_in_bytes", str(lim))
            return lim
        except OSError:
            pass
    return -1


def allarga(cg):
    scrivi(f"{cg}/memory.limit_in_bytes", "-1")


# ---------------- misure ----------------
def cpu_busy():
    v = [int(x) for x in leggi("/proc/stat").split("\n")[0].split()[1:]]
    return sum(v) - v[3] - v[4]  # tutto tranne idle e iowait (jiffies)


def vmstat():
    d = {}
    for l in leggi("/proc/vmstat").split("\n"):
        if l.startswith(("pswpin ", "pswpout ")):
            k, v = l.split()
            d[k] = int(v)
    return d


def meminfo():
    d = {}
    for l in leggi("/proc/meminfo").split("\n"):
        if l.startswith(("MemAvailable:", "SwapCached:", "MemFree:")):
            k, v = l.split()[:2]
            d[k[:-1]] = int(v) * 1024
    return d


def memstat(cg):
    d = {"usage": int(leggi(f"{cg}/memory.usage_in_bytes"))}
    for l in leggi(f"{cg}/memory.stat").split("\n"):
        if l.startswith(("total_rss ", "total_cache ", "total_swap ")):
            k, v = l.split()
            d[k] = int(v)
    return d


class Campionatore(threading.Thread):
    def __init__(self, cg, t0):
        super().__init__(daemon=True)
        self.cg, self.t0, self.stop, self.c = cg, t0, False, []

    def run(self):
        while not self.stop:
            m = memstat(self.cg)
            h = meminfo()
            self.c.append([round(time.time() - self.t0, 3), m.get("total_rss", 0), m.get("total_cache", 0),
                           m.get("total_swap", 0), zram_ram(), cpu_busy(), m["usage"],
                           h["MemAvailable"], h["SwapCached"], h["MemFree"], int(leggi(CPUACCT)),
                           *[vmstat().get(k, 0) for k in ("pswpin", "pswpout")]])
            time.sleep(0.1)


def scarica(u, limite):
    while True:
        try:
            with urllib.request.urlopen(u, timeout=10) as r:
                r.read()
                if r.status == 200:
                    return
        except (urllib.error.URLError, ConnectionError, OSError):
            pass
        if time.time() > limite:
            raise TimeoutError(u)
        time.sleep(0.02)


def pronto():
    t = time.time()
    with ThreadPoolExecutor(8) as ex:
        list(ex.map(lambda u: scarica(u, t + 60), URLS))
    return time.time() - t


# ---------------- prova 4 ----------------
QUI = os.path.dirname(os.path.abspath(__file__))


def chiedi(url, timeout=120):
    with urllib.request.urlopen(url, timeout=timeout) as r:
        return json.loads(r.read())


def mem_agente(cg):
    for p in pids(cg):
        if "agente.js" in cmdline(p):
            st = {l.split(":")[0]: int(l.split()[1]) for l in open(f"/proc/{p}/status") if l.startswith(("VmRSS", "VmSwap", "RssAnon", "RssFile"))}
            return [st.get("VmRSS", -1), st.get("VmSwap", -1), st.get("RssAnon", -1), st.get("RssFile", -1)]
    return None


def pid_selezionati(cg):
    """Processi da fermare: dev server (npm, sh, vite, esbuild) e language server (tsserver). Mai l'agente."""
    return [p for p in pids(cg) if any(k in cmdline(p) for k in ("npm run dev", "vite", "esbuild", "tsserver"))
            and "agente.js" not in cmdline(p)]


def main():
    cond, rep, out = sys.argv[1], int(sys.argv[2]), sys.argv[3]
    W = float(sys.argv[4]) if len(sys.argv) > 4 else 12.0
    os.environ["no_proxy"] = os.environ["NO_PROXY"] = "127.0.0.1,localhost"
    for k in ("http_proxy", "https_proxy", "HTTP_PROXY", "HTTPS_PROXY"):
        os.environ.pop(k, None)
    prepara_swap("disco")
    sh("sync; echo 3 > /proc/sys/vm/drop_caches")
    cg = avvia_container()
    fr = os.path.dirname(FREEZER)
    sh(f"docker cp {QUI}/agente.js {NOME}:/agente.js")
    mc = f"{cg}/sel"  # figlio di memoria per dev server e tsserver, per tutte le condizioni (revisione prova 3)
    os.makedirs(mc, exist_ok=True)
    avvia_dev()
    sposta_appena_nato(cg, mc, "npm run dev")
    scarica(f"http://127.0.0.1:{PORTA}/", time.time() + 60)
    env = dict(os.environ, NODE_PATH=sh("npm root -g").strip())
    for _ in range(2):
        subprocess.run(["node", CATTURA, f"http://127.0.0.1:{PORTA}/", "/tmp/exp7_urls.txt"], env=env, check=True,
                       capture_output=True)
    URLS[:] = sorted({u.split("?v=")[0] for u in open("/tmp/exp7_urls.txt").read().split()})
    pronto()
    sh(f"docker exec -d {NOME} bash -c 'cd /app && exec node /agente.js > /tmp/agente.log 2>&1'")
    sposta_appena_nato(cg, mc, "tsserver.js", 120.0)
    t = time.time()
    while "pronto" not in sh(f"docker exec {NOME} cat /tmp/agente.log", check=False):
        if time.time() - t > 120:
            raise RuntimeError("agente non pronto")
        time.sleep(0.2)
    time.sleep(5)
    ris = {"condizione": cond, "ripetizione": rep, "attesa_s": W, "eventi": {}, "n_url": len(URLS)}
    ev = ris["eventi"]
    sel = pid_selezionati(cg)
    ev["selezionati"] = [cmdline(p)[:60] for p in sel]
    m0 = memstat(cg)
    ris["altro_mib"] = round(max(0, m0["usage"] - m0["total_rss"] - m0["total_cache"]) / 2**20, 1)
    v0 = vmstat()
    agente = {}
    t0 = time.time()
    cam = Campionatore(cg, t0)
    cam.start()
    th_a = threading.Thread(target=lambda: agente.update(chiedi(f"http://127.0.0.1:8099/attesa?w={W}", W + 120)))
    th_a.start()
    ev["sel_uguali_a_figlio_mem"] = sorted(sel) == sorted(int(x) for x in leggi(f"{mc}/cgroup.procs").split())
    ev["sel_cmd"] = [cmdline(p)[:80] for p in sel]
    ev["mem_sel_mib_prima"] = round(int(leggi(f"{mc}/memory.usage_in_bytes")) / 2**20, 1)
    CONGELA = cond in ("H", "H-tardi", "H-tardi-p")
    SWAP = cond in ("S", "H", "S2", "H-tardi", "S-tardi", "H-tardi-p")
    if CONGELA:
        os.makedirs(f"{fr}/sel", exist_ok=True)
        for p in sel:
            scrivi(f"{fr}/sel/cgroup.procs", str(p))  # cgroup.procs sposta tutti i thread (revisione: tasks ne sposta uno)
        tid_attesi = sum(len(os.listdir(f"/proc/{p}/task")) for p in sel)
        ev["thread_spostati"] = [len(leggi(f"{fr}/sel/tasks").split()), tid_attesi]
        scrivi(f"{fr}/sel/freezer.state", "FROZEN")
        tf = time.time()
        while leggi(f"{fr}/sel/freezer.state").strip() != "FROZEN":
            if time.time() - tf > 5:
                scrivi(f"{fr}/sel/freezer.state", "THAWED")
                raise RuntimeError("freezer bloccato")
            time.sleep(0.005)
        ev["congelato_s"] = round(time.time() - t0, 3)
    if SWAP:
        ev["anon_prima_kib"] = anon_proc(cg, sel)
        pageout(cg, sel)
        time.sleep(0.2)
        pageout(cg, sel)
        ev["pageout_fine_s"] = round(time.time() - t0, 3)
        ev["anon_swap_dopo_kib"] = anon_proc(cg, sel)
        # la swap cache non si libera da sola senza pressione: si svuota il figlio, uguale per S e H
        tf = time.time()
        scrivi(f"{mc}/memory.force_empty", "1")
        ev["svuotamento_s"] = round(time.time() - tf, 3)
        ev["mem_sel_mib_dopo"] = round(int(leggi(f"{mc}/memory.usage_in_bytes")) / 2**20, 1)
    ripetuto = {"giri": 0, "cpu_s": 0.0, "stop": False}
    if cond == "S2":  # revisione prova 4: swap ripetuto ogni 5 s fino al preavviso (le pagine riportate su riescono)
        def ripeti():
            while not ripetuto["stop"] and time.time() < t0 + W - ANTICIPO - 5:
                time.sleep(5)
                c0 = time.thread_time()
                pageout(cg, sel)
                scrivi(f"{mc}/memory.force_empty", "1")
                ripetuto["cpu_s"] += time.thread_time() - c0
                ripetuto["giri"] += 1
        th_r = threading.Thread(target=ripeti)
        th_r.start()
    # a metà attesa: una richiesta all'anteprima e una modifica a un file sorgente
    time.sleep(max(0.0, t0 + W / 2 - time.time()))
    segno = f"segno{rep}x{int(t0)}"
    if os.environ.get("NO_MODIFICA") != "1":  # variante: nessuna modifica ai file durante l'attesa
        sh(f"docker exec {NOME} sh -c 'echo \"export const {segno} = 1;\" >> /app/src/main.tsx'")
    ris["no_modifica"] = os.environ.get("NO_MODIFICA") == "1"
    ev["modifica_s"] = round(time.time() - t0, 3)
    ev["agente_mem_kib_meta"] = mem_agente(cg)  # [VmRSS, VmSwap] dell'agente a metà attesa: deve restare in RAM
    meta = {}
    def richiesta_meta():
        t = time.time()
        try:
            urllib.request.urlopen(f"http://127.0.0.1:{PORTA}/src/App.tsx", timeout=W + 30).read()
            meta["ms"] = round((time.time() - t) * 1000)
        except Exception as e:
            meta["errore"] = str(e)
    th_m = threading.Thread(target=richiesta_meta)
    th_m.start()
    richiamo = {}
    if cond in ("S", "H", "S2"):
        time.sleep(max(0.0, t0 + W - ANTICIPO - time.time()))
        if cond == "S2":
            ripetuto["stop"] = True
            th_r.join()
            ev["swap_ripetuto"] = {"giri": ripetuto["giri"], "cpu_s": round(ripetuto["cpu_s"], 3)}
        if cond == "H":
            scrivi(f"{fr}/sel/freezer.state", "THAWED")
            ev["scongelato_s"] = round(time.time() - t0, 3)
        th = threading.Thread(target=lambda: richiamo.update(pagine=richiama(cg, sel), fine=time.time() - t0))
        th.start()
    time.sleep(max(0.0, t0 + W - time.time()))
    tW = time.time()
    ev["fine_attesa_s"] = round(tW - t0, 3)
    if cond == "H" and leggi(f"{fr}/sel/freezer.state").strip() != "THAWED":
        scrivi(f"{fr}/sel/freezer.state", "THAWED")
    if cond == "H-tardi-p":  # come H-tardi, rilettura in parallelo
        scrivi(f"{fr}/sel/freezer.state", "THAWED")
        ev["scongelato_s"] = round(time.time() - t0, 3)
        th = threading.Thread(target=lambda: richiamo.update(pagine=richiama_parallelo(sel), fine=time.time() - t0))
        th.start()
    if cond in ("H-tardi", "S-tardi"):  # revisione: senza preavviso, si scongela/rilegge quando lo stream finisce
        if cond == "H-tardi":
            scrivi(f"{fr}/sel/freezer.state", "THAWED")
            ev["scongelato_s"] = round(time.time() - t0, 3)
        th = threading.Thread(target=lambda: richiamo.update(pagine=richiama(cg, sel), fine=time.time() - t0))
        th.start()
    ris["ts_ritorno"] = chiedi("http://127.0.0.1:8099/ts")
    ris["pronto_file_s"] = round(pronto(), 4)
    ris["pronto_s"] = round(time.time() - tW, 4)
    corpo = urllib.request.urlopen(f"http://127.0.0.1:{PORTA}/src/main.tsx", timeout=30).read().decode()
    ris["modifica_vista"] = (segno in corpo) if not ris["no_modifica"] else None
    ris["heap_agente"] = chiedi("http://127.0.0.1:8099/heap")
    ris["agente_lavoro"] = chiedi("http://127.0.0.1:8099/lavoro")  # l'agente rilegge tutta la sua memoria: ms
    ris["agente_mem_kib_fine"] = mem_agente(cg)
    if SWAP:
        th.join()
        ev["richiamo_pagine"] = richiamo.get("pagine")
        ev["richiamo_fine_s"] = round(richiamo.get("fine", 0), 3)
    th_m.join()
    th_a.join()
    ris["anteprima_a_meta"] = meta
    ris["agente"] = agente
    time.sleep(1.0)
    cam.stop = True
    cam.join()
    v1 = vmstat()
    ris["pswpin"] = v1["pswpin"] - v0["pswpin"]
    ris["pswpout"] = v1["pswpout"] - v0["pswpout"]
    ris["campioni"] = cam.c
    if os.path.isdir(f"{fr}/sel"):  # rimette i processi nel cgroup del container e toglie il figlio
        for p in leggi(f"{fr}/sel/tasks").split():
            try:
                scrivi(f"{fr}/tasks", p)
            except OSError:
                pass
        try:
            os.rmdir(f"{fr}/sel")
        except OSError as e:
            ev["errore_pulizia"] = str(e)
    if os.path.isdir(mc):  # rimette i processi nel cgroup di memoria del container e toglie il figlio
        for p in leggi(f"{mc}/cgroup.procs").split():
            try:
                scrivi(f"{cg}/cgroup.procs", p)
            except OSError:
                pass
        try:
            os.rmdir(mc)
        except OSError as e:
            ev["errore_pulizia_mem"] = str(e)
    sh(f"docker rm -f {NOME} >/dev/null", check=False)
    os.makedirs(out, exist_ok=True)
    with open(f"{out}/{cond}_{int(W)}_{rep:02d}.json", "w") as f:
        json.dump(ris, f)
    print(cond, W, rep, "pronto_s", ris["pronto_s"], "agente", agente, "meta", meta, "modifica", ris["modifica_vista"])


if __name__ == "__main__":
    main()
