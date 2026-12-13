"""Prova 14: copia di banco.py della prova 6 con la condizione H (demone fatto in casa) e S nel cgroup del demone.
Differenze dalla prova 6 (PIANO.md, "Banco di prova e banco di misura"): avvio del demone in un cgroup nuovo (memory,
cpuacct) con picco di RAM e CPU letti alla fine; percorsi ai file della prova 6 (letti, non cambiati); campi di
integrità letti ogni 0,5 s; chiave "demone" invece di "fenvixd"; VERSIONE con banco_h.py e il demone.
DEMONE = comando del demone H (variabile d'ambiente), lanciato come: DEMONE <modo> <socket>.
Originale: Prova 6: un punto della misura di densità. Uso:
  python3 -I banco.py COND K COMPRESSIONE DURATA_S USCITA.json [L_MIB] [SWAPPINESS]
COND: N (limite L, nessuna azione), Nlib (nessun limite: riferimento per la CPU), K (limite L, swap del kernel),
      S (limite L, fenvixd senza congelare), F (limite L, fenvixd con congelamento).
Cosa fa:
1. swap su file da 16 GiB; cgroup padre /fenvix (memoria, freezer, cpuacct) con limite L (salvo Nlib);
2. avvia K container exp3app:1 con Vite su porte 8100+i, uno alla volta, e li scalda (tutti i file serviti due volte);
3. la sandbox i rigioca la sessione i della traccia (dati/sessioni.json), da un punto di partenza scelto col seme i,
   con le durate divise per COMPRESSIONE (il preavviso no, ma è tagliato alla durata dell'attesa), a orario fisso;
4. misura per ogni lavoro il ritardo dall'orario previsto alla fine del lavoro, per ogni richiesta all'anteprima
   durante le attese dell'umano il tempo di risposta, gli errori, e ogni 0,5 s RAM del padre, swap, PSI, CPU.
I primi 60 s del rigioco non si contano (assestamento)."""
import json, os, random, subprocess, sys, threading, time, urllib.request
from concurrent.futures import ThreadPoolExecutor

sys.dont_write_bytecode = True  # non riscrivere i .pyc della prova 6 (sono nel repo)
P6 = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../exp9-densita-vera/script"))
sys.path.insert(0, P6)
from fenvixd import Cliente  # noqa: E402
from regola import errori  # noqa: E402
import shlex, socket  # noqa: E402
socket.setdefaulttimeout(120)  # un demone che si blocca non deve bloccare il banco (vale anche per Cliente)

COND, K, COMP, DURATA, OUT = sys.argv[1], int(sys.argv[2]), float(sys.argv[3]), float(sys.argv[4]), sys.argv[5]
L_MIB = int(sys.argv[6]) if len(sys.argv) > 6 else 3072
SWAPPINESS = sys.argv[7] if len(sys.argv) > 7 else "60"
IMG, PORTA0, SWAPFILE = "exp3app:1", 8100, "/home/user/exp3/swapfile16"
SESSIONI = json.load(open(f"{P6}/../dati/sessioni.json"))
DEMONE = shlex.split(os.environ.get("DEMONE", ""))
PADRE = "sandbox"  # stesso nome sul banco di prova e su quello di misura (revisione del codice)
CATTURA = "/home/user/fenvix/lab/exp3-contro-scaleops/script/cattura_url.cjs"
SEME = int(os.environ.get("SEME", "0"))
import hashlib  # noqa: E402
def _file_demone():
    """Il demone H si lancia con un percorso assoluto (binario o script). Nella versione entrano quel file e tutti
    i file della sua cartella e delle sottocartelle (sorgenti Go, go.sum, ...), tranne .git e i file oltre 64 MiB."""
    if COND != "H":
        return []
    prog = [x for x in DEMONE if os.path.isabs(x) and os.path.isfile(x)]
    assert prog, "DEMONE deve contenere il percorso assoluto del programma"
    d, fs = os.path.dirname(prog[-1]), []
    for radice, sotto, file in os.walk(d):
        sotto[:] = sorted(x for x in sotto if x != ".git")
        fs += [f"{radice}/{f}" for f in sorted(file) if os.path.isfile(f"{radice}/{f}")
               and not os.path.islink(f"{radice}/{f}") and os.path.getsize(f"{radice}/{f}") < 64 << 20]
    return fs


