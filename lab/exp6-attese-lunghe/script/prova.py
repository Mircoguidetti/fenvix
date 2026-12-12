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
SVUOTA_CACHE = False
import resource, ctypes, json, os, signal, subprocess, sys, threading, time, urllib.request, urllib.error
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


def avvia_dev():
    sh(f"docker exec -d {NOME} bash -c 'cd /app && exec npm run dev -- --host 127.0.0.1 --port {PORTA} --strictPort >/tmp/vite.log 2>&1'")


def pids(cg):
    return [int(x) for x in leggi(f"{cg}/cgroup.procs").split()]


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


def pageout(cg):
    n = 0
    for p in pids(cg):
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


def anon_proc(cg):
    """Somma di Anonymous e Swap (KiB) da smaps_rollup di tutti i processi del cgroup."""
    a = sw = 0
    for p in pids(cg):
        try:
            for l in open(f"/proc/{p}/smaps_rollup"):
                if l.startswith("Anonymous:"):
                    a += int(l.split()[1])
                elif l.startswith("Swap:"):
                    sw += int(l.split()[1])
        except OSError:
            pass
    return a, sw


def richiama(cg):
    """Rilegge le pagine anonime finite in swap (bit 62 di pagemap)."""
    pagine = 0
    for p in pids(cg):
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


def attendi_scrittura(massimo=30.0):
    """Aspetta che il kernel finisca di scrivere sul disco le pagine mandate in swap (Writeback in /proc/meminfo
    sotto 1 MiB). Solo dopo, la swap cache è pulita e si può liberare (revisione prova 3: restava ~78 MiB in RAM)."""
    t = time.time()
    while time.time() - t < massimo:
        wb = next(int(l.split()[1]) for l in open("/proc/meminfo") if l.startswith("Writeback:"))
        if wb < 1024:
            break
        time.sleep(0.05)
    return round(time.time() - t, 3)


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