VERSIONE = hashlib.sha256(b"".join(open(f, "rb").read() for f in
                                   [os.path.abspath(__file__), f"{P6}/fenvixd.py", f"{P6}/regola.py"] + _file_demone())
                          ).hexdigest()[:12]
ASSESTAMENTO = float(os.environ.get("ASSESTAMENTO", "60"))
TIMEOUT = 30.0
os.environ["no_proxy"] = os.environ["NO_PROXY"] = "127.0.0.1,localhost"
for k in ("http_proxy", "https_proxy", "HTTP_PROXY", "HTTPS_PROXY"):
    os.environ.pop(k, None)


def sh(cmd, check=True):
    r = subprocess.run(cmd, shell=True, capture_output=True, text=True)
    if check and r.returncode != 0:
        raise RuntimeError(f"{cmd}: {r.stderr.strip()}")
    return r.stdout


def scrivi_json(d):
    with open(OUT + ".tmp", "w") as h:  # scrittura atomica anche per gli avvii falliti (revisione del codice)
        json.dump(d, h)
    os.replace(OUT + ".tmp", OUT)


def leggi(p):
    with open(p) as f:
        return f.read()


def scrivi(p, v):
    with open(p, "w") as f:
        f.write(v)


FALLITI = {}
ECCEZIONI = {}


def scarica(u, timeout=TIMEOUT):
    """Ritorna (ok, corpo). Nessun nuovo tentativo: un errore è un errore."""
    try:
        with urllib.request.urlopen(u, timeout=timeout) as r:
            return r.status == 200, r.read()
    except Exception as e:
        k = f"{type(e).__name__}: {str(e)[:80]}"
        ECCEZIONI[k] = ECCEZIONI.get(k, 0) + 1
        return False, b""


# ---------------- preparazione ----------------
def scongela_tutto():
    """Una sandbox lasciata congelata non si può togliere: prima si scongela tutto sotto il padre."""
    d = f"/sys/fs/cgroup/freezer/{PADRE}"
    for x in (os.listdir(d) if os.path.isdir(d) else []):
        try:
            scrivi(f"{d}/{x}/freezer.state", "THAWED")
        except OSError:
            pass


def prepara():
    scongela_tutto()
    sh("docker ps -aq --filter name=fx | xargs -r docker rm -f >/dev/null", check=False)
    assert not sh("docker ps -aq --filter name=fx", check=False).strip(), "container fx rimasti dal punto prima"
    for c in ("memory", "freezer", "cpuacct"):
        d = f"/sys/fs/cgroup/{c}/{PADRE}"
        if os.path.isdir(d):
            for x in os.listdir(d):
                if os.path.isdir(f"{d}/{x}"):
                    try:
                        os.rmdir(f"{d}/{x}")
                    except OSError:
                        pass
        os.makedirs(d, exist_ok=True)
    m = f"/sys/fs/cgroup/memory/{PADRE}"
    scrivi(f"{m}/memory.memsw.limit_in_bytes", "-1")
    sh("swapoff -a", check=False)
    if not os.path.exists(SWAPFILE):
        sh(f"fallocate -l 16G {SWAPFILE} && chmod 600 {SWAPFILE}")
    sh(f"mkswap {SWAPFILE} >/dev/null && swapon {SWAPFILE}")
    sh("sync; echo 3 > /proc/sys/vm/drop_caches")
    m = f"/sys/fs/cgroup/memory/{PADRE}"
    scrivi(f"{m}/memory.limit_in_bytes", "-1")
    scrivi(f"{m}/memory.swappiness", SWAPPINESS)
    assert int(leggi(f"{m}/memory.memsw.limit_in_bytes")) > 1 << 50, "memsw limitato"
    try:
        scrivi(f"{m}/memory.max_usage_in_bytes", "0")
        scrivi(f"{m}/memory.failcnt", "0")
    except OSError:
        pass
    return m


def avvia(i):
    nome = f"fx{i}"
    porta = PORTA0 + i
    sh(f"docker run -d --name {nome} --network host --cgroup-parent=/{PADRE} {IMG} sleep infinity >/dev/null")
    cid = sh(f"docker inspect -f '{{{{.Id}}}}' {nome}").strip()
    pid = int(sh(f"docker inspect -f '{{{{.State.Pid}}}}' {nome}").strip())
    sh(f"docker exec -d {nome} bash -c 'cd /app && exec npm run dev -- --host 127.0.0.1 --port {porta} --strictPort >/tmp/vite.log 2>&1'")
    t = time.time()
    while not scarica(f"http://127.0.0.1:{porta}/", 5)[0]:
        if time.time() - t > 120:
            raise RuntimeError(f"{nome} non parte")
        time.sleep(0.3)
    return dict(nome=nome, porta=porta, cid=cid, pid=pid, mem=f"/sys/fs/cgroup/memory/{PADRE}/{cid}",
                fr=f"/sys/fs/cgroup/freezer/{PADRE}/{cid}")


def cattura_url(porta):
    """Lista dei file dell'anteprima, per ogni sandbox: i nomi dei pezzi delle dipendenze
    (node_modules/.vite/deps/chunk-*.js) cambiano da un container all'altro."""
    env = dict(os.environ, NODE_PATH=sh("npm root -g").strip())
    f = f"/tmp/exp9_urls_{porta}.txt"
    for _ in range(2):
        subprocess.run(["node", CATTURA, f"http://127.0.0.1:{porta}/", f], env=env, check=True, capture_output=True)
    return sorted({u.split("?v=")[0].replace(f":{porta}/", ":PORTA/") for u in open(f).read().split()})


# ---------------- lavori ----------------
def url(sb, u):
    return u.replace(":PORTA/", f":{sb['porta']}/")


def lavoro(sb, tipo, n, _URLS, SRC):
    URLS = sb["urls"]
    """Ritorna (ok, quanti file)."""
    if tipo == "bash":  # come "pronto" delle prove 1-4: tutti i file dell'anteprima
        with ThreadPoolExecutor(8) as ex:
            r = list(ex.map(lambda u: scarica(url(sb, u))[0], URLS))
        for u, ok in zip(URLS, r):
            if not ok:
                FALLITI.setdefault(url(sb, u), 0)
                FALLITI[url(sb, u)] += 1
        return all(r), len(r)
    if tipo == "edit":  # modifica scritta dall'host nel file system del container, poi il modulo modificato
        f = f"/proc/{sb['pid']}/root/app/src/App.tsx"
        segno = f"// fenvix {sb['nome']} {n}"
        with open(f, "a") as h:
            h.write(segno + "\n")
        t = time.time()
        while time.time() - t < TIMEOUT:
            ok, corpo = scarica(url(sb, "http://127.0.0.1:PORTA/src/App.tsx"))
            if ok and segno.encode() in corpo:
                return True, 1
            time.sleep(0.05)
        return False, 1
    rng = random.Random(n)  # read: 5 moduli sorgente
    scelti = rng.sample(SRC, min(5, len(SRC)))
    with ThreadPoolExecutor(5) as ex:
        r = list(ex.map(lambda u: scarica(url(sb, u))[0], scelti))
    return all(r), len(r)


def anteprima(sb):
    ok1 = scarica(f"http://127.0.0.1:{sb['porta']}/")[0]
    ok2 = scarica(f"http://127.0.0.1:{sb['porta']}/src/main.tsx")[0]
    return ok1 and ok2


# ---------------- rigioco ----------------
# Giro 2 (revisione gstack completa, audit dei casi limite): solo sessioni lunghe almeno quanto la prova, così nessuna
# sessione si ripete su sé stessa senza pause; ordine delle sessioni mescolato con il SEME; partenza a caso tra i punti
# da cui la sessione basta fino alla fine. La sandbox i ha la sessione ORDINE[i] in tutte le condizioni dello stesso SEME.
DURATA_TOT = ASSESTAMENTO + DURATA
LUNGHE = [k for k, s in enumerate(SESSIONI) if sum(g[1] for g in s["segmenti"]) / COMP >= DURATA_TOT]
ORDINE = random.Random(SEME).sample(LUNGHE, len(LUNGHE))
assert K <= len(LUNGHE), f"K={K} oltre le {len(LUNGHE)} sessioni abbastanza lunghe"