# ---------------- prova ----------------
def main():
    cond, rep, out = sys.argv[1], int(sys.argv[2]), sys.argv[3]
    W = float(sys.argv[4]) if len(sys.argv) > 4 else 12.0
    global SVUOTA_CACHE
    SVUOTA_CACHE = os.environ.get("SVUOTA_CACHE") == "1"  # ripetizione dopo revisione: swap cache liberata davvero
    ris_svuota = SVUOTA_CACHE
    swap = {"S-zram-lzo-rle": "zram:lzo-rle", "S-disco": "disco", "S-disco-pigro": "disco", "F-disco": "disco", "S-libero": "disco",
            "F-pigro": "disco"}.get(cond, "zram:lz4")
    os.environ["no_proxy"] = os.environ["NO_PROXY"] = "127.0.0.1,localhost"
    for k in ("http_proxy", "https_proxy", "HTTP_PROXY", "HTTPS_PROXY"):
        os.environ.pop(k, None)
    prepara_swap(swap)
    sh("sync; echo 3 > /proc/sys/vm/drop_caches")
    cg = avvia_container()
    avvia_dev()
    scarica(f"http://127.0.0.1:{PORTA}/", time.time() + 60)
    # due visite con un browser vero (Vite scopre e prepara le dipendenze); la seconda dà l'elenco dei file
    env = dict(os.environ, NODE_PATH=sh("npm root -g").strip())
    for _ in range(2):
        subprocess.run(["node", CATTURA, f"http://127.0.0.1:{PORTA}/", "/tmp/exp3_urls.txt"], env=env,
                       check=True, capture_output=True)
    URLS[:] = sorted({u.split("?v=")[0] for u in open("/tmp/exp3_urls.txt").read().split()})
    pronto()          # anteprima usata, a caldo
    br = subprocess.Popen(["node", RICARICA, f"http://127.0.0.1:{PORTA}/"], env=env, stdin=subprocess.PIPE,
                          stdout=subprocess.PIPE, text=True)
    assert br.stdout.readline().strip() == "pronto"

    def ricarica():
        br.stdin.write("go\n"); br.stdin.flush()
        return int(br.stdout.readline().split()[1]) / 1000
    ricarica()        # una visita col browser che resta aperto (cache del browser calda come per un utente)
    time.sleep(5)
    ris = {"n_url": len(URLS), "condizione": cond, "ripetizione": rep, "attesa_s": W, "swap": swap, "eventi": {}, "svuota_cache": ris_svuota}
    v0 = vmstat()
    t0 = time.time()
    m0 = memstat(cg)
    altro = max(0, m0["usage"] - m0["total_rss"] - m0["total_cache"])
    ris["altro_mib"] = round(altro / 2**20, 1)
    cam = Campionatore(cg, t0)
    cam.start()
    ev = ris["eventi"]
    if cond.startswith("R"):
        ev["spenti"] = spegni_dev(cg)
        ev["spento_s"] = round(time.time() - t0, 3)
    if cond != "N":
        cpu0 = sum(resource.getrusage(resource.RUSAGE_SELF)[:2])  # CPU spesa da questo programma (pageout e riduzione)
        ev["anon_prima_kib"] = anon_proc(cg)
        ev["aree_pageout"] = pageout(cg)
        time.sleep(0.2)  # secondo passaggio: prende le pagine che il primo salta (revisione exp3, residuo di ~40 MiB)
        pageout(cg)
        ev["pageout_fine_s"] = round(time.time() - t0, 3)
        ev["anon_swap_dopo_kib"] = anon_proc(cg)
        if SVUOTA_CACHE:
            # ripetizione dopo revisione: la swap cache (~80-95 MiB) non si libera abbassando il limite (il kernel
            # toglie prima la page cache), quindi si svuota il cgroup con memory.force_empty, uguale per S e F
            ev["attesa_scrittura_s"] = attendi_scrittura()
            if cond.startswith("F"):
                congela("FROZEN")
                ev["congelato_s"] = round(time.time() - t0, 3)
            tf = time.time()
            scrivi(f"{cg}/memory.force_empty", "1")
            ev["svuotamento_s"] = round(time.time() - tf, 3)
            m = memstat(cg)
            ev["dopo_svuotamento_mib"] = {k: round(m[k] / 2**20, 1) for k in ("usage", "total_rss", "total_cache")}
            ev["limite_mib"] = -1
        else:
            ev["limite_mib"] = round(stringi(cg, altro) / 2**20, 1)
        ev["cpu_host_s"] = round(sum(resource.getrusage(resource.RUSAGE_SELF)[:2]) - cpu0, 3)
        ev["limite_fine_s"] = round(time.time() - t0, 3)
        if cond == "S-libero":  # swap dei nodi: nessun limite tenuto, il dev server può riportare su le pagine
            allarga(cg)
        if cond.startswith("F") and not SVUOTA_CACHE:
            congela("FROZEN")
            ev["congelato_s"] = round(time.time() - t0, 3)
    richiamo = {}
    if cond in ("S-zram-lz4", "S-zram-lzo-rle", "S-disco", "R-anticipato", "R-anticipato3", "F-disco", "F-zram-lz4"):
        anticipo = 3.0 if cond == "R-anticipato3" else ANTICIPO
        time.sleep(max(0.0, t0 + W - anticipo - time.time()))
        ev["anticipo_inizio_s"] = round(time.time() - t0, 3)
        if cond.startswith("F"):
            congela("THAWED")
            ev["scongelato_s"] = round(time.time() - t0, 3)
        allarga(cg)
        if cond.startswith("R-anticipato"):
            avvia_dev()  # riaccensione pre-scaldata: si chiedono subito tutti i file, così Vite li prepara prima
            def prescalda():
                pronto()
                ev["prescaldo_fine_s"] = round(time.time() - t0, 3)
            th_r = threading.Thread(target=prescalda)
            th_r.start()
        else:
            th = threading.Thread(target=lambda: richiamo.update(pagine=richiama(cg), fine=time.time() - t0))
            th.start()
    time.sleep(max(0.0, t0 + W - time.time()))
    ev["fine_attesa_s"] = round(time.time() - t0, 3)
    if cond == "F-pigro":
        congela("THAWED")
        ev["scongelato_s"] = round(time.time() - t0, 3)
    if cond in ("R-tardi", "S-disco-pigro", "F-pigro"):
        allarga(cg)
    if cond == "R-tardi":
        avvia_dev()
    # R: il browser perde il collegamento con Vite e ricarica la pagina, quindi il tempo vero è la ricarica completa.
    # N e S: la scheda resta viva, quindi basta che il server serva tutti i file. Si salvano entrambe le misure.
    tW = t0 + ev["fine_attesa_s"]
    if cond.startswith("R"):
        ris["ricarica_s"] = round(ricarica(), 4)
        ris["ricarica_dopo_w_s"] = round(time.time() - tW, 4)
        ev["pronto_fine_s"] = round(time.time() - t0, 3)
        ris["pronto_file_s"] = round(pronto(), 4)
        ris["pronto_s"] = ris["ricarica_dopo_w_s"]
    else:
        ris["pronto_file_s"] = round(pronto(), 4)
        ev["pronto_fine_s"] = round(time.time() - t0, 3)
        ris["pronto_s"] = round(time.time() - tW, 4)
        time.sleep(0.5)
        ris["ricarica_s"] = round(ricarica(), 4)  # solo riferimento: quanto costerebbe una ricarica a S/N
    if richiamo or cond in ("S-zram-lz4", "S-zram-lzo-rle", "S-disco", "F-disco", "F-zram-lz4"):
        th.join()
        ev["richiamo_pagine"] = richiamo.get("pagine")
        ev["richiamo_fine_s"] = round(richiamo.get("fine", 0), 3)
    if cond.startswith("R-anticipato"):
        th_r.join()
    time.sleep(1.0)
    cam.stop = True
    cam.join()
    v1 = vmstat()
    ris["pswpin"] = v1["pswpin"] - v0["pswpin"]
    ris["pswpout"] = v1["pswpout"] - v0["pswpout"]
    ris["campioni"] = cam.c  # [t, anon, cache, swap_cgroup, zram_ram, cpu_jiffies, usage_cgroup, MemAvailable, SwapCached, MemFree, cpuacct_ns, pswpin, pswpout]
    ris["dev_attivi_fine"] = len(pid_dev(cg))
    br.stdin.close()
    br.wait(timeout=30)
    sh(f"docker rm -f {NOME} >/dev/null", check=False)
    os.makedirs(out, exist_ok=True)
    with open(f"{out}/{cond}_{rep:02d}.json", "w") as f:
        json.dump(ris, f)
    print(cond, rep, "pronto_s", ris["pronto_s"], "pswpout", ris["pswpout"], "pswpin", ris["pswpin"])


if __name__ == "__main__":
    main()