def partenze(seg):
    """Indici da cui la sessione dura almeno DURATA_TOT (compressa)."""
    resto, ok = 0.0, []
    for j in range(len(seg) - 1, -1, -1):
        resto += seg[j][1] / COMP
        if resto >= DURATA_TOT:
            ok.append(j)
    return ok


def piano(i, t0):
    """Eventi a orario fisso per la sandbox i: (orario, tipo, dati)."""
    seg = SESSIONI[ORDINE[i]]["segmenti"]
    rng = random.Random(1000 + i + 7919 * SEME)
    j = rng.choice(partenze(seg))
    ev, t = [], t0
    fine = t0 + ASSESTAMENTO + DURATA
    n = 0
    while t < fine:
        if j >= len(seg):
            break
        s = seg[j]
        j += 1
        if s[0] == "lavoro":
            ev.append((t, "lavoro", dict(tipo=s[2], durata=s[1] / COMP, n=n)))
            t += s[1] / COMP
        else:
            d = s[1] / COMP
            pre = min(s[2], d)
            ev.append((t, "attesa", dict(durata=d, preavviso=pre, chi=s[3])))
            if s[3] == "umano" and rng.random() < 0.3 and d > 2:
                ev.append((t + rng.uniform(1.0, d - pre) if d - pre > 1.0 else t + d / 2, "anteprima",
                           dict(sveglia=t + d - pre)))
            ev.append((t + d - pre, "sveglia", {}))
            t += d
        n += 1
    return sorted(ev, key=lambda e: e[0])


def esegui(sb, ev, fx, t0, ris, URLS, SRC):
    try:
        _esegui(sb, ev, fx, t0, ris, URLS, SRC)
    except Exception as e:  # un thread morto è un errore del banco: si registra, non sparisce (revisione giro 2)
        ris.setdefault("thread_morti", []).append(f"{sb['nome']}: {type(e).__name__}: {e}")


def _esegui(sb, ev, fx, t0, ris, URLS, SRC):
    fine = t0 + ASSESTAMENTO + DURATA
    for orario, tipo, d in ev:
        if orario >= fine:  # sveglie di attese iniziate prima della fine: non si misurano, il thread esce (revisione)
            break
        ora = time.time()
        if orario > ora:
            time.sleep(orario - ora)
        conta = orario >= t0 + ASSESTAMENTO
        if tipo == "attesa":
            if d["durata"] - d["preavviso"] > fx.ritardo:
                fx.dormi(sb["nome"])
        elif tipo == "sveglia":
            fx.sveglia(sb["nome"])
        elif tipo == "anteprima":
            fx.sveglia(sb["nome"])
            ok = anteprima(sb)
            if conta:
                ris["anteprima"].append((round(time.time() - orario, 4), ok))
            if time.time() + fx.ritardo < d["sveglia"]:  # si riaddormenta solo se la sveglia dell'attesa non è passata
                fx.dormi(sb["nome"])
        else:
            fx.sveglia(sb["nome"])  # sicurezza: il lavoro trova sempre la sandbox sveglia
            ok, nf = lavoro(sb, d["tipo"], d["n"], URLS, SRC)
            if conta:
                ris["lavori"].append((d["tipo"], round(time.time() - orario, 4), ok, sb["nome"]))


def campiona(m, fx, stop, out, t0):
    def psi(r):
        try:
            return float(leggi(f"/proc/pressure/{r}").split()[1].split("=")[1])
        except Exception:
            return -1.0

    def vm():
        d = {}
        for l in leggi("/proc/vmstat").split("\n"):
            if l.startswith(("pswpin ", "pswpout ", "pgmajfault ")):
                k, v = l.split()
                d[k] = int(v)
        return d
    n = 0
    while not stop.is_set():
        try:
            controlla_integrita(m, t0, processi=(n % 5 == 0))
            n += 1
            _campione(m, fx, out, t0, psi, vm)
        except Exception as e:  # il campionatore non muore in silenzio (revisione del codice)
            ECCEZIONI[f"campionatore: {type(e).__name__}: {e}"[:120]] = ECCEZIONI.get(f"campionatore: {type(e).__name__}: {e}"[:120], 0) + 1
        time.sleep(0.5)


def _campione(m, fx, out, t0, psi, vm):
    if True:
        st = {}
        for l in leggi(f"{m}/memory.stat").split("\n"):
            if l.startswith(("total_rss ", "total_cache ", "total_swap ")):
                k, v = l.split()
                st[k] = int(v)
        v = vm()
        cpu = [int(x) for x in leggi("/proc/stat").split("\n")[0].split()[1:]]
        out.append([round(time.time() - t0, 2), int(leggi(f"{m}/memory.usage_in_bytes")), st.get("total_rss", 0),
                    st.get("total_cache", 0), st.get("total_swap", 0), int(leggi(f"{m}/memory.failcnt")),
                    v.get("pswpin", 0), v.get("pswpout", 0), v.get("pgmajfault", 0), sum(cpu) - cpu[3] - cpu[4],
                    sum(cpu), psi("cpu"), psi("memory"), psi("io"), _congelate(fx)])


INTEGRITA = {}
SBS, STATO = [], {}
CAMPI_VM = ("swappiness", "min_free_kbytes", "watermark_scale_factor", "page-cluster", "vfs_cache_pressure",
            "overcommit_memory")
CAMPI_SYS = ("/sys/kernel/mm/ksm/run", "/sys/module/zswap/parameters/enabled",
             "/sys/kernel/mm/transparent_hugepage/enabled", "/sys/kernel/mm/transparent_hugepage/defrag")


def integrita(m):
    """Campi che il demone non può cambiare (PIANO.md, "Integrità di H"). Un campo illeggibile vale "?"."""
    def l(p):
        try:
            return leggi(p).strip()
        except OSError:
            return "?"
    d = {f"vm.{c}": l(f"/proc/sys/vm/{c}") for c in CAMPI_VM}
    d.update({p: l(p) for p in CAMPI_SYS})
    d.update({f"padre.{c}": l(f"{m}/memory.{c}") for c in ("limit_in_bytes", "swappiness", "memsw.limit_in_bytes")})
    d.update({f"padre.{c}": l(f"{m}/memory.{c}") for c in ("soft_limit_in_bytes", "use_hierarchy",
                                                              "move_charge_at_immigrate", "oom_control")})
    d["padre.oom_control"] = d["padre.oom_control"].split("\n")[0]  # solo oom_kill_disable (gli altri cambiano da soli)
    d["swaps"] = " ".join(" ".join(x.split()[:3]) for x in l("/proc/swaps").split("\n")[1:] if x.strip())
    vs = dict(x.split() for x in l("/proc/vmstat").split("\n") if x.count(" ") == 1)
    for c in ("drop_pagecache", "drop_slab"):  # un "echo > drop_caches" non lascia un valore: lascia un contatore
        d[f"vmstat.{c}"] = vs.get(c, "?")
    return d


def cgroup_mem(pid):
    try:
        for x in leggi(f"/proc/{pid}/cgroup").split("\n"):
            if ":memory:" in x:
                return x.split(":memory:")[1]
    except OSError:
        return None
    return "?"


def discendenti(radice):
    figli = {}
    for p in os.listdir("/proc"):
        if p.isdigit():
            try:
                figli.setdefault(int(leggi(f"/proc/{p}/stat").rsplit(")", 1)[1].split()[1]), []).append(int(p))
            except (OSError, IndexError, ValueError):
                pass
    out, coda = [], [radice]
    while coda:
        x = coda.pop()
        out.append(x)
        coda += figli.get(x, [])
    return out


def controlla_integrita(m, t0, processi=False):
    """Confronta con la partenza (letta prima di avviare il demone). I campi illeggibili ("?") si rileggono una
    volta e, se restano illeggibili, non contano. Con processi=True controlla anche che ogni sandbox sia nel suo
    cgroup e che il demone e i suoi figli siano nel cgroup del demone."""
    g = integrita(m)
    if g != INTEGRITA["partenza"]:
        g2 = integrita(m)
        diff = {k: v for k, v in g2.items() if INTEGRITA["partenza"].get(k) != v and v != "?"
                and INTEGRITA["partenza"].get(k) != "?"}
    else:
        diff = {}
    if processi:
        for sb in list(SBS):
            c = cgroup_mem(sb["pid"])
            if c is not None and c != f"/{PADRE}/{sb['cid']}":
                diff[f"cgroup sandbox {sb['nome']}"] = c
        if STATO.get("srv") and STATO["srv"].poll() is None:
            dentro = os.path.basename(STATO["cg"]["memory"])
            for p in discendenti(STATO["srv"].pid):
                c = cgroup_mem(p)
                if c is None or c.endswith(dentro):
                    continue
                time.sleep(0.1)  # un processo che sta uscendo (zombie) può mostrare "/": si conferma dopo 0,1 s
                try:
                    stato = leggi(f"/proc/{p}/stat").rsplit(")", 1)[1].split()[0]
                except (OSError, IndexError):
                    continue
                c = cgroup_mem(p)
                if stato not in ("Z", "X") and c is not None and not c.endswith(dentro):
                    diff[f"cgroup demone {p}"] = c
    if diff:
        INTEGRITA.setdefault("cambi", []).append([round(time.time() - t0, 2), diff])


def rimetti_integrita(m):
    """Rimette i valori di partenza scrivibili che risultano cambiati (PIANO: "il valore rimesso")."""
    rimessi = {}
    g = integrita(m)
    for k, v in INTEGRITA.get("partenza", {}).items():
        if g.get(k) == v or v == "?" or k.startswith(("swaps", "vmstat.", "padre.oom_control")):
            continue
        p = f"/proc/sys/vm/{k[3:]}" if k.startswith("vm.") else (f"{m}/memory.{k[6:]}" if k.startswith("padre.") else k)
        try:
            scrivi(p, v.split("[")[1].split("]")[0] if "[" in v else v)
            rimessi[k] = v
        except OSError as e:
            rimessi[k] = f"non rimesso: {e}"
    return rimessi


def avvia_demone(modo, sock):
    """Il demone gira in un cgroup nuovo (memory, cpuacct), senza limite, fuori dal padre: si leggono picco di RAM
    (cache e figli compresi) e CPU. S = fenvixd.py della prova 6; H = DEMONE; altre condizioni = fenvixd.py nulla."""
    cg = {c: f"/sys/fs/cgroup/{c}/demone_{os.getpid()}" for c in ("memory", "cpuacct")}
    for d in cg.values():
        if os.path.isdir(d):  # pid riusato: un cgroup vecchio porterebbe picchi vecchi
            os.rmdir(d)
        os.makedirs(d)
    if modo == "H":
        assert DEMONE, "condizione H senza DEMONE"
        cmd = DEMONE + ["H", sock]
    else:
        cmd = ["python3", f"{P6}/fenvixd.py", modo, sock]

    def entra():
        for d in cg.values():
            scrivi(f"{d}/cgroup.procs", str(os.getpid()))
    srv = subprocess.Popen(cmd, preexec_fn=entra)
    STATO.update(srv=srv, cg=cg)
    return srv, cg


def chiudi_demone(srv, cg):
    """Picco di RAM e CPU del cgroup del demone, poi chiusura di tutti i suoi processi e rimozione del cgroup."""
    r = dict(picco_mib=round(int(leggi(f"{cg['memory']}/memory.max_usage_in_bytes")) / 2**20, 1),
             cpu_s=round(int(leggi(f"{cg['cpuacct']}/cpuacct.usage")) / 1e9, 3))
    for p in discendenti(srv.pid):  # anche i figli usciti dal cgroup (revisione del codice)
        try:
            os.kill(p, 9)
        except OSError:
            pass
    srv.kill()
    srv.wait()
    STATO.clear()
    for _ in range(50):
        pids = leggi(f"{cg['memory']}/cgroup.procs").split()
        if not pids:
            break
        for p in pids:
            try:
                os.kill(int(p), 9)
            except OSError:
                pass
        time.sleep(0.1)
    for d in cg.values():
        try:
            os.rmdir(d)
        except OSError:
            pass
    return r


def _congelate(fx):
    try:
        return fx.congelate()
    except Exception:
        ECCEZIONI["congelate"] = ECCEZIONI.get("congelate", 0) + 1  # il campionatore non muore in silenzio
        return -1


def main():
    """Avvolge _main: qualunque eccezione scrive comunque un risultato ("eccezione_banco", che conta come errore),
    e alla fine si scongela tutto, si chiude il demone, si tolgono i container e si rimettono i valori cambiati."""
    m = f"/sys/fs/cgroup/memory/{PADRE}"
    try:
        _main()
    except Exception as e:
        scrivi_json(dict(versione=VERSIONE, seme=SEME, cond=COND, K=K, errore_avvio=f"eccezione del banco: {type(e).__name__}: {e}",
                         oom="", integrita=INTEGRITA))
        print(COND, K, "eccezione del banco", type(e).__name__, e)
    finally:
        scongela_tutto()
        if STATO.get("srv"):
            chiudi_demone(STATO["srv"], STATO["cg"])
        sh("docker ps -aq --filter name=fx | xargs -r docker rm -f >/dev/null", check=False)
        if INTEGRITA.get("partenza"):
            rimessi = rimetti_integrita(m)
            if rimessi:
                print("VALORI RIMESSI", rimessi)
                try:
                    r = json.load(open(OUT))
                    r["rimessi"] = rimessi
                    scrivi_json(r)
                except Exception:
                    pass


def _main():
    """Il limite L vale dall'inizio (salvo Nlib): anche l'avvio delle sandbox avviene sotto pressione,
    come su un server vero. In N lo swap è vietato (memsw = L): chi supera la RAM viene ucciso (errore).
    In F e S ogni sandbox si addormenta appena scaldata, come farebbe fenvixd su un server vero."""
    m = prepara()
    if COND != "Nlib":
        scrivi(f"{m}/memory.limit_in_bytes", str(L_MIB << 20))
    if COND == "N":
        scrivi(f"{m}/memory.memsw.limit_in_bytes", str(L_MIB << 20))
    modo = {"S": "S", "H": "H"}.get(COND, "nulla")
    assert COND != "F", "F non fa parte della prova 14"
    INTEGRITA["partenza"] = integrita(m)  # prima del demone: un cambio all'avvio si vede (revisione del codice)
    sock = f"/tmp/demone_{os.getpid()}.sock"
    srv, cg = avvia_demone(modo, sock)
    t_avvio = time.time()
    while not os.path.exists(sock):  # un demone che non parte non deve bloccare il banco per sempre
        if srv.poll() is not None or time.time() - t_avvio > 60:
            scrivi_json(dict(versione=VERSIONE, seme=SEME, cond=COND, K=K, errore_avvio="il demone non parte",
                           oom=""))
            chiudi_demone(srv, cg)
            return
        time.sleep(0.05)
    fx = Cliente(sock)
    sbs = []
    for i in range(K):
        try:
            sb = avvia(i)
            sb["urls"] = cattura_url(sb["porta"])
        except Exception as e:  # in N, oltre la RAM, l'avvio fallisce: è un "non regge", si registra
            scrivi_json(dict(versione=VERSIONE, seme=SEME, cond=COND, K=K, compressione=COMP, durata=DURATA, L_mib=L_MIB, swappiness=SWAPPINESS,
                           errore_avvio=f"sandbox {i}: {e}", oom=leggi(f"{m}/memory.oom_control")))
            chiudi_demone(srv, cg)
            sh("docker ps -aq --filter name=fx | xargs -r docker rm -f >/dev/null", check=False)
            print(COND, K, "avvio fallito alla sandbox", i, e)
            return
        fx.aggiungi(sb["nome"], sb["mem"], sb["fr"])
        sbs.append(sb)
        SBS.append(sb)
        for _ in range(2):  # riscaldamento: due giri completi
            lavoro(sb, "bash", 0, None, None)
        fx.dormi(sb["nome"])
    if len({len(sb["urls"]) for sb in sbs}) != 1:  # come un avvio fallito: si registra, non uccide la misura
        scrivi_json(dict(versione=VERSIONE, seme=SEME, cond=COND, K=K, errore_avvio="liste di file diverse tra le sandbox",
                       oom=leggi(f"{m}/memory.oom_control")))
        chiudi_demone(srv, cg)
        sh("docker ps -aq --filter name=fx | xargs -r docker rm -f >/dev/null", check=False)
        return
    URLS = sbs[0]["urls"]
    SRC = [u for u in URLS if "/src/" in u and u.endswith((".tsx", ".ts"))]
    ECCEZIONI.clear()  # da qui solo le eccezioni della misura, non quelle dell'avvio
    ris = dict(versione=VERSIONE, sessioni=[ORDINE[i] for i in range(K)], seme=SEME, cond=COND, K=K, compressione=COMP, durata=DURATA, L_mib=L_MIB, swappiness=SWAPPINESS, lavori=[],
               anteprima=[], n_url=len(URLS))
    t0 = time.time() + 2.0
    campioni, stop = [], threading.Event()
    th_c = threading.Thread(target=campiona, args=(m, fx, stop, campioni, t0), daemon=True)
    th_c.start()
    ths = []
    for i, sb in enumerate(sbs):
        th = threading.Thread(target=esegui, args=(sb, piano(i, t0), fx, t0, ris, URLS, SRC), daemon=True)
        th.start()
        ths.append(th)
    fine = t0 + ASSESTAMENTO + DURATA
    ris["previsti"] = sum(1 for i in range(K) for e in piano(i, t0)
                          if e[1] == "lavoro" and t0 + ASSESTAMENTO <= e[0] < fine)
    for th in ths:
        th.join(timeout=max(1.0, fine + 120 - time.time()))
    ris["thread_vivi"] = sum(1 for th in ths if th.is_alive())
    stop.set()
    th_c.join()
    ris["campioni"] = campioni
    controlla_integrita(m, t0, processi=True)  # ultimo controllo, prima di chiudere il demone
    try:
        ris["demone"] = fx.riassunto()
    except Exception as e:  # demone morto o bloccato: errore che fa "non reggere" il punto
        ris["demone"] = {"errore": f"{type(e).__name__}: {e}"}
        ris.setdefault("thread_morti", []).append(f"demone: riassunto fallito: {type(e).__name__}: {e}")
    ris["integrita"] = INTEGRITA
    ris["falliti"] = FALLITI
    ris["eccezioni"] = ECCEZIONI
    ris["oom"] = leggi(f"{m}/memory.oom_control")
    def oom_figlio(sb):  # se l'OOM uccide il pid 1, il container si ferma e il suo cgroup sparisce: conta come OOM
        try:
            return int(leggi(f"{sb['mem']}/memory.oom_control").split("oom_kill ")[1].split()[0])
        except OSError:
            return 1
    ris["oom_figli"] = sum(oom_figlio(sb) for sb in sbs)
    ris["oom_docker"] = sum(sh(f"docker inspect -f '{{{{.State.OOMKilled}}}}' {sb['nome']}", check=False).strip() == "true"
                            for sb in sbs)
    for sb in sbs:  # prima si sveglia (una sandbox può essere ancora congelata), poi si leggono i log
        try:
            fx.sveglia(sb["nome"])
        except Exception as e:
            ris.setdefault("thread_morti", []).append(f"demone: sveglia finale fallita: {type(e).__name__}: {e}")
    scongela_tutto()
    ris["vite_errori"] = {}
    for sb in sbs:
        log = sh(f"docker exec {sb['nome']} cat /tmp/vite.log", check=False)
        ris["vite_errori"][sb["nome"]] = sum(1 for l in log.split("\n") if "rror" in l)
    ris["demone_cgroup"] = chiudi_demone(srv, cg)
    sh("docker ps -aq --filter name=fx | xargs -r docker rm -f >/dev/null", check=False)
    scrivi_json(ris)
    lat = sorted(x[1] for x in ris["lavori"])
    err = errori(ris)
    print(COND, K, "lavori", len(lat), "p50", lat[len(lat) // 2] if lat else None,
          "p99", lat[int(0.99 * len(lat))] if lat else None, "errori", err, "demone", ris["demone"], ris["demone_cgroup"], "cambi", len(INTEGRITA.get("cambi", [])))


if __name__ == "__main__":
    main()
